#!/usr/bin/env python3
"""Independently audit ordinary title input and isolated account/archive receipts."""
import argparse,json,math,hashlib
from pathlib import Path
from PIL import Image,ImageChops

def main():
 ap=argparse.ArgumentParser();ap.add_argument('directory',type=Path);ap.add_argument('--baseline',action='store_true');a=ap.parse_args()
 p=a.directory/'report.json';d=json.loads(p.read_text(encoding='utf8'));c=d['client'];pack=c['packets'];checks={}
 def check(n,v):checks[n]=bool(v)
 def packets(k,dir):return [x for x in pack if x.get('type')==k and x.get('direction')==dir]
 check('isolated_loopback',d['origin'].startswith('http://127.0.0.1:') and not d['physical_device'])
 check('signed_mode',any(x.get('signed') and x.get('realm_mode')=='persistent_realm_v1' and not x.get('has_guest') for x in packets('join','tx')))
 check('server_title_list',any(len(x.get('titles',[]))==6 and any(t.get('id')=='sprout' and t.get('earned') for t in x['titles']) for x in packets('title','rx')))
 check('actual_title_request',bool(packets('title','tx')))
 check('archive_admission',c['archive_before']==c['archive_after_admission'])
 check('no_errors',not any(c[x] for x in ['page_errors','engine_errors','http_errors','nonlocal_requests']))
 pics=['title_picker_open','title_compact','title_escape_once']
 for n in pics:
  check('actual_capture_'+n,(a.directory/(n+'.png')).is_file() and (a.directory/(n+'.png')).stat().st_size>1000)
 if a.baseline:
  # The same screenshot area is still occupied after the first Escape.
  def crop(n):
   with Image.open(a.directory/(n+'.png')) as im:return im.convert('RGB').crop((0,int(im.height*.28),int(im.width*.27),int(im.height*.58)))
  first,after=crop('title_picker_open'),crop('title_escape_once')
  # Compare the static title text, not moving actors behind translucency.
  check('baseline_title_left_stays_after_escape',sum(ImageChops.difference(first,after).convert('L').histogram()[:12])>first.width*first.height*.55)
  check('baseline_second_escape_pause_capture',(a.directory/'title_escape_twice.png').is_file())
 else:
  check('live_checks',d.get('passed') and all(d['checks'].values()))
  check('actual_choose_exact_sprout',len([x for x in packets('title','tx') if x.get('action')=='choose' and x.get('title')=='sprout'])==1 or len([x for x in packets('title','tx') if x.get('title')=='sprout'])==1)
  check('server_ack_wearing_sprout',any(x.get('selected')=='sprout' for x in packets('title','rx')))
  check('one_real_clear',len([x for x in packets('title','tx') if x.get('action')=='clear'])==1)
  check('clear_ack',any(x.get('title')=='' and not x.get('selected') for x in packets('title','rx')[1:]))
  check('touch_paging_screens',all((a.directory/(n+'.png')).is_file() for n in ['title_page_more','title_page_previous','title_cleared']))
  check('modal_no_combat_or_movement',not d['title_modal_world_packets'])
  check('deliberate_cast',sum(x.get('type')=='encounter_skill' and x.get('direction')=='tx' for x in d['tap_packets'])==1)
  check('canceled_cast',not any(x.get('type')=='encounter_skill' and x.get('direction')=='tx' for x in d['cancel_packets']))
  check('movement_after_close',any(abs(x.get('dx',0))+abs(x.get('dz',0))>.1 for x in d['stick_packets']))
  check('cancel_stops',abs(d['stick_packets'][-1].get('dx',0))+abs(d['stick_packets'][-1].get('dz',0))<.02)
  check('same_owned_character',all(x.get('character_id')==d['selected_character_id'] for x in d['final']['characters']))
  cp=d['checkpoint_before_drop'];x=d['final']['characters'][0]
  check('position_durable',math.hypot(float(x['pos_x'])-cp['x'],float(x['pos_z'])-cp['z'])<.15)
  check('no_unearned_rewards',d['final']['receipts']==0 and d['final']['inventory']==d['admission']['inventory'] and int(x['xp'])==0)
  check('archive_rejoin',c['archive_before']==c['archive_after_rejoin'])
  check('no_legacy_save',d['final']['legacySaves']==d['database_before']['legacySaves'] and not any(x.get('type') in ('save_get','save_put','save_peek') and x.get('direction')=='tx' for x in pack))
  check('worn_capture',(a.directory/'title_worn.png').is_file())
  # Compare central modal regions; a solid dark framed candidate must be
  # visibly present while open and removed on the first Escape.
  def dark(n):
   with Image.open(a.directory/(n+'.png')) as im:
    im=im.convert('RGB');w,h=im.size
    q=im.crop((int(w*.35),int(h*.25),int(w*.65),int(h*.70)))
    return sum(1 for r,g,b in q.get_flattened_data() if 25<=r<=45 and 32<=g<=55 and 29<=b<=48)
  check('centered_picker_visibly_removed',dark('title_picker_open')>dark('title_escape_once')+1000)
 print(json.dumps({'checks':checks,'passed':all(checks.values()),'raw_sha256':hashlib.sha256(p.read_bytes()).hexdigest()},indent=2))
 raise SystemExit(0 if all(checks.values()) else 1)

if __name__=='__main__':main()
