#!/usr/bin/env python3
"""Independent Wave28 duel expiry evidence checks against raw packets/images."""
import argparse,hashlib,json,pathlib
from PIL import Image,ImageChops
def run(root,baseline,head,boot):
    r=json.loads((root/'report.json').read_text())
    c={}
    def ck(k,v):c[k]=bool(v)
    ck("exact_web_and_server",r["server_source_commit"]==head and r["artifact_boot_sha256"]==boot)
    ck("real_signed_browser",r["passed"] and r["physical_device"] is False and len(r["clients"])==2 and all(any(q["type"]=="join" and q["direction"]=="tx" and q.get("signed") and not q.get("has_guest") for q in e["packets"]) for e in r["clients"]))
    ck("all_actual_checks",all(r["checks"].values()))
    a,b=r["clients"];p=b["packets"]
    offers=[q for q in p if q["type"]=="duel_challenge" and q["direction"]=="rx"]
    ck("two_distinct_real_challenges",len(offers)==2 and offers[0]["challenge_id"]!=offers[1]["challenge_id"])
    ck("natural_30_sec_deadline",r["expiry_observed_at"]>=offers[0]["expires_at"]+1000 and 22000<=r["expiry_wait_ms"]<=35000 and offers[1]["time_ms"]-offers[0]["time_ms"]>=30000)
    tx=[q for q in p if q["direction"]=="tx" and q["type"]=="duel"]
    ck("expired_id_never_sent",all(q.get("challenge_id")!=offers[0]["challenge_id"] for q in tx))
    ck("only_fresh_consent_tap_leave",[q.get("action") for q in tx]==["accept","tap","leave"] and tx[0]["challenge_id"]==offers[1]["challenge_id"])
    ck("actual_server_duel_acknowledged",all(any(q["direction"]=="rx" and q["type"]==k for q in p) for k in ("duel_started","duel_tap","duel_ended")))
    def crop(name):
        im=Image.open(root/(name+".png")).convert("RGB");w,h=im.size
        return im.crop((round(12*w/1280),round(184*h/720),round(375*w/1280),round(228*h/720)))
    def fraction(x,y):
        d=ImageChops.difference(x,y)
        return sum(max(px)<=3 for px in d.get_flattened_data())/(x.width*x.height)
    live,expired,before=map(crop,("live_duel","expired_duel","before_duel"))
    score=fraction(live,expired)
    ck("actual_ui_band_changed_or_stale",score>.80 if baseline else score<.60)
    ck("actual_prompt_visible_vs_before",fraction(before,live)<.70)
    if not baseline:ck("touch_controls_no_world_actions",r["duel_touch_world_packets"]==[])
    final,before=r["database"],r["duel_before"]
    ck("no_out_of_scope_progression_or_save_write",final["receipts"]==before["receipts"]==0 and final["inventory"]==before["inventory"] and final["quests"]==before["quests"] and final["rewardReceipts"]==before["rewardReceipts"] and final["legacySaves"]==before["legacySaves"] and [(x["character_id"],x["xp"],x["coins"]) for x in final["characters"]]==[(x["character_id"],x["xp"],x["coins"]) for x in before["characters"]])
    ck("original_archive_preserved",a["archive_before"]==a["archive_after_rejoin"])
    joined=[q["character"]["character_id"] for q in p if q["type"]=="character_selected" and q["direction"]=="rx"]
    ck("same_character_rejoin",len(joined)>=2 and len(set(joined))==1)
    hero=next(x for x in final["characters"] if x["character_id"]==joined[-1]);cp=r["movement_checkpoint"]
    ck("actual_ack_matches_db",abs(float(hero["pos_x"])-cp["x"])<.18 and abs(float(hero["pos_z"])-cp["z"])<.18)
    ck("no_external_requests_or_errors",all(not e["nonlocal_requests"] and not e["http_errors"] and not e["page_errors"] and not e["engine_errors"] for e in r["clients"]))
    result={"checks":c,"pass":sum(c.values()),"total":len(c),"visual_live_expired_match":score,"report_sha256":hashlib.sha256((root/'report.json').read_bytes()).hexdigest(),"baseline":baseline}
    print(json.dumps(result,indent=2))
    return 0 if all(c.values()) else 1
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("proof",type=pathlib.Path);p.add_argument("--source",required=True);p.add_argument("--boot",required=True);p.add_argument("--baseline",action="store_true");a=p.parse_args();raise SystemExit(run(a.proof,a.baseline,a.source,a.boot))
