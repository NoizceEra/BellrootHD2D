"""Independently re-evaluate genuine Windgrass receipt and reject forged evidence copies."""
import argparse, copy, json, pathlib, tempfile, unittest
from run_earned_windgrass_route import classify, digest, INPUT, MARKER
PARSER=argparse.ArgumentParser(description=__doc__)
PARSER.add_argument("--evidence",required=True,type=pathlib.Path)
ARGS=PARSER.parse_args()
E=ARGS.evidence

def check_original(choice):
    src=E/(choice+"-input.json")
    output=E/choice/"save/continued.json"
    raw=(E/choice/"run.log").read_text(encoding="utf8",errors="replace")
    receipt=json.loads((E/choice/"receipt.json").read_bytes())
    result=classify(src,output,raw,receipt["exit"],choice)
    assert all(result["criteria"].values()), [k for k,v in result["criteria"].items() if not v]
    assert digest(src)==INPUT[choice] and digest(output)==receipt["output_sha256"]
    assert digest(E/choice/"run.log")==receipt["log_sha256"]
    assert digest(E/choice/"earned_windgrass_route.gd")==receipt["fixture_sha256"]
    print(f"INDEPENDENT {choice}: {sum(result['criteria'].values())}/{len(result['criteria'])} exact checks")
    return src,output,raw

def verify_mutations(choice,src,output,raw):
    reference=json.loads(output.read_bytes())
    tests=[
        ("wrong choice",lambda d:d["flags"]["underroot_act"].update(choice="share" if choice=="preserve" else "preserve")),
        ("early finale",lambda d:d["flags"]["underroot_windgrass"]["records"].append("waystation")),
        ("missing contact",lambda d:d["flags"]["underroot_windgrass"]["records"].pop()),
        ("missing relay",lambda d:d["flags"]["chests"].remove("plains_watch_relay_3")),
        ("extra chest",lambda d:d["flags"]["chests"].append("plains_bridge_held")),
        ("wrong watch choice",lambda d:d["flags"]["chests"].remove("plains_posts_compared_reply")),
        ("wrong camp",lambda d:d["flags"].update(exterior_camp="great_plains_windgrass")),
        ("unsafe saved position",lambda d:d.update(pos=[1450,400])),
        ("forged coins",lambda d:d["flags"].update(coins=d["flags"]["coins"]+1)),
        ("forged XP",lambda d:d.update(xp=d["xp"]+1)),
        ("forged bag",lambda d:d["flags"]["bag"].update(rushbarb=99)),
        ("forged watch ledger",lambda d:d["flags"].update(plains_watch={"schema":1,"cleared":["prairie_dustcloak"]})),
        ("wrong class",lambda d:d.update({"class":"bellstaff"})),
        ("lost testimony",lambda d:d["flags"]["testimonies"].pop()),
        ("altered archive",lambda d:d["flags"]["underroot_unaa"]["records"].pop()),
        ("lost companion",lambda d:d["flags"].update(companion="other")),
    ]
    hits=0
    with tempfile.TemporaryDirectory() as td:
        p=pathlib.Path(td)/"mutated.json"
        for name,mutation in tests:
            data=copy.deepcopy(reference);mutation(data);p.write_text(json.dumps(data),encoding="utf8")
            rec=classify(src,p,raw,0,choice)
            assert rec["status"]=="FAIL",name
            hits+=1
        for name,mutated in (
            ("missing actual travel",raw.replace("PASS actual Windgrass Reach stream","omitted")),
            ("missing waystation refusal",raw.replace("PASS actual waystation explicitly refuses early conclusion","omitted")),
            ("missing route reward trace",raw.replace("WATCH DEFEATED ","omitted ")),
            ("script diagnostic",raw+"\nERROR: injected negative-control diagnostic\n"),
            ("missing complete marker",raw.replace(MARKER,"omitted ")),
            ("wrong run status",raw),
        ):
            rec=classify(src,output,mutated,1 if name=="wrong run status" else 0,choice)
            assert rec["status"]=="FAIL",name
            hits+=1
    print(f"NEGATIVE {choice}: {hits}/{len(tests)+6} mutations rejected")
    return hits

if __name__=="__main__":
    count=0
    for choice in INPUT:
        src,output,raw=check_original(choice)
        count+=verify_mutations(choice,src,output,raw)
    a,b=[json.loads((E/c/"save/continued.json").read_bytes()) for c in INPUT]
    assert all(a[k]==b[k] for k in a if k not in ("_checksum","saved_at","flags"))
    assert all(a["flags"][k]==b["flags"][k] for k in a["flags"] if k!="underroot_act")
    assert a["flags"]["underroot_act"]["choice"]=="preserve" and b["flags"]["underroot_act"]["choice"]=="share"
    print(f"INDEPENDENT pair: equivalent progression except authored choice; {count}/{count} controls passed")
