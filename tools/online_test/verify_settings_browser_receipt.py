#!/usr/bin/env python3
"""Independently check actual signed browser/PG proof, not a device or hosted test."""
import argparse,hashlib,json,math
from pathlib import Path
from PIL import Image

def verify(path,baseline=False):
    p=Path(path);r=json.loads(p.read_text(encoding="utf8"));c=r["client"];packets=c["packets"]
    def ps(kind,direction="rx"):return [x for x in packets if x.get("type")==kind and x.get("direction")==direction]
    checks={}
    def ck(name,cond):checks[name]=bool(cond)
    joins=ps("join","tx");selections=ps("character_selected")
    ck("signed_account_only",len(joins)>=2 and all(x["signed"] and not x["has_guest"] and x["realm_mode"]=="persistent_realm_v1" for x in joins))
    ck("same_character",len(selections)>=2 and all(x["character"]["character_id"]==r["selected_character_id"] for x in selections))
    ck("no_capability_enabling",all("living_world_v1" not in w["features"] and "economy_v1" not in w["features"] and "shared_skill_cast_v1" in w["features"] for w in ps("welcome")))
    ck("unique_normal_skill",len(ps("encounter_skill","tx"))==1 and all(x["target_id"]=="grove_sentinel" and x["slot"]==0 for x in ps("encounter_skill","tx")))
    ck("no_canceled_attack",not r["cancel_packets"])
    ck("actual_damage",len([x for x in r["tap_packets"] if x["type"]=="encounter_hit" and x["direction"]=="rx" and x.get("damage",0)>0])==1)
    ck("menu_does_not_attack",not r["options_packets"] and not ps("encounter_strike","tx"))
    # Independent center-pixel measurement from actual screenshot, using
    # distinct central sample regions rather than driver-computed bbox.
    def pixels(n,anchor=(.37,.12,.63,.88)):
        with Image.open(p.parent/(n+".png")) as im:
            im=im.convert("RGB");w,h=im.size
            crop=im.crop((int(w*anchor[0]),int(h*anchor[1]),int(w*anchor[2]),int(h*anchor[3])))
            return sum(1 for rr,g,b in crop.getdata() if rr>210 and g>190 and b>140 and rr>b+28)/(crop.width*crop.height)
    ck("initial_pause_visible",pixels("pause_open")>.45)
    if baseline:
        ck("baseline_options_dismissed",pixels("options_clicked")<.35)
        ck("baseline_help_clips_full_screen",pixels("help_compact",(0,0,.1,1))>.80 and pixels("help_compact",(.9,0,1,1))>.80)
    else:
        ck("options_stays_visible",pixels("options_clicked")>.40)
        ck("help_card_center_visible",pixels("help_touch",(.42,.2,.58,.8))>.45)
        ck("settings_touch_visible",pixels("settings_from_help")>.40)
        ck("compact_help_has_margins",pixels("help_compact",(0,0,.05,1))<.65 and pixels("help_compact",(.95,0,1,1))<.65)
        ck("settings_blocks_world",r["checks"]["settings_blocks_world"])
    stick=r["stick_packets"];ck("stick_actually_moves",any(abs(x.get("dx",0))>.1 or abs(x.get("dz",0))>.1 for x in stick));ck("stick_cancel_neutral",stick and abs(stick[-1].get("dx",0))<.01 and abs(stick[-1].get("dz",0))<.01)
    checkpoint=r["checkpoint_before_drop"];ch=selections[-1]["character"];db=r["final"]["characters"][0]
    ck("durable_position",math.hypot(float(ch["pos_x"])-checkpoint["x"],float(ch["pos_z"])-checkpoint["z"])<.15 and math.hypot(float(db["pos_x"])-checkpoint["x"],float(db["pos_z"])-checkpoint["z"])<.15)
    ck("archive_unchanged",bool(c["archive_before"]) and c["archive_before"]==c["archive_after_admission"]==c["archive_after_rejoin"])
    ck("zero_reward",r["final"]["receipts"]==0 and int(db["xp"])==0 and int(db["coins"])==0 and int(db["level"])==1 and r["final"]["inventory"]==r["admission"]["inventory"])
    ck("no_legacy_rows_or_packets",r["final"]["legacySaves"]==r["database_before"]["legacySaves"] and not any(ps(t,"tx") for t in ("save_get","save_put","save_peek")))
    ck("no_browser_errors",not any(c[k] for k in ["page_errors","engine_errors","nonlocal_requests","http_errors"]))
    ck("fixture_only",r["physical_device"] is False and r["release"]["world_endpoint"]=="" and r["origin"].startswith("http://127.0.0.1:"))
    ck("actual_driver_pass",r["passed"] and all(r["checks"].values()) and not r.get("failure"))
    return {"passed":all(checks.values()),"checks":checks,"receipt_sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"web_hashes":r["web_hashes"],"source_head":r["source_head"],"web_commit":r["release"]["commit"],"expected_baseline_bug":baseline,"checkpoint":checkpoint}
def main():
    ap=argparse.ArgumentParser();ap.add_argument("report");ap.add_argument("--expect-bug",action="store_true");a=ap.parse_args()
    r=verify(a.report,a.expect_bug);print(json.dumps(r,indent=2));raise SystemExit(0 if r["passed"] else 1)
if __name__=="__main__":main()
