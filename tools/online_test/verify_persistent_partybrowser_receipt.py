#!/usr/bin/env python3
"""Independently verify redacted real dual-browser party/Sentinel receipt."""
import argparse,hashlib,json,math,pathlib

def verify_party(path):
    raw=path.read_bytes();r=json.loads(raw)
    assert r['variant']=='candidate' and not r['single_client_only'] and len(r['clients'])==2
    a,b=r['clients'];names={a['name'],b['name']}
    def packets(c,kind,direction):return [p for p in c['packets'] if p['type']==kind and p['direction']==direction]
    tx=packets(a,'party_invite','tx');rx=packets(b,'party_invite','rx');accept=packets(b,'party_accept','tx')
    roster_a=packets(a,'party_state','rx');roster_b=packets(b,'party_state','rx')
    welcome_a=packets(a,'welcome','rx');welcome_b=packets(b,'welcome','rx')
    ids={row['character_id'] for row in r['resumed_database']['characters']}
    checks={
      'actual_two_signed_live':len(ids)==2 and all(len(packets(c,'join','tx'))==1 and packets(c,'join','tx')[0]['signed'] and not packets(c,'join','tx')[0]['has_guest'] and packets(c,'join','tx')[0]['realm_mode']=='persistent_realm_v1' and len(packets(c,'character_selected','rx'))==1 and packets(c,'character_selected','rx')[0]['character']['character_id'] in ids for c in (a,b)),
      'distinct_real_character_ids':{packets(c,'character_selected','rx')[0]['character']['character_id'] for c in (a,b)}==ids,
      'visible_both_ways':r['checks']['two_way_visibility'] and all(any((p.get('player') or {}).get('name')==other['name'] or any(x.get('name')==other['name'] for x in p.get('players',[])) for p in c['packets']) for c,other in ((a,b),(b,a))),
      'actual_targeted_invite':len(tx)==len(rx)==1 and tx[0]['target_id']==welcome_b[0]['id'] and rx[0]['name']==a['name'],
      'actual_matching_accept_before_expiry':len(accept)==1 and accept[0]['invite_id']==rx[0]['invite_id'] and 0<=accept[0]['time_ms']-rx[0]['time_ms']<30000,
      'pointer_accept_no_keyboard_fallback':r['accept_via_keyboard_fallback'] is False,
      'same_party_id_and_two_rosters':len(roster_a)==len(roster_b)==1 and roster_a[0]['id']==roster_b[0]['id'] and {x['name'] for x in roster_a[0]['members']}==names and roster_a[0]['members']==roster_b[0]['members'] and {x['id'] for x in roster_a[0]['members']}=={welcome_a[0]['id'],welcome_b[0]['id']},
      'archive_not_uploaded_or_changed_on_admission':a['archive_before']==a['archive_after_admission'] and len(a['archive_before'])==1 and r['resumed_database']['legacySaves']==0 and not any(p['direction']=='tx' and p['type'] in {'save_get','save_put','save_peek'} for c in (a,b) for p in c['packets']),
      'fresh_authoritative_qas_only':r['database_before']['characters']==[] and r['database_before']['receipts']==0 and all(int(x['xp'])==int(x['coins'])==0 and x['level']==1 for x in r['resumed_database']['characters']),
      'no_transport_engine_or_page_errors':not any(c[k] for c in (a,b) for k in ('nonlocal_requests','http_errors','page_errors','engine_errors')) and not any(packets(c,'error','rx') for c in (a,b)),
      'not_a_full_combat_claim':not any(packets(c,'encounter_strike','tx') or packets(c,'progression_reward','rx') for c in (a,b)) and r['passed'] is False and 'ordinary keys did not reach safe annulus' in r['failure'],
    }
    result={'sha256':hashlib.sha256(raw).hexdigest(),'checks':checks,'pass':sum(checks.values()),'total':len(checks),'accept_ms':accept[0]['time_ms']-rx[0]['time_ms'],'combat_open':True}
    print(json.dumps(result,indent=2));assert all(checks.values()),checks

def verify(path):
    raw=path.read_bytes();r=json.loads(raw);assert r['variant']=='candidate' and not r['single_client_only'] and len(r['clients'])==2
    a,b=r['clients']; names={a['name'],b['name']}
    def picks(c,kind,direction):return [p for p in c['packets'] if p['direction']==direction and p['type']==kind]
    invites=picks(a,'party_invite','tx');received=picks(b,'party_invite','rx');accepted=picks(b,'party_accept','tx')
    formed=[p for c in (a,b) for p in picks(c,'party_state','rx') if {member['name'] for member in p['members']}==names]
    before=r['before_combat'];after=r['after_combat'];final=r['database']; ids={row['character_id'] for row in before['characters']}
    hits=[p for p in picks(a,'encounter_hit','rx') if p.get('id')=='grove_sentinel']
    rewards=[(c['name'],p) for c in (a,b) for p in picks(c,'progression_reward','rx') if p.get('source')=='grove_sentinel']
    before_rows={x['character_id']:x for x in before['characters']};after_rows={x['character_id']:x for x in after['characters']};final_rows={x['character_id']:x for x in final['characters']}
    checks={
      'runner_passed':r['passed'] and all(r['checks'].values()),
      'two_signed_distinct_characters':len(ids)==2 and all(set(p['character']['character_id'] for p in picks(c,'character_selected','rx'))=={next(row['character_id'] for row in before['characters'] if row['handle']==c['name'])} and all(p.get('signed') and not p.get('has_guest') and p.get('realm_mode')=='persistent_realm_v1' for p in picks(c,'join','tx')) for c in (a,b)),
      'actual_invite_and_accept':len(invites)==len(received)==len(accepted)==1 and received[0]['invite_id']==accepted[0]['invite_id'] and 0<=accepted[0]['time_ms']-received[0]['time_ms']<30000,
      'both_party_rosters':len(formed)>=2 and all(any({member['name'] for member in p['members']}==names for p in picks(c,'party_state','rx')) for c in (a,b)),
      'both_safe_ack_positions':all(pos in picks(c,'position_ack','rx') and 3.3<=math.hypot(pos['x']-5,pos['z']-4)<=4.1 for c,pos in zip((a,b),r['combat_positions'])),
      'both_actual_input_contributions':all(any(p.get('target_id')=='grove_sentinel' for p in picks(c,'encounter_strike','tx')) for c in (a,b)) and {x['source_name'] for x in hits}==names and sum(x['damage'] for x in hits)==180 and hits[-1]['defeated'] and hits[-1]['remaining_hp']==0,
      'two_exact_authoritative_rewards':len(rewards)==2 and {n for n,_ in rewards}==names and all(x['scope']=='verified_character' and x['earned']=={'xp':30,'coins':6,'sentinel_leaf':1} and not x['duplicate'] for _,x in rewards),
      'real_durable_progression':set(after_rows)==set(final_rows)==ids and all(int(after_rows[i]['xp'])-int(before_rows[i]['xp'])==30 and int(after_rows[i]['coins'])-int(before_rows[i]['coins'])==6 and (final_rows[i]['xp'],final_rows[i]['coins'])==(after_rows[i]['xp'],after_rows[i]['coins']) for i in ids),
      'two_distinct_receipts':after['receipts']==before['receipts']+2==final['receipts'] and after['rewardReceipts']==final['rewardReceipts'] and len({x['receipt_id'] for _,x in rewards})==2 and all({'handle':n,'kind':'server_reward','mutation_id':x['receipt_id']} in final['rewardReceipts'] for n,x in rewards),
      'inventory_and_quest_durable':after['inventory']==final['inventory'] and after['quests']==final['quests'] and all({'handle':c['name'],'item_id':'sentinel_leaf','quantity':'1'} in final['inventory'] and {'handle':c['name'],'quest_id':'grove_vigil','stage':1} in final['quests'] for c in (a,b)),
      'exact_archive_preserved':a['archive_before']==a['archive_after_admission']==a['archive_after_rejoin'] and len(a['archive_before'])==1,
      'zero_legacy_or_errors':final['legacySaves']==before['legacySaves']==0 and not any(p['type'] in {'save_get','save_put','save_peek'} for c in (a,b) for p in c['packets'] if p['direction']=='tx') and not any(c[k] for c in (a,b) for k in ('nonlocal_requests','http_errors','page_errors','engine_errors')),
    }
    result={'sha256':hashlib.sha256(raw).hexdigest(),'checks':checks,'pass':sum(checks.values()),'total':len(checks),'popup_accepted':not r.get('accept_via_keyboard_fallback',True)}
    print(json.dumps(result,indent=2));assert all(checks.values()),checks
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('report',type=pathlib.Path);p.add_argument('--party-only',action='store_true');args=p.parse_args();(verify_party if args.party_only else verify)(args.report)
