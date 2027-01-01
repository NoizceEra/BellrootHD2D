#!/usr/bin/env python3
"""Real signed two-browser Need/Greed/Pass party agreement, compact touch."""
import os, asyncio, argparse, subprocess, json
from pathlib import Path
import persistent_realm_peer_menu_browser_qa as prior
prior.KINDS.update({"party_loot","party_loot_rule","party_loot_roll"})
old_scrub=prior.scrub
def scrub(raw,direction):
    q=old_scrub(raw,direction)
    if q and q["type"] in {"party_loot","party_loot_rule","party_loot_roll"}:
        m=json.loads(raw)
        for k in ("rule","choice","roll","announce","by_name"):
            if isinstance(m.get(k),(str,int,float,bool)):q[k]=m[k]
    return q
prior.scrub=scrub

async def loot_lifecycle(a,b,ctx1,ctx2,one,two,report,out,origin,args,first_id,second_id):
    c=report["checks"]
    def ck(name,value):
        c[name]=bool(value);print("CHECK",name,c[name],flush=True);assert c[name],name
    def recent(e,start,kind,direction="rx",pred=lambda q:True):
        return [p for p in e["packets"][start:] if p["type"]==kind and p["direction"]==direction and pred(p)]
    async def chat(page,text):
        await page.bring_to_front();await page.locator("#canvas").focus()
        await page.keyboard.press("Enter");await page.wait_for_timeout(450)
        await page.keyboard.type(text,delay=45);await page.keyboard.press("Enter")
        await page.wait_for_timeout(350);await page.keyboard.press("Escape")
    async def snap(page,name):
        await page.bring_to_front();await page.wait_for_timeout(500);await prior.screenshot(page,out,name)
        assert (out/(name+".png")).is_file(),name
    before=await prior.status(ctx1,origin);report["loot_before"]=before
    ai,bi=len(one["packets"]),len(two["packets"])
    await chat(a,"/invite "+two["name"])
    ck("ordinary_signed_invite",await prior.wait_pred(b,lambda:recent(two,bi,"party_invite"),12))
    await chat(b,"/accept")
    ck("ordinary_party_formed",await prior.wait_pred(b,lambda:recent(two,bi,"party_state",pred=lambda q:len(q.get("members",[]))==2) and recent(one,ai,"party_state",pred=lambda q:len(q.get("members",[]))==2),12))
    ai,bi=len(one["packets"]),len(two["packets"])
    await chat(a,"/loot needgreed")
    ck("real_shared_needgreed_agreement",await prior.wait_pred(b,lambda:recent(one,ai,"party_loot","tx",lambda q:q.get("action")=="set" and q.get("rule")=="need_greed") and recent(one,ai,"party_loot_rule",pred=lambda q:q.get("rule")=="need_greed") and recent(two,bi,"party_loot_rule",pred=lambda q:q.get("rule")=="need_greed"),12))
    await snap(b,"loot_desktop")
    # First touch triggers Godot's mobile UI reflow. Then resize to a
    # compact CSS viewport; coordinates are passed from its rendered pixels.
    await b.touchscreen.tap(800,560);await b.wait_for_timeout(700)
    await b.set_viewport_size({"width":640,"height":360});await b.wait_for_timeout(900)
    await snap(b,"loot_compact")
    report["rolls"]=[]
    for choice,x in (("need",args.need_x),("greed",args.greed_x),("pass",args.pass_x)):
        ai,bi=len(one["packets"]),len(two["packets"])
        await b.bring_to_front()
        await b.touchscreen.tap(x,args.roll_y)
        ck(choice+"_both_received",await prior.wait_pred(b,lambda:recent(two,bi,"party_loot","tx",lambda q:q.get("action")=="roll" and q.get("choice")==choice) and recent(two,bi,"party_loot_roll",pred=lambda q:q.get("choice")==choice) and recent(one,ai,"party_loot_roll",pred=lambda q:q.get("choice")==choice),12))
        await b.wait_for_timeout(600)
        sent=recent(two,bi,"party_loot","tx",lambda q:q.get("action")=="roll")
        ra=recent(one,ai,"party_loot_roll");rb=recent(two,bi,"party_loot_roll")
        ck(choice+"_exactly_once_and_match",len(sent)==len(ra)==len(rb)==1 and {k:v for k,v in ra[0].items() if k!="time_ms"}=={k:v for k,v in rb[0].items() if k!="time_ms"} and rb[0].get("name")==two["name"] and (rb[0].get("roll")==0 if choice=="pass" else isinstance(rb[0].get("roll"),int) and 1<=rb[0]["roll"]<=100))
        bad=[q for q in two["packets"][bi:] if q["direction"]=="tx" and (q["type"] in {"encounter_strike","encounter_skill","world_interact"} or q["type"] in {"input","movement_input","move"} and (abs(q.get("dx",0))>.001 or abs(q.get("dz",0))>.001))]
        ck(choice+"_no_world_actions",not bad)
        report["rolls"].append({"choice":choice,"sent":sent,"peer":ra,"self":rb,"world_packets":bad,"tap":[x,args.roll_y]})
        await snap(b,"roll_"+choice)
        # Respect the real server's 3-second roll throttle.
        await b.wait_for_timeout(3100)
    # Enter must open chat, not repeat a previously clicked roll.
    bi=len(two["packets"])
    await b.set_viewport_size({"width":1280,"height":720});await b.wait_for_timeout(650)
    await chat(b,"/loot rules")
    ck("enter_chat_not_repeat_roll",await prior.wait_pred(b,lambda:recent(two,bi,"party_loot","tx",lambda q:q.get("action")=="list"),10) and not recent(two,bi,"party_loot","tx",lambda q:q.get("action")=="roll"))
    ai,bi=len(one["packets"]),len(two["packets"])
    await chat(a,"/loot free")
    ck("actual_rule_removal",await prior.wait_pred(b,lambda:recent(two,bi,"party_loot_rule",pred=lambda q:q.get("rule")=="free_for_all") and recent(one,ai,"party_loot","tx",lambda q:q.get("action")=="set" and q.get("rule")=="free_for_all"),12))
    await snap(b,"rule_removed")
    after=await prior.status(ctx2,origin);report["after_rolls"]=after
    ck("roll_agreement_no_reward_or_inventory_mutation",after["receipts"]==before["receipts"]==0 and after["legacySaves"]==before["legacySaves"]==0 and after["inventory"]==before["inventory"] and after["quests"]==before["quests"] and all(int(x["xp"])==0 and int(x["coins"])==0 for x in after["characters"]))
    # Walk left after the controls close, then reconnect the same character.
    await b.bring_to_front();await b.locator("#canvas").focus();mark=len(two["packets"])
    await b.keyboard.down("a");await b.wait_for_timeout(850);await b.keyboard.up("a");await b.wait_for_timeout(1100)
    movement=recent(two,mark,"position_ack")
    cp=movement[-1] if movement else None;report["movement_checkpoint"]=cp
    ck("ordinary_movement_after_rolls",any(q.get("dx",0)<-.1 for q in recent(two,mark,"input","tx")) and cp and cp.get("x",0)<.35)
    await b.wait_for_timeout(1800)
    mm=len(two["packets"]);drop=await ctx2.request.post(origin+"/qa/drop");assert drop.ok
    ck("same_character_reconnect",await prior.wait_pred(b,lambda:recent(two,mm,"character_selected",pred=lambda q:q.get("character",{}).get("character_id")==second_id),60))
    final=await prior.status(ctx2,origin);report["database"]=final
    hero=next(x for x in final["characters"] if x["character_id"]==second_id)
    ck("position_durable",abs(float(hero["pos_x"])-cp["x"])<.18 and abs(float(hero["pos_z"])-cp["z"])<.18)
    ck("no_reward_legacy_quest_inventory_mutations",final["receipts"]==before["receipts"]==0 and final["legacySaves"]==before["legacySaves"]==0 and final["inventory"]==before["inventory"] and final["quests"]==before["quests"] and all(int(x["xp"])==0 and int(x["coins"])==0 for x in final["characters"]))
    one["archive_after_rejoin"]=await prior.archive_digest(a)
    ck("original_archive_preserved",one["archive_before"]==one["archive_after_rejoin"])
    await snap(b,"rejoined")

prior.run_lifecycle=loot_lifecycle
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--web",type=Path,required=True);ap.add_argument("--out",type=Path,required=True);ap.add_argument("--tag",required=True)
    ap.add_argument("--need-x",type=int,default=82);ap.add_argument("--greed-x",type=int,default=133);ap.add_argument("--pass-x",type=int,default=183);ap.add_argument("--roll-y",type=int,default=183)
    ap.add_argument("--renderer",choices=("d3d11","swiftshader"),default="d3d11")
    args=ap.parse_args()
    if not args.tag.isdigit() or len(args.tag)>5:raise SystemExit("numeric isolated tag required")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1" or os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")!="1":raise SystemExit("explicit isolated QA opt-in required")
    if os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT") not in {"fiftyone","fiftytwo","fiftythree"}:raise SystemExit("Wave32 dedicated fixture slot required")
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
