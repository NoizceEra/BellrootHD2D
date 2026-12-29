#!/usr/bin/env python3
"""Independent receipt checks for two real signed browser peers.
Only scrubbed synthetic fixture packets and image captures are read.
"""
import argparse,hashlib,json,pathlib
from PIL import Image
from collections import Counter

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
    party_image=Image.open(path.parent/"party_a.png").convert("RGB")
    # The synthetic row sits directly beneath Party at the tested 640x360
    # capture; count dark letter cores on the pale parchment, not the border.
    roster_ink=sum(max(px)<130 for px in party_image.crop((10,76,75,86)).get_flattened_data())
    if not baseline:
        ck("rendered_storybook_roster_ink_visible",roster_ink>=6)
        ck("touch_scroll_no_commands",r["checks"].get("touch_scroll_no_combat_or_moderation") and r["checks"].get("touch_scroll_no_world_movement"))
        ck("ordinary_peer_menu_stationary",r["checks"].get("menu_does_not_move_character"))
        ck("movement_after_close_and_reconnect",r["checks"].get("movement_restored_after_close") and r["checks"].get("rejoined_position_durable"))
        ck("picker_open_no_action",r["checks"].get("safety_open_no_action"))
        other_id=next(p.get("id") for p in clients[1]["packets"] if p["type"]=="welcome" and p["direction"]=="rx")
        tx=[p for p in first["packets"] if p["direction"]=="tx" and ((p["type"]=="social_action" and p.get("action")=="mute") or (p["type"]=="chat_mute" and p.get("muted") is True))]
        ck("one_exact_mute_from_correct_actor",len(tx)==1 and (tx[0].get("handle")==clients[1]["name"] or tx[0].get("target_id")==other_id))
        ck("exact_mute_acknowledged",bool(tx and any(p["direction"]=="rx" and ((p["type"]=="chat_mute_ack" and p.get("id")==other_id and p.get("muted") is True) or (p["type"]=="social_state" and tx[0]["type"]=="social_action")) and p["time_ms"]>=tx[0]["time_ms"] for p in first["packets"])))
        ck("fixed_close_and_escape_evidence",r["checks"].get("close_no_action") and (path.parent/"fixed_close_after_reopen.png").is_file() and (path.parent/"escape_closed.png").is_file())
        ck("compact_touch_and_picker_screenshots",all((path.parent/(n+".png")).is_file() for n in ("compact_touch_scroll","compact_touch_page","safety_picker","mute_result","menu_closed","menu_reopened")))
        # The opaque, newly styled menu uses near-solid charcoal green rows.
        # This is image evidence of a bounded rendered menu, not engine
        # introspection. Compare text pixels within the opaque card only.
        initial=Image.open(path.parent/"compact_menu.png").convert("RGB")
        scrolled=Image.open(path.parent/"compact_touch_page.png").convert("RGB")
        w,h=initial.size
        def rows(im):
            return [y for y in range(int(h*.16),int(h*.78)) if sum(im.getpixel((x,y))==(28,32,31) for x in range(int(w*.15),int(w*.37)))>=max(8,int(w*.045))]
        visible=rows(initial)
        ck("rendered_compact_card_bounded",bool(visible and max(visible)-min(visible)<h*.57 and min(visible)>2 and max(visible)<h-3))
        def ink(im):
            return { (x,y) for y in range(int(h*.30),int(h*.65)) for x in range(int(w*.18),int(w*.35)) if min(im.getpixel((x,y)))>145}
        ck("touch_page_changed_rendered_action_text",len(ink(initial)^ink(scrolled))>20)
    return {"raw_sha256":hashlib.sha256(raw).hexdigest(),"count":len(checks),"checks":checks,"passed":all(checks.values()),"report_checks":len(r["checks"]),"physical_device":False,"roster_dark_ink_pixels":roster_ink}
if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("report",type=pathlib.Path);ap.add_argument("--baseline",action="store_true");args=ap.parse_args()
    out=verify(args.report,args.baseline);print(json.dumps(out,indent=2));raise SystemExit(0 if out["passed"] else 1)
