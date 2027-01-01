"""Re-inspect actual earned bridge receipts; reject damaged evidence copies."""
import argparse, copy, json, pathlib, tempfile
from run_earned_borrowed_lamp_bridge_route import classify, digest, INPUT, MARKER
p=argparse.ArgumentParser(description=__doc__);p.add_argument('--evidence',required=True,type=pathlib.Path); E=p.parse_args().evidence
hits=0
for choice in INPUT:
    src=E/(choice+'-input.json'); output=E/choice/'save/continued.json'; raw=(E/choice/'run.log').read_text(encoding='utf8',errors='replace'); receipt=json.loads((E/choice/'receipt.json').read_bytes()); reference=json.loads(output.read_bytes())
    actual=classify(src,output,raw,receipt['exit'],choice)
    assert all(actual['criteria'].values()),[k for k,v in actual['criteria'].items() if not v]
    assert digest(src)==INPUT[choice] and digest(output)==receipt['output_sha256'] and digest(E/choice/'run.log')==receipt['log_sha256']
    assert digest(E/choice/'earned_borrowed_lamp_bridge_route.gd')==receipt['fixture_sha256']
    print(f"INDEPENDENT {choice}: {sum(actual['criteria'].values())}/{len(actual['criteria'])} exact checks")
    variants=[
       ('wrong branch',lambda d:d['flags']['underroot_act'].update(choice='share' if choice=='preserve' else 'preserve')),
       ('missing lamp',lambda d:d['flags']['chests'].remove('plains_scout_lamp')),
       ('missing fire',lambda d:d['flags']['chests'].remove('plains_scout_fires_2')),
       ('missing tally',lambda d:d['flags']['chests'].remove('plains_scout_tally_4')),
       ('missing edge',lambda d:d['flags']['chests'].remove('plains_scout_edge')),
       ('missing bridge',lambda d:d['flags']['chests'].remove('plains_bridge_held')),
       ('double bridge',lambda d:d['flags']['chests'].append('plains_bridge_held')),
       ('wrong book',lambda d:d['flags']['chests'].append('plains_scout_book_brief' if choice=='preserve' else 'plains_scout_book_whole')),
       ('forged coins',lambda d:d['flags'].update(coins=d['flags']['coins']+1)),
       ('forged xp',lambda d:d.update(xp=d['xp']+1)),
       ('forged gear',lambda d:d['flags']['bag'].update(w_bow4=999)),
       ('forged mastery',lambda d:d['flags']['mastery'].update(bow=999999999)),
       ('extra creature',lambda d:d['flags']['renaissance']['creatures'].update(shrill=999)),
       ('forged watch',lambda d:d['flags']['plains_watch']['cleared'].append('prairie_dustcloak')),
       ('lost archival record',lambda d:d['flags']['underroot_unaa']['records'].pop()),
       ('wrong safe camp',lambda d:d.update(pos=[1300,400])),
       ('lost companion',lambda d:d['flags'].update(companion='other')),
    ]
    with tempfile.TemporaryDirectory() as td:
        dest=pathlib.Path(td)/'mutated.json'
        for name, mutate in variants:
            changed=copy.deepcopy(reference);mutate(changed);dest.write_text(json.dumps(changed),encoding='utf8');assert classify(src,dest,raw,0,choice)['status']=='FAIL',name;hits+=1
    mutations=[('early gate omitted',raw.replace('PASS bridge refuses before borrowed lamp without state grant','omitted'),0),('partial fire omitted',raw.replace('PASS actual partial fire circuit reload','omitted'),0),('ordered tally omitted',raw.replace('PASS out-of-order tally inaccessible','omitted'),0),('combat omitted',raw.replace('PASS actual legal bridge wave defeated 2','omitted'),0),('early grant check omitted',raw.replace('PASS switch dialogue no early dawn grant','omitted'),0),('repeat omitted',raw.replace('PASS post-bridge repeat idempotent; final report still owed','omitted'),0),('error',raw+'\nERROR: negative control\n',0),('reload omitted',raw.replace('RELOAD TYPED ','omitted '),0),('marker omitted',raw.replace(MARKER,'omitted '),0),('nonzero exit',raw,1)]
    for label,damaged,status in mutations:assert classify(src,output,damaged,status,choice)['status']=='FAIL',label;hits+=1
    print(f'NEGATIVES {choice}: {len(variants)+len(mutations)} rejected')
a,b=[json.loads((E/c/'save/continued.json').read_bytes()) for c in INPUT]
assert {x for x in a['flags']['chests'] if x!='plains_scout_book_whole'}=={x for x in b['flags']['chests'] if x!='plains_scout_book_brief'}
for key in ('underroot_plains','underroot_windgrass','underroot_unaa','underroot_expedition','gear','companion','exterior_camp'):assert a['flags'][key]==b['flags'][key],key
assert a['flags']['underroot_act']['choice']=='preserve' and b['flags']['underroot_act']['choice']=='share'
print(f'INDEPENDENT pair: equivalent authored story membership except preserved choices; {hits}/{hits} negative controls rejected')
