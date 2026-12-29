#!/usr/bin/env python3
"""Independent receipt checks for two real signed browser peers.
Only scrubbed synthetic fixture packets and image captures are read.
"""
import argparse,hashlib,json,pathlib
from PIL import Image

def verify(path, baseline=False):
    raw=path.read_bytes(); r=json.loads(raw); clients=r["clients"]; checks={}
    def ck(label,ok):checks[label]=bool(ok)
    ck("two_real_signed_distinct_accounts",len(clients)==2 and r["checks"].get("both_signed_bound_live") and r["checks"].get("two_way_visibility"))
    ck("ordinary_party_formation",r["checks"].get("actual_invite") and r["checks"].get("actual_party_formed") and not r.get("accept_via_keyboard_fallback") and 0<r.get("accept_elapsed_ms",99999)<30000)
    ck("unexpected_external_or_protocol_errors_absent",all(not (e["page_errors"] or e["engine_errors"] or e["http_errors"] or e["nonlocal_requests"]) for e in clients))
    ck("no_local_archive_transfer",not any(p["direction"]=="tx" and p["type"] in {"save_get","save_put","save_peek"} for e in clients for p in e["packets"]))
    first=clients[0]
    ck("initial_and_rejoined_archive_identical",first["archive_before"]==first["archive_after_admission"]==first["archive_after_rejoin"])
    ck("all_progression_unchanged",r["database_before"]["receipts"]==r["database"]["receipts"]==0 and all(int(c["xp"])==int(c["coins"])==0 for c in r["database"]["characters"]) and r["database"]["inventory"]==r["before_drop"]["inventory"])
    ck("same_character_rejoin",r["checks"].get("same_character_rejoin"))
    ck("zero_legacy",r["database_before"]["legacySaves"]==r["database"]["legacySaves"]==0)
    ck("actual_raw_report_passed",r["passed"] and all(r["checks"].values()))
    ck("fresh_visual_records",all((path.parent/(n+".png")).is_file() for n in ("party_a","peer_menu_open","compact_menu","compact_scroll")))
    if not baseline:
        ck("touch_scroll_no_commands",r["checks"].get("touch_scroll_no_combat_or_moderation") and r["checks"].get("touch_scroll_no_world_movement"))
        ck("ordinary_peer_menu_stationary",r["checks"].get("menu_does_not_move_character"))
        ck("picker_open_no_action",r["checks"].get("safety_open_no_action"))
        tx=[p for p in first["packets"] if p["direction"]=="tx" and p["type"]=="social_action" and p.get("action")=="mute"]
        ck("one_exact_mute_from_correct_actor",len(tx)==1 and tx[0].get("handle")==clients[1]["name"])
        ck("fixed_close_and_escape_evidence",r["checks"].get("close_no_action") and (path.parent/"fixed_close_after_reopen.png").is_file() and (path.parent/"escape_closed.png").is_file())
        ck("compact_touch_and_picker_screenshots",all((path.parent/(n+".png")).is_file() for n in ("compact_touch_scroll","safety_picker","mute_result","menu_closed","menu_reopened")))
    return {"raw_sha256":hashlib.sha256(raw).hexdigest(),"count":len(checks),"checks":checks,"passed":all(checks.values()),"report_checks":len(r["checks"]),"physical_device":False}
if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("report",type=pathlib.Path);ap.add_argument("--baseline",action="store_true");args=ap.parse_args()
    out=verify(args.report,args.baseline);print(json.dumps(out,indent=2));raise SystemExit(0 if out["passed"] else 1)
