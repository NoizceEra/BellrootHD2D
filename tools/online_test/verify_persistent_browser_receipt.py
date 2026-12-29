#!/usr/bin/env python3
"""Offline independent classification of a redacted dual-browser receipt."""
import argparse, json, pathlib, hashlib
MODE="persistent_realm_v1"
def verify(data):
    checks=[]
    def ok(label,condition):
        assert condition,label
        checks.append(label)
    ok("candidate actual dual-browser receipt",data.get("variant")=="candidate" and len(data.get("clients",[]))==2 and data.get("passed") is True and len(data.get("checks",{}))>=17 and all(data["checks"].values()))
    clients=data["clients"];names={c["name"] for c in clients}
    def sensitive(x):
        if isinstance(x,dict):
            return any(k in ("oidc_token","access_token","refresh_token","guest_session","password") or sensitive(v) for k,v in x.items())
        return isinstance(x,list) and any(sensitive(v) for v in x)
    ok("only redacted protocol evidence; no raw tokens",not sensitive(data))
    for c in clients:
        joins=[p for p in c["packets"] if p["type"]=="join" and p["direction"]=="tx"]
        sels=[p["character"] for p in c["packets"] if p["type"]=="character_selected" and p["direction"]=="rx"]
        rewards=[p for p in c["packets"] if p["type"]=="progression_reward" and p.get("source")=="chimecross_harmony_bell"]
        ok(c["name"]+": persistent signed joins and identical character on rejoin",len(joins)>=2 and all(p.get("realm_mode")==MODE and p.get("signed") and not p.get("has_guest") for p in joins) and len(sels)>=2 and all(p["character_id"]==sels[0]["character_id"] and p["handle"]==c["name"] for p in sels))
        last=sels[-1]
        ok(c["name"]+": verified reward exactly once and persisted after rejoin",len(rewards)==1 and rewards[0].get("scope")=="verified_character" and not rewards[0].get("duplicate") and rewards[0].get("earned")=={"xp":12,"coins":3} and int(last["level"])==1 and int(last["xp"])==12 and int(last["coins"])==3)
    a,b=clients
    ok("forged archive remains byte-identical through both stages",bool(a.get("archive_before")) and a["archive_before"]==a["archive_after_admission"]==a["archive_after_reconnect"])
    db_before,db=data["database_before"],data["database"]
    rows={r["handle"]:r for r in db["characters"] if r["handle"] in names}
    ok("two durable character rows and only two reward receipts, no legacy blob",set(rows)==names and db["receipts"]-db_before["receipts"]==2 and db["legacySaves"]==db_before["legacySaves"]==0 and all(int(r["level"])==1 and int(r["xp"])==12 and int(r["coins"])==3 for r in rows.values()))
    moved=data["movement"];original=moved["before"];final=moved["after"];name=final["handle"]
    selected=[p["character"] for c in clients if c["name"]==name for p in c["packets"] if p["type"]=="character_selected"][-1]
    ok("durable moved position matches selected position after reconnect",abs(float(final["pos_x"])-float(original["pos_x"]))+abs(float(final["pos_z"])-float(original["pos_z"]))>0.05 and abs(float(selected["pos_x"])-float(final["pos_x"]))+abs(float(selected["pos_z"])-float(final["pos_z"]))<0.1 and abs(float(rows[name]["pos_x"])-float(final["pos_x"]))+abs(float(rows[name]["pos_z"])-float(final["pos_z"]))<0.1 and data["checks"]["actual_remote_movement_packet"])
    ok("no hosted requests, page or Godot errors, no legacy transfer packets",not any(c.get("nonlocal_requests") or c.get("page_errors") or c.get("engine_errors") or c.get("http_errors") for c in clients) and data["checks"]["no_local_save_transfer_packets"])
    return checks
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("receipt",type=pathlib.Path);a=p.parse_args()
    raw=a.receipt.read_bytes();checks=verify(json.loads(raw))
    for i,l in enumerate(checks,1):print(f"PASS {i} {l}")
    print(f"PASS {len(checks)}/{len(checks)} SHA256 {hashlib.sha256(raw).hexdigest()}")
