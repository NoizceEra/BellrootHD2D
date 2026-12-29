#!/usr/bin/env python3
"""Independently audit real signed quick-action browser protocol + archive receipts."""
import argparse,json,math,hashlib
from pathlib import Path
from PIL import Image

def main():
    ap=argparse.ArgumentParser();ap.add_argument('directory',type=Path);ap.add_argument('--baseline',action='store_true');a=ap.parse_args()
    p=a.directory/'report.json';d=json.loads(p.read_text(encoding='utf8'));client=d['client'];pack=client['packets'];checks={}
    def ck(n,v):checks[n]=bool(v)
    def packets(k,dir):return [x for x in pack if x.get('type')==k and x.get('direction')==dir]
    ck('loopback_real_signed_fixture',d['origin'].startswith('http://127.0.0.1:') and not d['physical_device'] and any(x.get('signed') and x.get('realm_mode')=='persistent_realm_v1' and not x.get('has_guest') for x in packets('join','tx')))
    ck('archive_admission',client['archive_before']==client['archive_after_admission'])
    ck('initial_ledger',d['admission']['receipts']==0 and len(d['admission']['characters'])==1 and int(d['admission']['characters'][0]['xp'])==0)
    ck('no_errors',not any(client[x] for x in ['page_errors','engine_errors','http_errors','nonlocal_requests']))
    for name in ['quick_before','emote_open','emote_after_gesture','quick_escape_once']:
        ck('actual_capture_'+name,(a.directory/(name+'.png')).is_file() and (a.directory/(name+'.png')).stat().st_size>1000)
    if a.baseline:
        # Evidence, not a fabricated defect: actual nonzero input or an
        # actual visual defect must be identified in the preserved frames.
        ck('baseline_observed_unintended_movement',any(x.get('type')=='input' and abs(x.get('dx',0))+abs(x.get('dz',0))>.1 for x in d.get('quick_gesture_packets',[])))
    else:
        ck('live_pass',d.get('passed') and all(d['checks'].values()))
        selected_idx=[i for i,p in enumerate(pack) if p.get('type')=='character_selected' and p.get('direction')=='rx']
        mode_tx=[i for i,p in enumerate(pack) if p.get('type')=='chat_mode' and p.get('direction')=='tx']
        def correct_mode(start,end):
            window=pack[start:end]
            progress=[i for i,p in enumerate(window) if p.get('type')=='progression_state' and p.get('direction')=='rx' and p.get('scope')=='verified_character']
            sends=[i for i,p in enumerate(window) if p.get('type')=='chat_mode' and p.get('direction')=='tx' and p.get('free') is False]
            responses=[i for i,p in enumerate(window) if p.get('type')=='chat_mode' and p.get('direction')=='rx' and 'hello' in p.get('phrases',[])]
            return bool(progress and len(sends)==1 and responses and progress[0]<sends[0]<responses[0])
        ck('verified_initial_and_rejoin_safe_chat',len(selected_idx)==2 and len(mode_tx)==2 and correct_mode(selected_idx[0],selected_idx[1]) and correct_mode(selected_idx[1],len(pack)))
        ck('modal_zero_world_actions',not d['quick_gesture_packets'] and not d['escape_world_packets'])
        ck('one_exact_emote',len(packets('emote','tx'))==1 and packets('emote','tx')[0].get('emote')=='wave')
        ck('server_emote_echo',any(x.get('emote')=='wave' for x in packets('emote','rx')))
        ck('one_exact_safe_phrase',len(packets('chat','tx'))==1 and packets('chat','tx')[0].get('phrase')=='hello' and not packets('chat','tx')[0].get('text'))
        ck('server_writes_preset_text',any(x.get('text')=='Hello!' for x in packets('chat','rx')))
        ck('deliberate_cast',sum(x.get('type')=='encounter_skill' and x.get('direction')=='tx' for x in d['tap_packets'])==1)
        ck('canceled_cast',not any(x.get('type')=='encounter_skill' and x.get('direction')=='tx' for x in d['cancel_packets']))
        ck('movement_after_close',any(abs(x.get('dx',0))+abs(x.get('dz',0))>.1 for x in d['stick_packets']))
        ck('cancel_stops',abs(d['stick_packets'][-1].get('dx',0))+abs(d['stick_packets'][-1].get('dz',0))<.02)
        ck('same_character',all(x.get('character_id')==d['selected_character_id'] for x in d['final']['characters']))
        cp=d['checkpoint_before_drop'];x=d['final']['characters'][0]
        ck('position_durable',math.hypot(float(x['pos_x'])-cp['x'],float(x['pos_z'])-cp['z'])<.15)
        ck('no_unearned_reward',d['final']['receipts']==0 and d['final']['inventory']==d['admission']['inventory'] and int(x['xp'])==0)
        ck('archive_rejoin',client['archive_before']==client['archive_after_rejoin'])
        ck('no_legacy_save',d['final']['legacySaves']==d['database_before']['legacySaves'] and not any(x.get('type') in ('save_get','save_put','save_peek') and x.get('direction')=='tx' for x in pack))
        for name in ['emote_reopened','emote_selected','phrase_open','phrase_compact','phrase_selected','rejoined']:
            ck('actual_capture_'+name,(a.directory/(name+'.png')).is_file() and (a.directory/(name+'.png')).stat().st_size>1000)
        # Actual framed central color visible while each palette owns focus.
        def dark(name):
            with Image.open(a.directory/(name+'.png')) as im:
                im=im.convert('RGB');w,h=im.size
                q=im.crop((int(w*.35),int(h*.30),int(w*.65),int(h*.65)))
                return sum(1 for r,g,b in q.get_flattened_data() if 25<=r<=45 and 32<=g<=55 and 29<=b<=48)
        ck('emote_visible_then_closed',dark('emote_open')>dark('quick_escape_once')+500)
        ck('phrase_visible_then_closed',dark('phrase_open')>dark('phrase_selected')+500)
    print(json.dumps({'checks':checks,'passed':all(checks.values()),'raw_sha256':hashlib.sha256(p.read_bytes()).hexdigest()},indent=2))
    raise SystemExit(0 if all(checks.values()) else 1)
if __name__=='__main__':main()
