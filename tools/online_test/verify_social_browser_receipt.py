#!/usr/bin/env python3
"""Read-only independent packet/DB/archival verification of real Wave23 social/browser receipt."""
import argparse, hashlib, json, math
from pathlib import Path
from PIL import Image
from collections import Counter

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
    ck("social_click_no_damage",not r["social_click_packets"] and not ps("encounter_strike","tx"))
    ck("social_list_real_packets",len(ps("lfg","tx"))>=(1 if expect_bug else 2))
    def px(n,rect,color):
        with Image.open(p.parent/(n+".png")) as im:
            w,h=im.size
            rect=(round(rect[0]*w/640),round(rect[1]*h/360),round(rect[2]*w/640),round(rect[3]*h/360))
            return Counter(im.convert("RGB").crop(rect).get_flattened_data())[color]
    def board(n):return px(n,(215,80,425,280),(234,217,178))
    def encounter(n):return px(n,(265,23,410,70),(31,41,38))
    ck("social_modal_visible",board("social_open")>1000)
    ck("encounter_visibility_expected",encounter("social_open")>(1000 if expect_bug else 0) if expect_bug else encounter("social_open")<100)
    ck("first_escape_expected",board("social_escape_once")>1000 if expect_bug else board("social_escape_once")<100)
    if expect_bug:
        ck("baseline_second_escape_closes",board("social_escape_twice")<100)
        ck("baseline_map_key_retained_board",board("social_map_key")>1000)
    else:
        ck("encounter_restored_on_close",encounter("social_escape_once")>1000)
        ck("social_reopen_then_map_replaces",board("social_reopen")>1000 and board("social_map_key")<100)
    ck("social_blocks_movement",r["checks"]["social_blocks_movement"])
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
    ck("driver_all_gameplay_checks_pass",r["passed"] and all(r["checks"].values()))
    if expect_bug:
        # Baseline recorder intentionally tested movement and packet integrity;
        # the two actual visual defects are independently asserted above.
        ck("baseline_visual_failure_retained",board("social_escape_once")>1000 and encounter("social_open")>1000)
    return {"passed":all(checks.values()),"checks":checks,"receipt_sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"source_head":r["source_head"],"web_commit":r["release"]["commit"],"web_hashes":r["web_hashes"],"expected_baseline_bug":expect_bug,"checkpoint":checkpoint}
def main():
    ap=argparse.ArgumentParser();ap.add_argument("report");ap.add_argument("--expect-bug",action="store_true");a=ap.parse_args()
    r=check_report(a.report,a.expect_bug);print(json.dumps(r,indent=2));raise SystemExit(0 if r["passed"] else 1)
if __name__=="__main__":main()
