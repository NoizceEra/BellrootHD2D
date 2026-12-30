#!/usr/bin/env python3
"""Real two-browser ready-check lifecycle through ordinary chat and touch."""
import os, sys, time, asyncio, argparse, subprocess, json
from pathlib import Path
import persistent_realm_peer_menu_browser_qa as prior
prior.KINDS.update({"party_ready_check","party_ready_result"})
old_scrub=prior.scrub
def scrub(raw,direction):
    q=old_scrub(raw,direction)
    if q and q["type"] in ("party_ready_check","party_ready_result"):
        m=json.loads(raw)
        for k in ("check_id","ready","all_ready","ready_count","total","expired","from"):
            if isinstance(m.get(k),(str,int,float,bool)):q[k]=m[k]
        if isinstance(m.get("not_ready"), list):q["not_ready"]=m["not_ready"]
        if isinstance(m.get("members"),list):
            q["members"]=[{k:x.get(k) for k in ("id","name","ready")} for x in m["members"] if isinstance(x,dict)]
    return q
prior.scrub=scrub
async def ready_lifecycle(a,b,ctx1,ctx2,one,two,report,out,origin,args,first_id,second_id):
    c=report["checks"]
    def ck(name,value):
        c[name]=bool(value);print("CHECK",name,c[name],flush=True);assert c[name],name
    def latest(e,start,kind,direction="rx",pred=lambda q:True):
        return next((p for p in reversed(e["packets"][start:]) if p["type"]==kind and p["direction"]==direction and pred(p)),None)
    async def chat(page,message):
        await page.bring_to_front();await page.locator("#canvas").focus()
        await page.keyboard.press("Enter");await page.wait_for_timeout(450)
        await page.keyboard.type(message,delay=40);await page.keyboard.press("Enter")
        await page.wait_for_timeout(300);await page.keyboard.press("Escape")
    async def snap(page,name):
        await page.bring_to_front();await page.wait_for_timeout(500);await prior.screenshot(page,out,name)
        assert (out/(name+".png")).is_file(),name
    before=await prior.status(ctx1,origin);report["ready_before"]=before
    ai,bi=len(one["packets"]),len(two["packets"])
    await chat(a,"/invite "+two["name"])
    ck("real_invite",await prior.wait_pred(b,lambda:latest(two,bi,"party_invite"),12))
    await chat(b,"/accept")
    ck("party_formed",await prior.wait_pred(b,lambda:latest(two,bi,"party_state",pred=lambda q:len(q.get("members",[]))==2) and latest(one,ai,"party_state",pred=lambda q:len(q.get("members",[]))==2),12))
    # Observe actual pre-touch geometry and a compact viewport without
    # using any private Godot APIs or injecting application messages.
    await snap(b,"empty_party")
    ai,bi=len(one["packets"]),len(two["packets"])
    await chat(a,"/readycheck")
    ck("actual_ready_check",await prior.wait_pred(b,lambda:latest(two,bi,"party_ready_check") and latest(one,ai,"party_ready_check","tx",lambda q:q.get("action")=="start"),12))
    offer=latest(two,bi,"party_ready_check");report["offer"]=offer
    ck("leader_already_ready_other_waiting",sum(m.get("ready") is True for m in offer.get("members",[]))==1 and sum(m.get("ready") is None for m in offer.get("members",[]))==1)
    await snap(b,"ready_desktop")
    # Real touch first toggles on-phone presentation scale. A neutral
    # empty point does not send gameplay protocol actions.
    await b.touchscreen.tap(800,560);await b.wait_for_timeout(700)
    await snap(b,"ready_after_touch")
    if args.compact:
        await b.set_viewport_size({"width":640,"height":360});await b.wait_for_timeout(850)
        await snap(b,"ready_compact")
    async def answer(expected, offer, label):
        m=len(two["packets"]);aa=len(one["packets"])
        if args.expect_baseline:
            if args.compact:
                await b.set_viewport_size({"width":1280,"height":720});await b.wait_for_timeout(700)
            await chat(b,"/ready" if expected else "/notready")
        else:
            xy=(args.ready_x,args.ready_y) if expected else (args.notready_x,args.notready_y)
            await b.touchscreen.tap(*xy)
        ck("actual_"+label+"_answer",await prior.wait_pred(b,lambda:latest(two,m,"party_ready_check","tx",lambda p:p.get("action")=="respond" and p.get("ready") is expected) and latest(two,m,"party_ready_result",pred=lambda p:p.get("check_id")==offer.get("check_id") and p.get("all_ready") is expected and p.get("expired") is False and p.get("ready_count")== (2 if expected else 1) and p.get("total")==2),10))
        ck("same_"+label+"_result_both",await prior.wait_pred(a,lambda:latest(one,aa,"party_ready_result",pred=lambda p:p.get("check_id")==offer.get("check_id") and p.get("all_ready") is expected and p.get("expired") is False),10))
        ck(label+"_answer_exactly_once",sum(p["type"]=="party_ready_check" and p["direction"]=="tx" and p.get("action")=="respond" for p in two["packets"][m:])==1)
        bad=[q for q in two["packets"][m:] if q["direction"]=="tx" and (q["type"] in {"encounter_strike","encounter_skill","world_interact"} or q["type"] in {"input","movement_input","move"} and (abs(q.get("dx",0))>.001 or abs(q.get("dz",0))>.001))]
        report[label+"_answer_world_packets"]=bad
        ck(label+"_answer_no_world_actions",not bad)
        await snap(b,label+"_result")
    await answer(True,offer,"ready")
    await b.set_viewport_size({"width":1280,"height":720});await b.wait_for_timeout(11000)
    ai,bi=len(one["packets"]),len(two["packets"])
    await chat(a,"/readycheck")
    ck("fresh_second_check",await prior.wait_pred(b,lambda:latest(two,bi,"party_ready_check",pred=lambda q:q.get("check_id")!=offer.get("check_id")),12))
    offer2=latest(two,bi,"party_ready_check");report["offer2"]=offer2
    await snap(b,"notready_desktop")
    if args.compact:
        await b.set_viewport_size({"width":640,"height":360});await b.wait_for_timeout(850)
        await snap(b,"notready_compact")
    await answer(False,offer2,"notready")
    after_answers=await prior.status(ctx2,origin);report["after_answers"]=after_answers
    ck("answers_no_rewards_legacy_inventory_mutations",after_answers["receipts"]==before["receipts"]==0 and after_answers["legacySaves"]==before["legacySaves"] and after_answers["inventory"]==before["inventory"] and after_answers["quests"]==before["quests"])
    # Walk LEFT into the empty starter-side area (authoritative x displacement),
    # keeping away from the authored Iron Bloom discovery at x=7,z=5.
    await b.set_viewport_size({"width":1280,"height":720});await b.wait_for_timeout(700)
    await b.locator("#canvas").focus();mark=len(two["packets"])
    await b.keyboard.down("a");await b.wait_for_timeout(800);await b.keyboard.up("a");await b.wait_for_timeout(1000)
    cp=latest(two,mark,"position_ack");report["movement_checkpoint"]=cp
    ck("actual_postcheck_movement",any(q["type"]=="input" and q["direction"]=="tx" and q.get("dx",0)<-.1 for q in two["packets"][mark:]) and cp and cp.get("x",0)<.35)
    await b.wait_for_timeout(1800)
    mm=len(two["packets"]);res=await ctx2.request.post(origin+"/qa/drop");assert res.ok
    ck("same_character_reconnect",await prior.wait_pred(b,lambda:latest(two,mm,"character_selected",pred=lambda p:p.get("character",{}).get("character_id")==second_id),60))
    final=await prior.status(ctx2,origin);report["database"]=final
    hero=next(x for x in final["characters"] if x["character_id"]==second_id)
    ck("position_durable",abs(float(hero["pos_x"])-cp["x"])<.18 and abs(float(hero["pos_z"])-cp["z"])<.18)
    ck("no_rewards_legacy_or_inventory_mutations",final["receipts"]==before["receipts"]==0 and final["legacySaves"]==before["legacySaves"] and final["inventory"]==before["inventory"] and final["quests"]==before["quests"] and all(int(x["xp"])==0 and int(x["coins"])==0 for x in final["characters"]))
    one["archive_after_rejoin"]=await prior.archive_digest(a)
    ck("original_archive_preserved",one["archive_before"]==one["archive_after_rejoin"])
    await snap(b,"rejoined")
prior.run_lifecycle=ready_lifecycle
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--web",type=Path,required=True);ap.add_argument("--out",type=Path,required=True)
    ap.add_argument("--tag",required=True);ap.add_argument("--expect-baseline",action="store_true")
    ap.add_argument("--compact",action="store_true");ap.add_argument("--ready-x",type=int,default=90);ap.add_argument("--ready-y",type=int,default=103)
    ap.add_argument("--notready-x",type=int,default=175);ap.add_argument("--notready-y",type=int,default=103)
    ap.add_argument("--renderer",choices=("d3d11","swiftshader"),default="d3d11")
    args=ap.parse_args()
    if not args.tag.isdigit() or len(args.tag)>5:raise SystemExit("numeric isolated tag required")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1" or os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")!="1":raise SystemExit("explicit isolated QA opt-in required")
    if os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT") not in {"fortyseven","fortyeight","fortynine","fifty"}:raise SystemExit("Wave29 dedicated fixture slot required")
    args.variant="candidate";args.delay=80;args.budget=60;args.boot_timeout=240;args.single=False;args.watchdog=False;args.new_x=320;args.new_y=378;args.class_y=380
    args.inspect_buttons=False;args.verify_revoke=False;args.menu_baseline=False;args.lifecycle=True;args.separate_processes=True;args.freeze_first=True;args.render_scale=.5
    host=subprocess.Popen(["node",str(prior.ROOT/"tools/online_test/persistent_realm_partybrowser_host.js"),str(args.web.resolve()),"candidate",str(args.delay)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    try:
        origin=""
        for line in host.stdout:
            if line.startswith("BR_BROWSER_QA_READY "):origin=line.split()[1];break
            print("HOST",line.strip(),flush=True)
        assert origin.startswith("http://127.0.0.1:"),"isolated signed fixture startup failed"
        return asyncio.run(prior.run(args,origin))
    finally:
        try:host.communicate(input="stop\n",timeout=12)
        except subprocess.TimeoutExpired:host.terminate();host.wait(timeout=8)
if __name__=="__main__":raise SystemExit(main())
