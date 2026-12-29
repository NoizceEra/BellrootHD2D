#!/usr/bin/env python3
"""Actual dual signed local browsers: natural duel challenge expiry and fresh consent.

Only ordinary chat/keyboard/pointer inputs, the existing isolated auth fixture,
and an owned loopback disconnect for durability. No gameplay or clock injection.
"""
import sys, time, argparse, asyncio, os, subprocess
from pathlib import Path
from PIL import Image, ImageChops
EXPECT_STALE = "--expect-stale" in sys.argv
if EXPECT_STALE:
    import persistent_realm_partybrowser_qa as prior
else:
    # Dual-browser peer harness already supports actual touch events and
    # separate headless browser processes. The game and server are unmodified.
    import persistent_realm_peer_menu_browser_qa as prior
prior.KINDS.update({"duel","duel_challenge","duel_challenge_sent","duel_started","duel_tap","duel_ended","duel_left","duel_declined"})
old_scrub=prior.scrub
def scrub(raw,direction):
    import json
    q=old_scrub(raw,direction)
    if q and q["type"].startswith("duel"):
        m=json.loads(raw)
        for k in ("challenge_id","action","target_id","name","opponent","winner","reason","your_taps","opponent_taps","target_taps"):
            if isinstance(m.get(k),(str,int,float,bool)):q[k]=m[k]
    return q
prior.scrub=scrub

async def duel_lifecycle(a,b,ctx1,ctx2,one,two,report,out,origin,args,first_id,second_id):
    c=report["checks"]
    def ck(name,value):
        c[name]=bool(value)
        print("CHECK",name,c[name],flush=True)
        assert c[name],name
    def latest(e,start,kind,direction="rx",pred=lambda p:True):
        return next((p for p in reversed(e["packets"][start:]) if p["type"]==kind and p["direction"]==direction and pred(p)),None)
    async def chat(page,message):
        await page.bring_to_front();await page.locator("#canvas").focus()
        await page.keyboard.press("Enter");await page.wait_for_timeout(450)
        await page.keyboard.type(message,delay=35);await page.keyboard.press("Enter")
        await page.wait_for_timeout(300);await page.keyboard.press("Escape")
    async def challenge():
        ai,bi=len(one["packets"]),len(two["packets"])
        await chat(a,"/duel "+two["name"])
        ck("challenge_"+str(bi),await prior.wait_pred(b,lambda:latest(two,bi,"duel_challenge") and latest(one,ai,"duel","tx",lambda p:p["action"]=="challenge"),12))
        return ai,bi,latest(two,bi,"duel_challenge")
    async def snap(page,name):
        await page.bring_to_front();await page.wait_for_timeout(500);await prior.screenshot(page,out,name)
        assert (out/(name+".png")).is_file(),name
    before=await prior.status(ctx1,origin)
    report["duel_before"]=before
    await snap(b,"before_duel")
    ia,ib,offer=await challenge()
    report["offer"]=offer
    await snap(b,"live_duel")
    # Server-issued deadline (real clock). Leave the receiver alone beyond the
    # original 30s challenge lifetime, without a key or click.
    deadline=offer["expires_at"]
    remaining=max(0,deadline-int(time.time()*1000))+1600
    report["expiry_wait_ms"]=remaining
    assert 0<remaining<=35000,remaining
    await b.wait_for_timeout(remaining)
    await snap(b,"expired_duel")
    report["expiry_observed_at"]=int(time.time()*1000)
    ck("real_deadline_elapsed",report["expiry_observed_at"]>=deadline+1000)
    ck("no_accept_decline_or_tap_at_expiry",not latest(two,ib,"duel","tx",lambda p:p.get("action") in ("accept","decline","tap")))
    # The visual verifier compares the actual UI band in captured frames.
    # Crop positions taken from the authored dock geometry and baseline captures;
    # panel pixels measured only in its static interior, never whole scene.
    def crop(name):
        im=Image.open(out/(name+".png")).convert("RGB"); w,h=im.size
        return im.crop((round(12*w/1280),round(184*h/720),round(375*w/1280),round(228*h/720)))
    live,expired,empty=map(crop,("live_duel","expired_duel","before_duel"))
    def fraction(a,b):
        diff=ImageChops.difference(a,b);n=sum(max(px)<=3 for px in diff.get_flattened_data());return n/(a.width*a.height)
    report["visual"]={"live_vs_expired":fraction(live,expired),"empty_vs_live":fraction(empty,live),"empty_vs_expired":fraction(empty,expired)}
    print("DUEL_VISUAL",report["visual"],flush=True)
    ck("natural_expiry_visual_expected",report["visual"]["live_vs_expired"]>.80 if EXPECT_STALE else report["visual"]["live_vs_expired"]<.60)
    # Both versions must not send the expired challenge on a deliberate slash
    # command; baseline clears only after this command, candidate already did.
    mark=len(two["packets"])
    await chat(b,"/duel accept");await b.wait_for_timeout(700)
    ck("expired_command_no_network",not latest(two,mark,"duel","tx"))
    await snap(b,"after_expired_command")
    ia,ib,fresh=await challenge()
    ck("fresh_distinct_offer",fresh.get("challenge_id")!=offer.get("challenge_id"))
    await snap(b,"fresh_duel")
    if EXPECT_STALE:
        await chat(b,"/duel accept")
    else:
        await b.bring_to_front()
        await b.touchscreen.tap(args.accept_x,args.action_y)
    ck("fresh_actual_accept",await prior.wait_pred(b,lambda:latest(two,ib,"duel","tx",lambda p:p.get("action")=="accept" and p.get("challenge_id")==fresh.get("challenge_id")) and latest(two,ib,"duel_started") and latest(one,ia,"duel_started"),12))
    await snap(b,"active_duel")
    tm=len(two["packets"])
    if EXPECT_STALE:
        await chat(b,"/duel tap")
    else:
        await b.touchscreen.tap(args.active_tap_x,args.active_action_y)
    ck("intentional_one_gentle_tap",await prior.wait_pred(b,lambda:latest(two,tm,"duel_tap") and latest(two,tm,"duel","tx",lambda p:p.get("action")=="tap"),10))
    ck("one_tap_only",sum(p["type"]=="duel" and p["direction"]=="tx" and p.get("action")=="tap" for p in two["packets"][tm:])==1)
    lm=len(two["packets"])
    if EXPECT_STALE:
        await chat(b,"/duel leave")
    else:
        await b.touchscreen.tap(args.active_leave_x,args.active_action_y)
    ck("actual_leave_ends_duel",await prior.wait_pred(b,lambda:latest(two,lm,"duel_ended") and latest(two,lm,"duel","tx",lambda p:p.get("action")=="leave"),10))
    await snap(b,"duel_ended")
    if not EXPECT_STALE:
        # All three visible buttons were operated by actual browser touch.
        # They must not acquire a joystick or cast a world action.
        menu_packets=two["packets"][ib:]
        forbidden=[p for p in menu_packets if p["direction"]=="tx" and
            (p["type"] in {"encounter_strike","encounter_skill","world_interact"} or
             (p["type"] in {"movement_input","input","move"} and (abs(p.get("dx",0))>.001 or abs(p.get("dz",0))>.001)))]
        report["duel_touch_world_packets"]=forbidden
        ck("duel_touch_controls_never_move_or_cast",not forbidden)
        ck("touch_duel_actions_exactly_once",[p.get("action") for p in menu_packets if p["direction"]=="tx" and p["type"]=="duel"]==["accept","tap","leave"])
    await b.locator("#canvas").focus()
    mm=len(two["packets"]); await b.keyboard.down("d");await b.wait_for_timeout(350);await b.keyboard.up("d");await b.wait_for_timeout(900)
    ck("movement_still_works",latest(two,mm,"movement_input","tx",lambda p:abs(p.get("dx",0))>.1) or latest(two,mm,"input","tx",lambda p:abs(p.get("dx",0))>.1))
    checkpoint=latest(two,mm,"position_ack");report["movement_checkpoint"]=checkpoint
    await b.wait_for_timeout(1800)
    mm=len(two["packets"]);res=await ctx2.request.post(origin+"/qa/drop");assert res.ok
    ck("same_character_reconnect",await prior.wait_pred(b,lambda:latest(two,mm,"character_selected",pred=lambda p:p.get("character",{}).get("character_id")==second_id),60))
    final=await prior.status(ctx2,origin);report["database"]=final
    hero=next(x for x in final["characters"] if x["character_id"]==second_id)
    ck("position_durable",checkpoint and abs(float(hero["pos_x"])-checkpoint["x"])<.18 and abs(float(hero["pos_z"])-checkpoint["z"])<.18)
    ck("duel_no_reward_legacy_or_inventory_mutations",final["receipts"]==before["receipts"]==0 and final["legacySaves"]==before["legacySaves"] and final["inventory"]==before["inventory"] and final["quests"]==before["quests"] and [(x["character_id"],x["xp"],x["coins"]) for x in final["characters"]]==[(x["character_id"],x["xp"],x["coins"]) for x in before["characters"]])
    one["archive_after_rejoin"]=await prior.archive_digest(a)
    ck("original_archive_preserved",one["archive_before"]==one["archive_after_rejoin"])
    await snap(b,"rejoined")

prior.run_lifecycle=duel_lifecycle
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--web",type=Path,required=True)
    ap.add_argument("--out",type=Path,required=True)
    ap.add_argument("--tag",required=True)
    ap.add_argument("--expect-stale",action="store_true")
    ap.add_argument("--variant",choices=("candidate",),required=True)
    ap.add_argument("--lifecycle",action="store_true")
    ap.add_argument("--separate-processes",action="store_true")
    ap.add_argument("--freeze-first",action="store_true")
    ap.add_argument("--renderer",choices=("d3d11","swiftshader"),default="d3d11")
    ap.add_argument("--render-scale",type=float,default=.5,choices=(.25,.5,1.))
    ap.add_argument("--accept-x",type=int,default=145)
    ap.add_argument("--active-tap-x",type=int,default=174)
    ap.add_argument("--active-leave-x",type=int,default=274)
    ap.add_argument("--active-action-y",type=int,default=211)
    ap.add_argument("--action-y",type=int,default=196)
    args=ap.parse_args()
    if not args.tag.isdigit() or len(args.tag)>5:raise SystemExit("numeric isolated test tag required")
    if not args.lifecycle or not args.separate_processes or not args.freeze_first:raise SystemExit("isolated dual lifecycle required")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1" or os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")!="1":raise SystemExit("explicit isolated QA opt-in required")
    if os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT") not in {"fortythree","fortyfour","fortyfive","fortysix"}:raise SystemExit("Wave28 dedicated fixture slot required")
    args.delay=80; args.budget=60; args.boot_timeout=240; args.single=False; args.watchdog=False; args.new_x=320; args.new_y=378; args.class_y=380
    args.inspect_buttons=False;args.verify_revoke=False
    args.menu_baseline=False
    host=subprocess.Popen(["node",str(prior.ROOT/"tools/online_test/persistent_realm_partybrowser_host.js"),str(args.web.resolve()),"candidate",str(args.delay)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    try:
        origin=""
        for line in host.stdout:
            if line.startswith("BR_BROWSER_QA_READY "):origin=line.split()[1];break
            print("HOST",line.strip(),flush=True)
        assert origin.startswith("http://127.0.0.1:"),"isolated signed fixture host startup failed"
        return asyncio.run(prior.run(args,origin))
    finally:
        try:host.communicate(input="stop\n",timeout=12)
        except subprocess.TimeoutExpired:host.terminate();host.wait(timeout=8)
if __name__=="__main__":raise SystemExit(main())
