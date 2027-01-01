"""Re-inspect actual receipts and reject deliberately damaged evidence copies."""
import argparse, copy, json, pathlib, tempfile
from run_earned_watch_scout_route import classify, digest, INPUT, MARKER

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--evidence",required=True,type=pathlib.Path)
args=parser.parse_args()
E=args.evidence
hits=0
for choice in INPUT:
    src=E/(choice+"-input.json")
    output=E/choice/"save/continued.json"
    raw=(E/choice/"run.log").read_text(encoding="utf8",errors="replace")
    receipt=json.loads((E/choice/"receipt.json").read_bytes())
    reference=json.loads(output.read_bytes())
    actual=classify(src,output,raw,receipt["exit"],choice)
    assert all(actual["criteria"].values()),[k for k,v in actual["criteria"].items() if not v]
    assert digest(src)==INPUT[choice] and digest(output)==receipt["output_sha256"]
    assert digest(E/choice/"run.log")==receipt["log_sha256"]
    assert digest(E/choice/"earned_watch_scout_route.gd")==receipt["fixture_sha256"]
    print(f"INDEPENDENT {choice}: {sum(actual['criteria'].values())}/{len(actual['criteria'])} exact checks")
    variants=[
       ("wrong branch",lambda d:d["flags"]["underroot_act"].update(choice="share" if choice=="preserve" else "preserve")),
       ("missing horn",lambda d:d["flags"]["chests"].remove("plains_watch_horns_3")),
       ("missing scout rescue",lambda d:d["flags"]["chests"].remove("plains_scout_found")),
       ("early borrowed lamp",lambda d:d["flags"]["chests"].append("plains_scout_lamp")),
       ("missing whistle",lambda d:d["flags"]["chests"].remove("plains_scout_whistle_1")),
       ("wrong watch book",lambda d:d["flags"]["chests"].append("plains_scout_book_brief" if choice=="preserve" else "plains_scout_book_whole")),
       ("early bridge",lambda d:d["flags"]["chests"].append("plains_bridge_held")),
       ("forged coins",lambda d:d["flags"].update(coins=d["flags"]["coins"]+1)),
       ("forged xp",lambda d:d.update(xp=d["xp"]+1)),
       ("forged gear",lambda d:d["flags"]["bag"].update(w_bow4=1)),
       ("forged mastery",lambda d:d["flags"]["mastery"].update(bow=999999999)),
       ("extra enemy",lambda d:d["flags"]["renaissance"]["creatures"].update(shrill=999)),
       ("forged watch",lambda d:d["flags"]["plains_watch"]["cleared"].append("prairie_dustcloak")),
       ("lost archival record",lambda d:d["flags"]["underroot_unaa"]["records"].pop()),
       ("changed safe camp",lambda d:d.update(pos=[1300,400])),
       ("lost companion",lambda d:d["flags"].update(companion="other")),
    ]
    with tempfile.TemporaryDirectory() as td:
        p=pathlib.Path(td)/"mutated.json"
        for name,mutate in variants:
            o=copy.deepcopy(reference); mutate(o);p.write_text(json.dumps(o),encoding="utf8")
            assert classify(src,p,raw,0,choice)["status"]=="FAIL",name
            hits+=1
    for label,damaged,status in [
       ("horn clue omitted",raw.replace("PASS read actual horns clue without grant","omitted"),0),
       ("reset omitted",raw.replace("PASS wrong second whistle resets only whistle keys","omitted"),0),
       ("missing field combat",raw.replace("PASS actual wave defeated 2","omitted"),0),
       ("missing conclusion",raw.replace("PASS earned and durable scout hold","omitted"),0),
       ("error",raw+"\nERROR: injected strict negative control\n",0),
       ("typed reload omitted",raw.replace("RELOAD TYPED ","omitted "),0),
       ("marker omitted",raw.replace(MARKER,"omitted "),0),
       ("exit fail",raw,1)
    ]:
        assert classify(src,output,damaged,status,choice)["status"]=="FAIL",label
        hits+=1
    print(f"NEGATIVES {choice}: {len(variants)+8}/{len(variants)+8} rejected")
a,b=[json.loads((E/c/"save/continued.json").read_bytes()) for c in INPUT]
assert [x for x in a["flags"]["chests"] if x!="plains_scout_book_whole"]==[x for x in b["flags"]["chests"] if x!="plains_scout_book_brief"]
for k in ("underroot_plains","underroot_windgrass","underroot_unaa","underroot_expedition","gear","companion","exterior_camp"):
    assert a["flags"][k]==b["flags"][k],k
assert a["flags"]["underroot_act"]["choice"]=="preserve" and b["flags"]["underroot_act"]["choice"]=="share"
print(f"INDEPENDENT pair: canonical story identity except two authored choices, {hits}/{hits} negative controls; randomized legal loot independently verified")
