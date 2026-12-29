#!/usr/bin/env python3
"""Independent redacted one-browser Sentinel receipt verifier (no DB changes)."""
import argparse, hashlib, json, pathlib, math
def verify(path):
    raw=path.read_bytes()
    r=json.loads(raw)
    assert r["single_client_only"] and r["variant"]=="candidate" and r["delay_per_direction_ms"]==80
    assert len(r["clients"])==1
    c=r["clients"][0]; packets=c["packets"]
    picks=lambda kind,direction:[p for p in packets if p["type"]==kind and p["direction"]==direction]
    selected=picks("character_selected","rx"); joins=picks("join","tx"); welcome=picks("welcome","rx")
    hits=[p for p in picks("encounter_hit","rx") if p.get("id")=="grove_sentinel"]
    strikes=picks("encounter_strike","tx")
    reward=[p for p in picks("progression_reward","rx") if p.get("source")=="grove_sentinel"]
    before=r["before_combat"]; after=r["after_combat"]; final=r["database"]
    b=before["characters"][0]; a=after["characters"][0]; f=final["characters"][0]
    pos=r["combat_position"]
    identity=b["character_id"]; handle=b["handle"]
    checks={
      "runner_20_checks_passed":r.get("passed") is True and len(r["checks"])==20 and all(r["checks"].values()),
      "signed_original_character":len(joins)==len(welcome)==len(selected)==2 and all(x.get("signed") and not x.get("has_guest") and x.get("realm_mode")=="persistent_realm_v1" for x in joins) and len({x["id"] for x in welcome})==1 and all(x["character"]["character_id"]==identity for x in selected),
      "authored_genuine_keyboard_range":pos in picks("position_ack","rx") and 3.3<=math.hypot(pos["x"]-5,pos["z"]-4)<=4.1 and any(abs(x.get("dx",0))>.1 for x in picks("input","tx")),
      "eleven_authoritative_ui_strikes":len(strikes)==len(hits)==11 and all(x["target_id"]=="grove_sentinel" for x in strikes) and [x["damage"] for x in hits]==[17]*10+[10] and hits[-1]["defeated"] and hits[-1]["remaining_hp"]==0 and all(x["source_name"]==handle and x["action"]=="strike" for x in hits),
      "one_server_reward_exact":len(reward)==1 and reward[0]["scope"]=="verified_character" and reward[0]["earned"]=={"xp":30,"coins":6,"sentinel_leaf":1} and reward[0]["duplicate"] is False,
      "durable_character_delta":int(b["xp"])==int(b["coins"])==0 and int(a["xp"])==30 and int(a["coins"])==6 and f==a and selected[-1]["character"]["xp"]=="30" and selected[-1]["character"]["coins"]=="6",
      "one_durable_receipt":before["receipts"]==0 and after["receipts"]==final["receipts"]==1 and after["rewardReceipts"]==final["rewardReceipts"]==[{"handle":handle,"kind":"server_reward","mutation_id":reward[0]["receipt_id"]}],
      "inventory_and_quest_durable":after["inventory"]==final["inventory"] and after["quests"]==final["quests"]==[{"handle":handle,"quest_id":"grove_vigil","stage":1}] and {"handle":handle,"item_id":"sentinel_leaf","quantity":"1"} in final["inventory"] and not any(x["item_id"]=="sentinel_leaf" for x in before["inventory"]),
      "offline_archive_digest_and_assertion":c["archive_before"]==c["archive_after_admission"] and len(c["archive_before"])==1 and c["archive_before"][0]["sha256"]=="048095605cfb73aa75ae2c2a604874f74b0cd8583a52df6749364c2e3b0cdd07" and r["checks"]["archive_unchanged_after_reconnect"] is True,
      "no_legacy_transfer_or_errors":before["legacySaves"]==after["legacySaves"]==final["legacySaves"]==0 and not any(x["type"] in {"save_get","save_put","save_peek"} for x in packets if x["direction"]=="tx") and not any(c[k] for k in ("nonlocal_requests","http_errors","page_errors","engine_errors")) and not picks("error","rx"),
    }
    assert all(checks.values()),checks
    return {"raw_report_sha256":hashlib.sha256(raw).hexdigest(),"checks":checks,"pass":sum(checks.values()),"total":len(checks),"note":"The archive's final byte equality is a live-run assertion, not an independently recomputed final digest."}
if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("report",type=pathlib.Path);args=ap.parse_args()
    print(json.dumps(verify(args.report),indent=2))
