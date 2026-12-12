"""Single compact Underroot finish-line view; the original evidence ledger remains authoritative."""
import argparse
import json
from collections import Counter
from pathlib import Path
from underroot_breadth_gate import audit, CANONICAL_IDS

ROOT=Path(__file__).resolve().parents[1]
GROUPS={
 "U1":("Expedition world and story",tuple(f"UR{i:02d}.{j}" for i in range(4) for j in range(1,5))+("UR04.1","UR04.3")),
 "U2":("Combat and progression",("UR04.2","UR04.4")+tuple(f"UR05.{j}" for j in range(1,5))),
 "U3":("Campaign finale and integration",tuple(f"UR06.{j}" for j in range(1,5))+("UR07.1",)),
 "RELEASE":("One release and operations gate",("UR07.2","UR07.3","UR07.4","G01","G02","G03")),
}
VERIFIED={"Local verified","Hosted verified","Accepted"}
def summarize(tracker):
 result=audit(tracker)
 if not result["valid"]:raise ValueError("Invalid original evidence tracker")
 assigned=[mid for _,members in GROUPS.values() for mid in members]
 if len(assigned)!=35 or set(assigned)!=CANONICAL_IDS:raise ValueError("Finish-line mapping must cover every original ID exactly once")
 rows={x["id"]:x for x in tracker["milestones"]}
 packages=[]
 for key,(title,members) in GROUPS.items():
  counts=Counter(rows[mid]["status"] for mid in members)
  remaining=[{"id":mid,"title":rows[mid]["title"],"status":rows[mid]["status"]} for mid in members if rows[mid]["status"] not in VERIFIED]
  accepted=all(rows[mid]["status"]=="Accepted" for mid in members)
  state="Accepted" if accepted else "Blocked" if counts["Blocked"] else "In progress" if remaining else "Local verified; acceptance pending"
  packages.append({"id":key,"title":title,"state":state,"locally_verified":sum(counts[v] for v in VERIFIED),"evidence_items":len(members),"remaining":remaining,"members":list(members)})
 return {"packages":packages,"development_objectives":3,"release_gates":1,"original_evidence_items":35,"original_status_counts":dict(Counter(x["status"] for x in rows.values())),"release_ready":all(x["state"]=="Accepted" for x in packages)}
def main():
 parser=argparse.ArgumentParser(description=__doc__)
 parser.add_argument("--tracker",type=Path,default=ROOT/"docs/underroot/UNDERROOT_TRACKER.json")
 args=parser.parse_args()
 print(json.dumps(summarize(json.loads(args.tracker.read_text(encoding="utf-8"))),indent=2))
if __name__=="__main__":main()
