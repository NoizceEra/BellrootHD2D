#!/usr/bin/env python3
"""Independent reduced packet/DB/archive proof of the real browser roll lifecycle."""
from pathlib import Path
import json,hashlib,sys
p=Path(sys.argv[1]);r=json.loads((p/'report.json').read_text(encoding='utf-8'))
assert r['passed'] and all(r['checks'].values())
a,b=r['clients'];pack1,pack2=a['packets'],b['packets'];c={}
def ck(name,value):c[name]=bool(value);assert value,name
def filtered(ps,typ,direction='rx',**kv):return [q for q in ps if q['type']==typ and q['direction']==direction and all(q.get(k)==v for k,v in kv.items())]
ck('actual_two_signed_no_guest',all(filtered(ps,'join','tx',signed=True,has_guest=False) for ps in (pack1,pack2)))
ck('real_leader_needgreed_once',len(filtered(pack1,'party_loot','tx',action='set',rule='need_greed'))==1 and bool(filtered(pack2,'party_loot_rule',rule='need_greed')))
ck('three_unique_choice_records',[x['choice'] for x in r['rolls']]==['need','greed','pass'])
for choice in ('need','greed','pass'):
    tx=filtered(pack2,'party_loot','tx',action='roll',choice=choice)
    ra=filtered(pack1,'party_loot_roll',choice=choice);rb=filtered(pack2,'party_loot_roll',choice=choice)
    ck('one_exact_both_'+choice,len(tx)==len(ra)==len(rb)==1 and {k:v for k,v in ra[0].items() if k!="time_ms"}=={k:v for k,v in rb[0].items() if k!="time_ms"} and rb[0]['name']==b['name'])
    roll=rb[0]['roll'];ck('bounded_real_server_value_'+choice,roll==0 if choice=='pass' else isinstance(roll,int) and 1<=roll<=100)
ck('no_world_actions_on_taps',all(row['world_packets']==[] for row in r['rolls']))
ck('enter_list_only',len(filtered(pack2,'party_loot','tx',action='list'))==1 and len(filtered(pack2,'party_loot','tx',action='roll'))==3)
ck('leader_rule_removed',len(filtered(pack1,'party_loot','tx',action='set',rule='free_for_all'))==1 and bool(filtered(pack2,'party_loot_rule',rule='free_for_all')))
f,initial=r['database'],r['loot_before'];cp=r['movement_checkpoint']
ck('ordinary_movement_left',cp['x']<.35 and any(q.get('dx',0)<-.1 for q in filtered(pack2,'input','tx')))
ck('same_character_reconnect',bool(filtered(pack2,'character_selected')) and len({q['character']['character_id'] for q in filtered(pack2,'character_selected')})==1 and len(filtered(pack2,'character_selected'))>=2)
ck('durable_ack',any(h['handle']==b['name'] and abs(float(h['pos_x'])-cp['x'])<.18 and abs(float(h['pos_z'])-cp['z'])<.18 for h in f['characters']))
ck('no_reward_or_legacy_or_inventory_or_quest',f['receipts']==initial['receipts']==0 and f['legacySaves']==initial['legacySaves']==0 and f['inventory']==initial['inventory'] and f['quests']==initial['quests'] and all(int(h['xp'])==0 and int(h['coins'])==0 for h in f['characters']))
ck('archive_unchanged',bool(a['archive_before']) and a['archive_before']==a['archive_after_rejoin'])
ck('no_local_save_transfer',not any(q['direction']=='tx' and q['type'] in {'save_get','save_put','save_peek'} for q in pack1+pack2))
ck('zero_errors',all(not x[k] for x in (a,b) for k in ('engine_errors','nonlocal_requests','http_errors','page_errors')))
ck('actual_pictures',all((p/(f+'.png')).stat().st_size>0 for f in ('loot_desktop','loot_compact','roll_need','roll_greed','roll_pass','rule_removed','rejoined')))
out={'checks':c,'total':len(c),'report_sha256':hashlib.sha256((p/'report.json').read_bytes()).hexdigest(),'artifact_release':r['artifact_release'],'artifact_boot_sha256':r['artifact_boot_sha256'],'artifact_wasm_sha256':r['artifact_wasm_sha256'],'server_source':r['server_source_commit']}
print(json.dumps(out,indent=2));(p/'independent.json').write_text(json.dumps(out,indent=2),encoding='utf8')
