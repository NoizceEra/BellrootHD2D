"""Re-inspect exact finale receipts and reject damaged copies, not player saves."""
import argparse,copy,json,pathlib,tempfile
from run_earned_waystation_finale import classify,digest,INPUT,MARKER
p=argparse.ArgumentParser(description=__doc__);p.add_argument("--evidence",required=True,type=pathlib.Path);E=p.parse_args().evidence
hits=0
for choice in INPUT:
    src=E/(choice+"-input.json");output=E/choice/"save/continued.json"
    raw=(E/choice/"run.log").read_text(encoding="utf8",errors="replace")
    receipt=json.loads((E/choice/"receipt.json").read_bytes())
    reference=json.loads(output.read_bytes())
    actual=classify(src,output,raw,receipt["exit"],choice)
    assert all(actual["criteria"].values()),[k for k,v in actual["criteria"].items() if not v]
    assert digest(src)==INPUT[choice] and digest(output)==receipt["output_sha256"] and digest(E/choice/"run.log")==receipt["log_sha256"]
    assert digest(E/choice/"earned_waystation_finale.gd")==receipt["fixture_sha256"]
    print(f"INDEPENDENT {choice}: {sum(actual['criteria'].values())}/{len(actual['criteria'])} exact checks")
    variants=[
      ("wrong branch",lambda d:d["flags"]["underroot_act"].update(choice="share" if choice=="preserve" else "preserve")),
      ("unearned ending",lambda d:d["flags"]["underroot_windgrass"]["records"].pop()),
      ("missing bridge",lambda d:d["flags"]["chests"].remove("plains_bridge_held")),
      ("missing shrine",lambda d:d["flags"]["chests"].remove("plains_waystation_lantern_seen")),
      ("duplicate shrine",lambda d:d["flags"]["chests"].append("plains_waystation_lantern_seen")),
      ("missing glimpse",lambda d:d["flags"]["chests"].remove("story_glimpse_seen")),
      ("duplicate glimpse",lambda d:d["flags"]["chests"].append("story_glimpse_seen")),
      ("unearned optional letter",lambda d:d["flags"]["chests"].append("chimecross_wren_letter_seen")),
      ("missing testimony",lambda d:d["flags"]["testimonies"].remove("windgrass-waystation")),
      ("duplicate testimony",lambda d:d["flags"]["testimonies"].append("windgrass-waystation")),
      ("forged coins",lambda d:d["flags"].update(coins=d["flags"]["coins"]+1)),
      ("forged xp",lambda d:d.update(xp=d["xp"]+1)),
      ("forged gear",lambda d:d["flags"]["bag"].update(w_bow4=999)),
      ("forged mastery",lambda d:d["flags"]["mastery"].update(bow=999999999)),
      ("forged watch",lambda d:d["flags"]["plains_watch"]["cleared"].append("prairie_dustcloak")),
      ("lost archive",lambda d:d["flags"]["underroot_unaa"]["records"].pop()),
      ("wrong camp",lambda d:d["flags"].update(exterior_camp="great_plains_frontier")),
      ("unsafe position",lambda d:d.update(pos=[1478,405])),
      ("lost companion",lambda d:d["flags"].update(companion="other")),
    ]
    with tempfile.TemporaryDirectory() as td:
        out=pathlib.Path(td)/"mutated.json"
        for name,mutate in variants:
            damaged=copy.deepcopy(reference);mutate(damaged);out.write_text(json.dumps(damaged),encoding="utf8")
            assert classify(src,out,raw,0,choice)["status"]=="FAIL",name;hits+=1
    mutations=[
      ("walk omitted",raw.replace("PASS ordinary walk to final Waystation report","omitted"),0),
      ("HUD missing",raw.replace("PASS actual visible shrine prompt","omitted"),0),
      ("reread missing",raw.replace("PASS actual shrine repeat prompt","omitted"),0),
      ("save-failure test missing",raw.replace("PASS failed final save refuses completion, exact durable checkpoint retained","omitted"),0),
      ("failed-save warning omitted",raw.replace("WARNING: Bellroot save could not be committed; previous checkpoint retained","omitted"),0),
      ("extra warning",raw+"\nWARNING: unrelated warning\n",0),
      ("credits omitted",raw.replace("PASS actual title, completion and credits","omitted"),0),
      ("glimpse omitted",raw.replace("PASS ordinary final scene completion durably recorded once","omitted"),0),
      ("reload omitted",raw.replace("PASS actual durable final reload, no forced epilogue","omitted"),0),
      ("replay omitted",raw.replace("PASS replay is read-only, glimpse not repeated","omitted"),0),
      ("error",raw+"\nERROR: negative control\n",0),
      ("marker omitted",raw.replace(MARKER,"omitted "),0),
      ("nonzero exit",raw,1),
    ]
    for name,dmg,status in mutations:
        assert classify(src,output,dmg,status,choice)["status"]=="FAIL",name;hits+=1
    print(f"NEGATIVES {choice}: {len(variants)+len(mutations)} rejected")
a,b=[json.loads((E/c/"save/continued.json").read_bytes()) for c in INPUT]
assert {x for x in a["flags"]["chests"] if x!="plains_scout_book_whole"}=={x for x in b["flags"]["chests"] if x!="plains_scout_book_brief"}
for key in ("underroot_plains","underroot_windgrass","underroot_unaa","underroot_expedition","gear","companion","exterior_camp","testimonies"):assert a["flags"][key]==b["flags"][key],key
assert a["flags"]["underroot_act"]["choice"]=="preserve" and b["flags"]["underroot_act"]["choice"]=="share"
print(f"INDEPENDENT pair: equivalent authored story membership except preserved choices; {hits}/{hits} negative controls rejected")
