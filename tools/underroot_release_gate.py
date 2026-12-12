"""Underroot release evidence audit. Read-only; never deploys.
Exit 0 only when all original milestones are accepted and supplied build IDs
match. Exit 2 for an honest HOLD, 1 for malformed/missing evidence.
Local verification is not independent acceptance.
"""
import argparse, hashlib, json, re, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
SHA=re.compile(r"^[0-9a-f]{40}$")
def read(path):return json.loads(path.read_text(encoding="utf-8"))
def audit(tracker, package, release, web, client, server):
    rows=tracker["milestones"]
    expected={f"UR{i:02d}.{j}" for i in range(8) for j in range(1,5)}|{"G01","G02","G03"}
    ids=[r["id"] for r in rows]
    if len(ids)!=35 or set(ids)!=expected:raise ValueError("milestone identity mismatch")
    sha=release["commit"]
    if not SHA.fullmatch(sha) or package["source_commit"]!=sha:raise ValueError("local manifest SHA mismatch")
    for name in ("index.html","index.js","index.wasm","index.pck"):
        f=web/name;entry=package["files"][name]
        if f.stat().st_size!=entry["bytes"] or hashlib.sha256(f.read_bytes()).hexdigest()!=entry["sha256"]:
            raise ValueError("artifact integrity failed: "+name)
    if release["pck_bytes"]!=package["files"]["index.pck"]["bytes"] or release["wasm_bytes"]!=package["files"]["index.wasm"]["bytes"]:
        raise ValueError("release byte mismatch")
    open_ids=[r["id"] for r in rows if r["status"]!="Accepted" or not r.get("evidence") or r.get("reviewer","").startswith("Unassigned") or not r.get("reviewer")]
    blockers=[]
    if open_ids:blockers.append("Original acceptance incomplete")
    if not SHA.fullmatch(client or "") or not SHA.fullmatch(server or "") or client!=server or client!=sha:blockers.append("Exact hosted client/server candidate not established")
    return {"decision":"HOLD" if blockers else "EVIDENCE_ELIGIBLE_FOR_OWNER_REVIEW","candidate":sha,"client":client,"server":server,"open_milestones":open_ids,"blockers":blockers}
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--tracker",type=Path,default=ROOT/"docs/underroot/UNDERROOT_TRACKER.json")
    p.add_argument("--package",type=Path,required=True)
    p.add_argument("--web",type=Path,default=ROOT/"build/web")
    p.add_argument("--client",default="")
    p.add_argument("--server",default="")
    p.add_argument("--out",type=Path)
    args=p.parse_args()
    try:
        result=audit(read(args.tracker),read(args.package),read(args.web/"release.json"),args.web,args.client,args.server)
    except (ValueError,KeyError,TypeError,OSError) as exc:
        print(f"INVALID EVIDENCE: {exc}",file=sys.stderr);return 1
    data=json.dumps(result,indent=2)
    print(data)
    if args.out:args.out.write_text(data+"\n",encoding="utf-8")
    return 2 if result["blockers"] else 0
if __name__=="__main__":sys.exit(main())
