#!/usr/bin/env python3
"""Verify exact integrated Wave20 real browser receipt, beyond general exploration checks."""
import argparse,hashlib,json,pathlib
from verify_exploration_browser_receipt import verify

def exact(report,commit,pck_sha,wasm_sha):
    r=report;e=r["client"]; checks=verify(r)
    checks.update({
        "exact_tested_source":r["source_head"]==commit and r["release"]["commit"]==commit,
        "exact_export_hashes":r["web_hashes"]["index.pck"]==pck_sha and r["web_hashes"]["index.wasm"]==wasm_sha,
        "explicit_before_admission_rejoin_archive":bool(e.get("archive_before")) and e["archive_before"]==e.get("archive_after_admission")==e.get("archive_after_rejoin"),
        "all_actual_runner_gates":r.get("passed") is True and len(r["checks"])==22 and all(r["checks"].values()) and "failure" not in r,
        "only_synthetic_reconnect":r["final"]["counts"]["connections"]==2 and r["final"]["counts"]["authSignups"]==1 and r["final"]["counts"]["authRefresh"]==0,
    })
    assert all(checks.values()),[k for k,v in checks.items() if not v]
    return checks

if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("report",type=pathlib.Path);ap.add_argument("--release-commit",required=True);ap.add_argument("--pck-sha256",required=True);ap.add_argument("--wasm-sha256",required=True);args=ap.parse_args()
    raw=args.report.read_bytes();r=json.loads(raw);c=exact(r,args.release_commit,args.pck_sha256,args.wasm_sha256)
    print(json.dumps({"passed":True,"checks":c,"count":len(c),"report_sha256":hashlib.sha256(raw).hexdigest()},indent=2))
