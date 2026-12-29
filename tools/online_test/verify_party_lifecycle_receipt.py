#!/usr/bin/env python3
"""Independently reclassify a retained real UI lifecycle receipt without relying on its check flags."""
import argparse,hashlib,json,pathlib
def find(ps,t,d="rx",after=-1,pred=lambda _:True):
    return next((p for p in ps if p.get("type")==t and p.get("direction")==d and p.get("time_ms",-1)>after and pred(p)),None)
def verify(report):
    r=report;out={}
    cs=r.get("clients",[])
    if len(cs)!=2:return {"two_actual_clients":False}
    a,b=cs;ap,bp=a["packets"],b["packets"]
    out["two_signed_distinct_bound"]=all(find(p,"join","tx",pred=lambda x:x.get("signed") and not x.get("has_guest") and x.get("realm_mode")=="persistent_realm_v1") and find(p,"character_selected") for p in (ap,bp))
    ca=find(ap,"character_selected");cb=find(bp,"character_selected")
    aid=(ca or {}).get("character",{}).get("character_id");bid=(cb or {}).get("character",{}).get("character_id")
    out["different_characters"]=bool(aid and bid and aid!=bid)
    decline=find(bp,"party_decline","tx")
    initial=find(bp,"party_invite",pred=lambda x:decline and x.get("invite_id")==decline.get("invite_id") and x["time_ms"]<decline["time_ms"])
    refused=find(ap,"party_invite_declined",after=(decline or {}).get("time_ms",-1))
    out["decline_identity_and_peer_notice"]=bool(initial and decline and refused and decline["time_ms"]-initial["time_ms"]<30000)
    if not decline:return out
    cooldown=find(ap,"error",after=decline["time_ms"],pred=lambda x:x.get("code")=="party_invite_cooldown")
    fresh=find(bp,"party_invite",after=decline["time_ms"])
    out["real_rest_interval_and_refusal"]=bool(initial and cooldown and fresh and cooldown["time_ms"]<fresh["time_ms"] and fresh["time_ms"]-decline["time_ms"]>=30000 and fresh["invite_id"]!=initial["invite_id"])
    out["no_stale_decline_repeat"]=bool(sum(p.get("type")=="party_decline" and p.get("direction")=="tx" for p in bp)==1)
    accept=find(bp,"party_accept","tx",after=(fresh or {}).get("time_ms",-1))
    sa=find(ap,"party_state",after=(accept or {}).get("time_ms",-1),pred=lambda p:len(p.get("members",[]))==2)
    sb=find(bp,"party_state",after=(accept or {}).get("time_ms",-1),pred=lambda p:len(p.get("members",[]))==2)
    out["fresh_accept_same_party"]=bool(fresh and accept and accept.get("invite_id")==fresh.get("invite_id") and accept["time_ms"]-fresh["time_ms"]<30000 and sa and sb and sa["id"]==sb["id"] and {m["name"] for m in sa["members"]}=={a["name"],b["name"]} and sa["members"]==sb["members"])
    leave=find(bp,"party_leave","tx",after=(sb or {}).get("time_ms",-1))
    left=find(bp,"party_left",after=(leave or {}).get("time_ms",-1))
    other=find(ap,"party_state",after=(leave or {}).get("time_ms",-1),pred=lambda p:len(p.get("members",[]))==1 and p["members"][0]["name"]==a["name"])
    out["pointer_leave_and_other_roster"]=bool(sa and leave and left and other and other["id"]==sa["id"])
    re_a=find(ap,"character_selected",after=(left or {}).get("time_ms",-1),pred=lambda p:p.get("character",{}).get("character_id")==aid)
    re_b=find(bp,"character_selected",after=(left or {}).get("time_ms",-1),pred=lambda p:p.get("character",{}).get("character_id")==bid)
    out["same_character_rejoin_no_restore"]=bool(left and re_a and re_b and not find(bp,"party_state",after=left["time_ms"],pred=lambda p:len(p.get("members",[]))>0))
    initial_db=r.get("lifecycle_before",{});final_db=r.get("database",{})
    out["exact_ledger_preserved"]=bool(initial_db and final_db and all(initial_db.get(k)==final_db.get(k) for k in ("inventory","quests","rewardReceipts","legacySaves","receipts")) and [(x["character_id"],x["xp"],x["coins"]) for x in initial_db["characters"]]==[(x["character_id"],x["xp"],x["coins"]) for x in final_db["characters"]])
    out["private_archive_unchanged"]=bool(a.get("archive_before") and a["archive_before"]==a.get("archive_after_admission")==a.get("archive_after_rejoin"))
    out["no_offorigin_browser_engine_errors"]=all(not x.get(k) for x in cs for k in ("page_errors","engine_errors","nonlocal_requests","http_errors"))
    out["no_legacy_transfer"]=not any(p.get("direction")=="tx" and p.get("type") in ("save_get","save_put","save_peek") for p in ap+bp)
    if r.get("verify_revoke"):
        stale=find(bp,"party_invite")
        cancel=find(ap,"party_leave","tx",after=(stale or {}).get("time_ms",-1))
        stale_accept=find(bp,"party_accept","tx",after=(cancel or {}).get("time_ms",-1),pred=lambda p:stale is not None and p.get("invite_id")==stale.get("invite_id"))
        reject=find(bp,"error",after=(stale_accept or {}).get("time_ms",-1),pred=lambda p:p.get("code")=="invalid_party_invite")
        out["explicit_cancel_stale_accept_refused"]=bool(initial and stale and cancel and stale_accept and reject and reject["time_ms"]<initial["time_ms"] and not find(bp,"party_state",after=stale["time_ms"],pred=lambda p:p["time_ms"]<initial["time_ms"] and len(p.get("members",[]))>1))
    return out
def main():
    ap=argparse.ArgumentParser();ap.add_argument("receipt",type=pathlib.Path)
    a=ap.parse_args();raw=a.receipt.read_bytes();r=json.loads(raw);checks=verify(r)
    out={"raw_sha256":hashlib.sha256(raw).hexdigest(),"checks":checks,"passed":bool(checks and all(checks.values()))}
    print(json.dumps(out,indent=2));return 0 if out["passed"] else 1
if __name__=="__main__":raise SystemExit(main())
