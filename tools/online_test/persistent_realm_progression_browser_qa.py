#!/usr/bin/env python3
"""Exact exported Godot shared ledger: signed two-browser scroll/close/input QA.
Only isolated synthetic identities and local real PostgreSQL; no hosted gameplay.
Proof includes rendered pixels + real authoritative packets, not physical device FPS.
"""
import argparse
import asyncio
import io
import json
import os
import subprocess
from pathlib import Path
from PIL import Image, ImageChops
import persistent_realm_peer_menu_browser_qa as prior


from collections import Counter
def gold(c):
    r,g,b=c[:3]
    return 65<=r<=230 and 55<=g<=205 and 36<=b<=150 and 2<=r-g<=82 and 11<=g-b<=100
def uniform_border(seq):
    # Downsampled CSS borders mix ochre and dark green. Each edge still
    # forms a near-flat raster line, independent of scene pixels.
    mode,count=Counter(seq).most_common(1)[0]
    if not gold(mode):return 0.0
    return sum(gold(c) and max(abs(c[i]-mode[i]) for i in range(3))<=9 for c in seq)/len(seq)


def locate_card(image, css):
    w,h=image.size
    # Search the engine's exact continuous content-scale transform. Source
    # center/width/height and border color remain independent visual contracts.
    # Browser canvas 640x360 CSS can render logical width ~1113, not only
    # physical width or fixed 1280; use actual pixels, never guess touch points.
    pixels=image.convert('RGB')
    gold_rows=[[int(gold(pixels.getpixel((x,y)))) for x in range(w)] for y in range(h)]
    pref=[]
    for row in gold_rows:
        acc=[0]
        for bit in row: acc.append(acc[-1]+bit)
        pref.append(acc)
    best={"scores":[0,0]}
    for lw in range(max(300,int(w*.8)),1701):
        scale=w/lw;lh=h/scale
        width=min(320.0,lw-24.0)*scale;height=min(450.0,lh-46.0)*scale
        l=(w-width)/2;t=34*scale;r=l+width;b=t+height
        if width<20 or height<30 or b>=h or l<0:continue
        x1,x2=int(l+12*scale),int(r-12*scale)
        if x2<=x1:continue
        def line(y):
            return max((pref[yy][x2]-pref[yy][x1])/(x2-x1) for yy in range(max(0,round(y)-2),min(h,round(y)+3)))
        scores=[line(t+scale),line(b-scale)]
        score=min(scores)
        # Match a vertical border at both edges in the mid-panel area.
        # Pixel antialiasing means there can be one/two pixel drift.
        yy0,yy1=int(t+12*scale),int(b-12*scale)
        def vert(x):
            return max(sum(gold_rows[y][xx] for y in range(yy0,yy1))/max(1,yy1-yy0) for xx in range(max(0,round(x)-2),min(w,round(x)+3)))
        vertical=[vert(l+scale),vert(r-scale)]
        combined=min(scores+vertical)
        if combined>.68 and combined>=best.get('combined',0):
            def flat_h(y):
                return max(uniform_border([pixels.getpixel((x,yy)) for x in range(x1,x2)]) for yy in range(max(0,round(y)-2),min(h,round(y)+3)))
            def flat_v(x):
                return max(uniform_border([pixels.getpixel((xx,y)) for y in range(yy0,yy1)]) for xx in range(max(0,round(x)-2),min(w,round(x)+3)))
            hs=[flat_h(t+scale),flat_h(b-scale)];vs=[flat_v(l+scale),flat_v(r-scale)]
            combined=min(hs+vs)
            if combined<=best.get('combined',0):continue
            scores=hs;vertical=vs
            best={"rect":[l,t,r,b],"scale":scale,"scores":scores,"vertical_scores":vertical,"combined":combined,"logical_width":lw}
    return best

def scroll_diff(before, after, card):
    l,t,r,b = card["rect"]
    s = card["scale"]
    # Exclude fixed scope/header, scroll bar, and translucent outer margins.
    box = (int(l+14*s), int(t+84*s), int(r-26*s), int(b-12*s))
    if box[2] <= box[0] or box[3] <= box[1]:
        return 0.0
    d = ImageChops.difference(before.convert("RGB").crop(box), after.convert("RGB").crop(box))
    return sum(max(rgb) > 35 for rgb in d.getdata()) / (d.width * d.height)


async def ledger_lifecycle(a,b,ctx1,ctx2,one,two,report,out,origin,args,first_id,second_id):
    checks=report["checks"]
    def ck(key,value):
        checks[key]=bool(value)
        print("CHECK",key,checks[key],flush=True)
        assert checks[key],key
    def recent(entry, index, kind, direction="rx", pred=lambda q:True):
        return [p for p in entry["packets"][index:] if p["type"]==kind and p["direction"]==direction and pred(p)]
    def world_actions(entry,index):
        return [p for p in entry["packets"][index:] if p["direction"]=="tx" and (p["type"] in {"encounter_skill","encounter_strike","world_interact","inspect","social_action"} or p["type"] in {"input","movement_input","move"} and (abs(p.get("dx",0))>.001 or abs(p.get("dz",0))>.001))]
    async def chat(page,text):
        await page.bring_to_front()
        await page.locator("#canvas").focus()
        await page.keyboard.press("Enter")
        await page.wait_for_timeout(450)
        await page.keyboard.type(text,delay=45)
        await page.keyboard.press("Enter")
        await page.wait_for_timeout(350)
        await page.keyboard.press("Escape")
    async def snap(page,name):
        await page.bring_to_front()
        await page.wait_for_timeout(450)
        raw=await page.screenshot(path=str(out/(name+".png")),timeout=20000)
        return Image.open(io.BytesIO(raw)).copy()
    def css_at(im,point,page):
        return tuple(round(p * page.viewport_size[dim] / im.size[i]) for i,(p,dim) in enumerate(zip(point,("width","height"))))
    async def observed(page,name,visible=True):
        im=await snap(page,name)
        card=locate_card(im,page.viewport_size)
        report.setdefault("rendered_cards",{})[name]=card
        ck(name+"_rendered_border",card.get("combined",0)>=.68 if visible else card.get("combined",0)<.68)
        return im,card

    before=await prior.status(ctx2,origin)
    report["before_ledger"]=before
    ck("real_verified_progression",all(any(p["type"]=="progression_state" and p["direction"]=="rx" and p.get("scope")=="verified_character" for p in e["packets"]) for e in (one,two)))
    await observed(b,"quiet_exploration",False)
    marker=len(two["packets"])
    await chat(b,"/gear")
    await observed(b,"desktop_ledger")
    ck("desktop_open_no_action",not world_actions(two,marker))
    # Activate actual touch controls before a compact reflow, but use a point
    # inside the visible ledger so even the first finger is harmless.
    desk_im,desk_card=await observed(b,"desktop_ledger_touch_ready")
    l,t,r,bt=desk_card["rect"]
    await b.touchscreen.tap(*css_at(desk_im,((l+r)/2,t+desk_card["scale"]*70),b))
    await b.set_viewport_size({"width":640,"height":360})
    await b.wait_for_timeout(850)
    compact,card=await observed(b,"compact_ledger")
    l,t,r,bt=card["rect"];s=card["scale"]
    ck("compact_card_contained",0<=l<r<compact.width and 0<=t<bt<compact.height)
    # Actual browser swipe within the scroll body, avoiding fixed scope/close.
    start=css_at(compact,((l+r)/2,bt-35*s),b)
    end=css_at(compact,((l+r)/2,t+110*s),b)
    mk=len(two["packets"])
    cdp=await ctx2.new_cdp_session(b)
    try:
        await cdp.send("Input.dispatchTouchEvent",{"type":"touchStart","touchPoints":[{"x":start[0],"y":start[1],"id":0}]})
        for i in range(1,9):
            progress=i/8
            await cdp.send("Input.dispatchTouchEvent",{"type":"touchMove","touchPoints":[{"x":round(start[0]+(end[0]-start[0])*progress),"y":round(start[1]+(end[1]-start[1])*progress),"id":0}]})
            await b.wait_for_timeout(70)
        await cdp.send("Input.dispatchTouchEvent",{"type":"touchEnd","touchPoints":[]})
    finally:
        await cdp.detach()
    swipe,after_card=await observed(b,"compact_swiped")
    diff=scroll_diff(compact,swipe,card)
    report["touch_scroll_pixel_fraction"]=diff
    report["touch_scroll_path"]=[start,end]
    ck("touch_swipe_visible_scroll",diff>.025)
    ck("touch_swipe_no_world_action",not world_actions(two,mk))
    # Wheel is a PC interaction with the same view. Scroll back up.
    center=css_at(swipe,((l+r)/2,(t+bt)/2),b)
    await b.mouse.move(*center)
    await b.mouse.wheel(0,-660)
    await b.wait_for_timeout(800)
    wheel,_=await observed(b,"compact_wheel")
    report["wheel_scroll_pixel_fraction"]=scroll_diff(swipe,wheel,card)
    ck("mouse_wheel_visible_scroll",report["wheel_scroll_pixel_fraction"]>.025)
    ck("scroll_no_world_action",not world_actions(two,mk))
    close=css_at(wheel,(r-42*s,t+32*s),b)
    report["touch_close_css"]=close
    await b.touchscreen.tap(*close)
    await observed(b,"compact_closed",False)
    ck("touch_close_no_world_action",not world_actions(two,mk))
    await b.set_viewport_size({"width":1280,"height":720})
    await b.wait_for_timeout(650)
    await chat(b,"/quests")
    desktop,reopened=await observed(b,"desktop_reopened")
    l,t,r,bt=reopened["rect"];s=reopened["scale"]
    await b.mouse.click(*css_at(desktop,(r-42*s,t+32*s),b))
    await observed(b,"desktop_closed",False)
    ck("pointer_close_no_world_action",not world_actions(two,mk))
    after=await prior.status(ctx2,origin)
    report["after_ledger"]=after
    ck("ledger_no_reward_or_state_mutation",after["receipts"]==before["receipts"]==0 and after["legacySaves"]==before["legacySaves"]==0 and after["inventory"]==before["inventory"] and after["quests"]==before["quests"] and after["characters"]==before["characters"])
    # Ordinary movement outside after dismissing all GUI; persistent ACK +
    # same-character reconnect prove the new guard has not broken play.
    await b.locator("#canvas").focus()
    mm=len(two["packets"])
    await b.keyboard.down("a")
    await b.wait_for_timeout(850)
    await b.keyboard.up("a")
    await b.wait_for_timeout(1100)
    moves=recent(two,mm,"position_ack")
    cp=moves[-1] if moves else None
    report["movement_checkpoint"]=cp
    ck("ordinary_world_movement_after_ledger",bool(cp and cp.get("x",0)<.35 and any(p.get("dx",0)<-.1 for p in recent(two,mm,"input","tx"))))
    await b.wait_for_timeout(1800)
    start_index=len(two["packets"])
    drop=await ctx2.request.post(origin+"/qa/drop")
    assert drop.ok
    ck("same_character_reconnect",await prior.wait_pred(b,lambda:recent(two,start_index,"character_selected",pred=lambda p:p.get("character",{}).get("character_id")==second_id),60))
    final=await prior.status(ctx2,origin)
    report["database"]=final
    hero=next(x for x in final["characters"] if x["character_id"]==second_id)
    ck("position_durable",abs(float(hero["pos_x"])-cp["x"])<.18 and abs(float(hero["pos_z"])-cp["z"])<.18)
    ck("no_reward_legacy_quest_inventory_mutations",final["receipts"]==before["receipts"]==0 and final["legacySaves"]==before["legacySaves"]==0 and final["inventory"]==before["inventory"] and final["quests"]==before["quests"] and all(int(x["xp"])==0 and int(x["coins"])==0 for x in final["characters"]))
    one["archive_after_rejoin"]=await prior.archive_digest(a)
    ck("original_archive_preserved",one["archive_before"]==one["archive_after_rejoin"])
    await snap(b,"rejoined")

prior.run_lifecycle=ledger_lifecycle

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--web",type=Path,required=True)
    ap.add_argument("--out",type=Path,required=True)
    ap.add_argument("--tag",required=True)
    ap.add_argument("--renderer",choices=("d3d11","swiftshader"),default="d3d11")
    args=ap.parse_args()
    if not args.tag.isdigit() or len(args.tag)>5:
        raise SystemExit("numeric isolated tag required")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1" or os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")!="1":
        raise SystemExit("explicit isolated QA opt-in required")
    if os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT") not in {"fiftyfour","fiftyfive","fiftysix"}:
        raise SystemExit("Wave33 dedicated fixture slot required")
    args.variant="candidate";args.delay=80;args.budget=60;args.boot_timeout=240
    args.single=False;args.watchdog=False;args.new_x=320;args.new_y=378;args.class_y=380
    args.inspect_buttons=False;args.verify_revoke=False;args.menu_baseline=False
    args.lifecycle=True;args.separate_processes=True;args.freeze_first=True;args.render_scale=.5
    host=subprocess.Popen(["node",str(prior.ROOT/"tools/online_test/persistent_realm_partybrowser_host.js"),str(args.web.resolve()),"candidate",str(args.delay)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    try:
        origin=""
        for line in host.stdout:
            if line.startswith("BR_BROWSER_QA_READY "):
                origin=line.split()[1]
                break
            print("HOST",line.strip(),flush=True)
        assert origin.startswith("http://127.0.0.1:"),"isolated signed fixture startup failed"
        return asyncio.run(prior.run(args,origin))
    finally:
        try: host.communicate(input="stop\n",timeout=12)
        except subprocess.TimeoutExpired:
            host.terminate()
            host.wait(timeout=8)

if __name__=="__main__":
    raise SystemExit(main())
