#!/usr/bin/env python3
from pathlib import Path
import argparse,hashlib,json,subprocess,sys
from verify_party_lifecycle_receipt import verify,find
ap=argparse.ArgumentParser();ap.add_argument("receipt",type=Path);raw_path=ap.parse_args().receipt
report=json.loads(raw_path.read_bytes())
def sh(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
a,b=report["clients"];ap,bp=a["packets"],b["packets"]
checks={
"exact_artifact_source":report["artifact_release"]["commit"]==report["server_source_commit"]=="ec01f6f2ebde9e4285a39c257121de2568f88ce2",
"exact_boot_hash":report["artifact_boot_sha256"]=="0349af8360034aa5047b19e534de5c4d847798dc34c82a13a7412143b2c57a68",
"exact_wasm_hash":report["artifact_wasm_sha256"]=="fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0",
"exact_source_tree":subprocess.check_output(["git","rev-parse","ec01f6f2ebde9e4285a39c257121de2568f88ce2^{tree}"],text=True).strip()=="43a3e2312f815b0b766c6e7bc84d3205d560ed3f",
"normal_ui_transport":report["fixture_slot"]=="six" and report["renderer"]=="d3d11" and report["delay_per_direction_ms"]==80 and report["separate_processes"] and not report["physical_device"],
"no_official_endpoint":report["artifact_release"]["world_endpoint"]=="",
"actual_two_synthetic_accounts":report.get("database",{}).get("counts",{}).get("authSignups")==2,
}
receipt={**checks,**verify(report)}
initial=find(bp,"party_invite");cancel=find(ap,"party_leave","tx",after=(initial or {}).get("time_ms",-1));accept=find(bp,"party_accept","tx",after=(cancel or {}).get("time_ms",-1));reject=find(bp,"error",after=(accept or {}).get("time_ms",-1),pred=lambda p:p.get("code")=="invalid_party_invite")
decline=find(bp,"party_decline","tx")
fresh=find(bp,"party_invite",after=(decline or {}).get("time_ms",-1))
final_accept=find(bp,"party_accept","tx",after=(fresh or {}).get("time_ms",-1))
left=find(bp,"party_left")
times={"initial_invite_to_cancel_ms":cancel["time_ms"]-initial["time_ms"] if initial and cancel else None,"cancel_to_stale_accept_ms":accept["time_ms"]-cancel["time_ms"] if accept and cancel else None,"stale_accept_to_authoritative_refusal_ms":reject["time_ms"]-accept["time_ms"] if reject and accept else None,"decline_to_fresh_invite_ms":fresh["time_ms"]-decline["time_ms"] if fresh and decline else None,"fresh_invite_to_accept_ms":final_accept["time_ms"]-fresh["time_ms"] if final_accept and fresh else None,"explicit_leave_ack_ms":left["time_ms"]-find(bp,"party_leave","tx")["time_ms"] if left and find(bp,"party_leave","tx") else None}
out={"raw_sha256":sh(raw_path),"source":report["server_source_commit"],"artifact":report["artifact_release"],"runner_checks":len(report["checks"]),"runner_passes":sum(report["checks"].values()),"checks":receipt,"timings":times,"passed":bool(report["passed"] and receipt and all(receipt.values()))}
print(json.dumps(out,indent=2))
raise SystemExit(0 if out["passed"] else 1)
