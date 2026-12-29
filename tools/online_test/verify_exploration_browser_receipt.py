#!/usr/bin/env python3
"""Reclassify an actual isolated browser exploration report from packets and DB snapshots."""
import argparse,hashlib,json,math,pathlib

def verify(report):
    r=report;e=r["client"]; packets=e["packets"]; name=e["name"]
    a,d,re,final=(r[k] for k in ("admission","after_discovery","after_reentry","final"))
    cid=r["selected_character_id"]
    def hero(snapshot):
        rows=[h for h in snapshot["characters"] if h["handle"]==name and h["character_id"]==cid]
        assert len(rows)==1 and len(snapshot["characters"])==1
        return rows[0]
    def dist(p):return math.hypot(float(p["x"])-2.8,float(p["z"])+2.5)
    def packets_of(t,direction="rx"):return [p for p in packets if p["type"]==t and p["direction"]==direction]
    joins=packets_of("join","tx")
    sels=packets_of("character_selected")
    props=packets_of("progression_state")
    rewards=packets_of("progression_reward")
    acks=packets_of("position_ack")
    receipt=rewards[0] if len(rewards)==1 else {}
    checks={
        "exact_capability_boundary":all("exploration_discovery_v1" in w["features"] and not {"living_world_v1","economy_v1","cloud_save_v1"}.intersection(w["features"]) for w in packets_of("welcome")) and len(packets_of("welcome"))==2,
        "one_synthetic_account_two_signed_joins":len(joins)==2 and all(p.get("signed") and not p.get("has_guest") and p.get("realm_mode")=="persistent_realm_v1" for p in joins) and final["counts"]["authSignups"]==1 and final["counts"]["connections"]==2,
        "same_character_selected_twice":len(sels)==2 and all(p["character"]["character_id"]==cid for p in sels) and [int(p["character"]["xp"]) for p in sels]==[0,12],
        "exact_fresh_admission":int(hero(a)["level"])==1 and int(hero(a)["xp"])==0 and int(hero(a)["coins"])==0 and a["receipts"]==0,
        "ordinary_nonzero_movement":any(p["direction"]=="tx" and p["type"]=="input" and (abs(p.get("dx",0))>.1 or abs(p.get("dz",0))>.1) for p in packets),
        "actual_server_radius_crossing":any(dist(p)<=4 for p in acks if "x" in p and "z" in p) and dist(r["discovery_position"])<=3 and dist(r["left_position"])>4.15 and dist(r["reentry_position"])<3 and all(any(abs(p["x"]-x["x"])<1e-5 and abs(p["z"]-x["z"])<1e-5 for p in acks if "x" in p and "z" in p) for x in [r["discovery_position"],r["left_position"],r["reentry_position"]]),
        "exact_discovery_reward":receipt.get("scope")=="verified_character" and receipt.get("source")=="exploration:chimecross_root_patch" and receipt.get("earned")=={"xp":12,"coins":0,"root_fibre":0} and not receipt.get("duplicate",False) and receipt.get("receipt_id")==d["rewardReceipts"][0]["mutation_id"],
        "reward_after_selected_in_radius":bool(rewards and sels and sels[0]["time_ms"]<receipt.get("time_ms",0) and any(dist(p)<=4 and p["time_ms"]<=receipt.get("time_ms",0) for p in acks if "x" in p and "z" in p)),
        "durable_one_receipt":d["receipts"]==re["receipts"]==final["receipts"]==1 and d["rewardReceipts"]==re["rewardReceipts"]==final["rewardReceipts"] and d["rewardReceipts"][0]["handle"]==name and d["rewardReceipts"][0]["kind"]=="server_reward",
        "durable_xp_and_no_gear_changes":all(int(hero(s)["xp"])==12 and int(hero(s)["level"])==1 and int(hero(s)["coins"])==0 for s in (d,re,final)) and a["inventory"]==d["inventory"]==re["inventory"]==final["inventory"] and a["quests"]==d["quests"]==re["quests"]==final["quests"],
        "authoritative_progress_after_rejoin":len(sels)==2 and any(p.get("scope")=="verified_character" and p.get("xp")==12 and p["time_ms"]>=sels[-1]["time_ms"] for p in props),
        "no_unsupported_or_legacy_writes":not any(p["direction"]=="tx" and p["type"] in {"living_gather","economy_get","save_get","save_put","save_peek"} for p in packets) and final["legacySaves"]==d["legacySaves"]==a["legacySaves"]==r["database_before"]["legacySaves"]==0,
        "archive_verified_by_runner":bool(e["archive_before"]) and r["checks"].get("archive_unchanged_admission") and r["checks"].get("archive_preserved") and (e.get("archive_after_admission",e["archive_before"])==e["archive_before"]==e.get("archive_after_rejoin",e["archive_before"])),
        "clean_local_transport_and_diagnostics":r["origin"].startswith("http://127.0.0.1:") and not r["release"]["world_endpoint"] and r["physical_device"] is False and not any(e[k] for k in ("page_errors","engine_errors","http_errors","nonlocal_requests"))
    }
    assert all(checks.values()),[k for k,v in checks.items() if not v]
    return checks

if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("report",type=pathlib.Path);p.add_argument("--release-commit");p.add_argument("--pck-sha256");p.add_argument("--wasm-sha256",default="fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0");a=p.parse_args();b=a.report.read_bytes();r=json.loads(b)
    checks=verify(r)
    if a.release_commit:checks["exact_release_commit"]=r["release"]["commit"]==a.release_commit
    if a.pck_sha256:checks["exact_pck_sha256"]=r["web_hashes"]["index.pck"]==a.pck_sha256
    checks["exact_wasm_sha256"]=r["web_hashes"]["index.wasm"]==a.wasm_sha256
    assert all(checks.values()),[k for k,v in checks.items() if not v]
    print(json.dumps({"passed":True,"checks":checks,"count":len(checks),"report_sha256":hashlib.sha256(b).hexdigest()},indent=2))
