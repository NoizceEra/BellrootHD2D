#!/usr/bin/env python3
"""Read-only independent packet/DB/archival verification of real Wave22 map/browser receipt."""
import argparse, hashlib, json, math
from pathlib import Path

def check_report(report_path, expect_bug=False):
    p=Path(report_path)
    r=json.loads(p.read_text(encoding="utf8"))
    c=r["client"];packets=c["packets"]
    def ps(kind,direction="rx"):return [x for x in packets if x.get("type")==kind and x.get("direction")==direction]
    checks={}
    def ck(name,cond):
        checks[name]=bool(cond)
    joins=ps("join","tx");selections=ps("character_selected")
    ck("signed_account_only",len(joins)>=2 and all(x["signed"] and not x["has_guest"] and x["realm_mode"]=="persistent_realm_v1" for x in joins))
    ck("same_character",len(selections)>=2 and all(x["character"]["character_id"]==r["selected_character_id"] for x in selections))
    ck("no_capability_enabling",all("living_world_v1" not in w["features"] and "economy_v1" not in w["features"] and "shared_skill_cast_v1" in w["features"] for w in ps("welcome")))
    ck("movement_packets",any(abs(x.get("dx",0))>.1 or abs(x.get("dz",0))>.1 for x in ps("input","tx")))
    ck("discrete_input_actions",len(ps("encounter_skill","tx"))==1 and all(x["target_id"]=="grove_sentinel" and x["slot"]==0 for x in ps("encounter_skill","tx")))
    canceled=r["cancel_packets"];intentional=r["tap_packets"]
    ck("cancel_has_expected_effect",len([x for x in canceled if x["type"]=="encounter_skill" and x["direction"]=="tx"])==0)
    ck("cancel_damage_expected",len([x for x in canceled if x["type"]=="encounter_hit" and x["direction"]=="rx" and x.get("damage",0)>0])==0)
    ck("deliberate_tap_transmitted",len([x for x in intentional if x["type"]=="encounter_skill" and x["direction"]=="tx"])==1)
    ck("deliberate_tap_dealt_damage",len([x for x in intentional if x["type"]=="encounter_hit" and x["direction"]=="rx" and x.get("damage",0)>0])==1)
    map_click=r["map_click_packets"]
    ck("map_strike_matches_expected",len([x for x in map_click if x.get("type")=="encounter_strike" and x.get("direction")=="tx"])==(1 if expect_bug else 0))
    ck("map_damage_matches_expected",len([x for x in map_click if x.get("type")=="encounter_hit" and x.get("direction")=="rx" and x.get("damage",0)>0])==(1 if expect_bug else 0))
    ck("all_strikes_match_map_case",len(ps("encounter_strike","tx"))==(1 if expect_bug else 0))
    ck("map_keyboard_no_cast",r["checks"]["map_key_never_casts"])
    ck("screenshots_cover_close_and_reopen",all((p.parent/n).is_file() for n in ("touch_menu_map.png","map_pin_after_click.png","map_closed_keyboard.png","map_reopened_keyboard.png","map_closed_escape.png")))
    stick=r["stick_packets"]
    ck("stick_actually_moved",any(abs(x.get("dx",0))>.1 or abs(x.get("dz",0))>.1 for x in stick))
    ck("stick_cancel_neutralized",stick and abs(stick[-1].get("dx",0))<.01 and abs(stick[-1].get("dz",0))<.01)
    checkpoint=r.get("checkpoint_before_drop")
    if checkpoint is None:
        # Older baseline recorder preserved all packets; use last acknowledged
        # movement of the first selected generation (before re-admission).
        second_join=joins[-1]["time_ms"]
        ack=[x for x in ps("position_ack") if x["time_ms"]<second_join][-1]
        checkpoint={"x":ack["x"],"z":ack["z"]}
    ch=selections[-1]["character"];db=r["final"]["characters"][0]
    ck("durable_position",math.hypot(float(ch["pos_x"])-checkpoint["x"],float(ch["pos_z"])-checkpoint["z"])<.15 and math.hypot(float(db["pos_x"])-checkpoint["x"],float(db["pos_z"])-checkpoint["z"])<.15)
    ck("archive_unchanged",bool(c["archive_before"]) and c["archive_before"]==c["archive_after_admission"]==c["archive_after_rejoin"])
    ck("zero_rewards_and_no_fake_progression",r["final"]["receipts"]==0 and int(db["xp"])==0 and int(db["coins"])==0 and int(db["level"])==1 and r["final"]["inventory"]==r["admission"]["inventory"])
    ck("no_legacy_packets_or_rows",r["final"]["legacySaves"]==r["database_before"]["legacySaves"] and not any(ps(t,"tx") for t in ("save_get","save_put","save_peek")))
    ck("no_browser_or_engine_errors",not any(c[k] for k in ["page_errors","engine_errors","nonlocal_requests","http_errors"]))
    ck("no_unexpected_driver_failure","failure" not in r)
    ck("fixture_not_physical_or_hosted",r["physical_device"] is False and r["release"]["world_endpoint"]=="" and r["origin"].startswith("http://127.0.0.1:"))
    if expect_bug:
        ck("driver_expected_baseline_failure",not r["passed"] and [k for k,v in r["checks"].items() if not v]==["map_click_never_casts"])
    else:
        ck("driver_candidate_all_pass",r["passed"] and all(r["checks"].values()))
    return {"passed":all(checks.values()),"checks":checks,"receipt_sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"source_head":r["source_head"],"web_commit":r["release"]["commit"],"web_hashes":r["web_hashes"],"expected_baseline_bug":expect_bug,"checkpoint":checkpoint}
def main():
    ap=argparse.ArgumentParser();ap.add_argument("report");ap.add_argument("--expect-bug",action="store_true");a=ap.parse_args()
    r=check_report(a.report,a.expect_bug);print(json.dumps(r,indent=2));raise SystemExit(0 if r["passed"] else 1)
if __name__=="__main__":main()
