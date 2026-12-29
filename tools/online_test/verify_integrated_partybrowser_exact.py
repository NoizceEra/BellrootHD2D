import argparse,json,hashlib,pathlib,math,collections
parser=argparse.ArgumentParser();parser.add_argument("report",type=pathlib.Path);p=parser.parse_args().report
r=json.loads(p.read_bytes()); a,b=r['clients']; names={a['name'],b['name']}
checks={}
checks['exact_artifact_and_server']=r['artifact_release']['commit']==r['server_source_commit']=='060f50d5c006ad51d9ea2cdb66548da4c0f76e5e' and r['artifact_boot_sha256']=='18fd8eebd5cf4d59f8ce76da6dfb89f55ab0cac2a6d8306d909165daad86cfbc' and r['artifact_wasm_sha256']=='fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0'
checks['ordinary_focus_exit_and_popup']=r['invite_via_chat'] and r['inviter_escape_after_chat'] and not r['accept_via_keyboard_fallback']
checks['post_selection_roster_same_party']=True
for c in (a,b):
    packets=c['packets'];fresh=[p for p in packets if p['type']=='join' and p['direction']=='tx'][-1]['time_ms'];selected=[p for p in packets if p['type']=='character_selected' and p['direction']=='rx'][-1]; rosters=[p for p in packets if p['type']=='party_state' and p['direction']=='rx'];post=[p for p in rosters if p['time_ms']>=fresh]
    checks['post_selection_roster_same_party'] &= bool(post and all(p['time_ms']>=selected['time_ms'] and p['id']==rosters[0]['id'] and {x['name'] for x in p['members']}==names for p in post))
hits=[p for p in a['packets'] if p['type']=='encounter_hit' and p['direction']=='rx'];strikes=lambda c:[p for p in c['packets'] if p['type']=='encounter_strike' and p['direction']=='tx'];checks['exact_13_alternating_authoritative_hits']=len(strikes(a))==7 and len(strikes(b))==6 and [(p['source_name'],p['damage']) for p in hits]==[(a['name'],17),(b['name'],12)]*6+[(a['name'],6)] and hits[-1]['remaining_hp']==0
checks['exact_archive_three_live_digests']=a['archive_before']==a['archive_after_admission']==a['archive_after_rejoin'] and a['archive_before'][0]['sha256']=='048095605cfb73aa75ae2c2a604874f74b0cd8583a52df6749364c2e3b0cdd07'
assert all(checks.values()),checks
print(json.dumps({'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'checks':checks,'pass':sum(checks.values()),'total':len(checks)},indent=2))
