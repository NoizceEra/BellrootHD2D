#!/usr/bin/env python3
"""Real browser quick-action palette ownership and touch acceptance on disposable signed PostgreSQL.
No synthetic gameplay packets or real accounts. The fixture supplies only identity,
reads DB status, and drops the loopback socket once for durable reconnect evidence.
"""
import argparse,asyncio,hashlib,json,math,os,pathlib,subprocess,time,urllib.parse
from playwright.async_api import async_playwright
from PIL import Image
from collections import Counter
from persistent_realm_partybrowser_qa import ROOT,MODE,archive_digest,seed_archive,status,scrub as prior_scrub,screenshot,wait_pred

def scrub(raw,direction):
    try:
        m=json.loads(raw); k=m.get("type")
        q=prior_scrub(raw,direction)
        if q is None and k not in {"living_get","living_state","living_gather","economy_get","economy_state","encounter_strike","encounter_support","lfg","lfg_list","lfg_state","social_get","social_state","title","title_event","emote","chat","party_ping","chat_mode"}:return None
        if q is None:q={"type":k,"direction":direction}
        for key in ("site_id","region","material","hint","shared","action","title","selected","emote","phrase","kind","channel","text"):
            if isinstance(m.get(key),(str,bool)):q[key]=m[key]
        if k=="chat_mode":
            if isinstance(m.get("free"),bool):q["free"]=m["free"]
            if isinstance(m.get("phrases"),dict):q["phrases"]=sorted(x for x in m["phrases"] if isinstance(x,str))
        if k=="living_state":
            q["sites"]=[{key:s.get(key) for key in ("id","name","item","x","z","claimed")} for s in m.get("sites",[]) if isinstance(s,dict)]
        if k=="title" and isinstance(m.get("titles"),list): q["titles"]=[{"id":v.get("id"),"earned":v.get("earned")} for v in m["titles"]]
        if k=="welcome":
            q["features"]=[x for x in m.get("features",[]) if isinstance(x,str)]
        if k in ("progression_state","economy_state"):
            q["root_fibre"]=int(m.get("inventory",{}).get("root_fibre",0))
        if k=="progression_reward":
            q["earned"]={key:m.get("earned",{}).get(key,0) for key in ("xp","coins","root_fibre")}
        return q
    except (ValueError,TypeError,AttributeError):return None

async def run(args,origin):
    out=args.out;out.mkdir(parents=True,exist_ok=False)
    hashes={n:hashlib.sha256((args.web/n).read_bytes()).hexdigest() for n in ("index.pck","index.wasm","release.json")}
    report={"origin":origin,"physical_device":False,"render_scale":args.render_scale,"web_hashes":hashes,"source_head":subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip(),"release":json.loads((args.web/"release.json").read_text()),"checks":{}}
    c=report["checks"]; entry={"name":"BR27QA"+args.tag+"1","packets":[],"page_errors":[],"engine_errors":[],"nonlocal_requests":[],"http_errors":[]}
    report["client"]=entry
    name=entry["name"]
    def latest(kind,start=0,direction="rx",pred=lambda _:True):
        return next((p for p in reversed(entry["packets"][start:]) if p["type"]==kind and p["direction"]==direction and pred(p)),None)
    def pixels(name, rect, color):
        with Image.open(out/(name+".png")) as im:
            # CSS 1280x720 scaled screenshots (actual browser capture) only.
            w,h=im.size
            bounds=(round(rect[0]*w/640),round(rect[1]*h/360),round(rect[2]*w/640),round(rect[3]*h/360))
            return Counter(im.convert("RGB").crop(bounds).get_flattened_data())[color]
    def social_pixels(name):return pixels(name,(215,80,425,280),(234,217,178))
    def ck(key,ok):
        c[key]=bool(ok)
        print("CHECK",key,c[key],flush=True)
        assert c[key],key
    async with async_playwright() as pw:
        exe=pathlib.Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe")
        kw={"headless":True,"args":["--use-angle=d3d11","--disable-extensions","--no-first-run"]}
        if os.environ.get("BELLROOT_QA_CHROMIUM"):
            kw={"headless":True,"executable_path":os.environ["BELLROOT_QA_CHROMIUM"],"args":["--use-angle=swiftshader","--enable-unsafe-swiftshader","--disable-dev-shm-usage","--disable-extensions","--no-first-run"]}
        elif exe.exists():kw["executable_path"]=str(exe)
        browser=await pw.chromium.launch(**kw)
        ctx=await browser.new_context(viewport={"width":1280,"height":720},device_scale_factor=args.render_scale,has_touch=True)
        try:
            await ctx.route("**/*",lambda route:route.continue_() if route.request.url.startswith(origin+"/") else route.abort())
            async def socket_route(route):
                if route.url==origin.replace("http:","ws:")+"/world":route.connect_to_server()
                else:
                    entry["nonlocal_requests"].append(urllib.parse.urlsplit(route.url).netloc);await route.close()
            await ctx.route_web_socket("**/*",socket_route)
            page=await ctx.new_page()
            def frame(raw,direction):
                q=scrub(raw,direction)
                if q is not None:
                    q["time_ms"]=round(time.monotonic()*1000)
                    if len(entry["packets"])<18000:entry["packets"].append(q)
            def ws_handler(ws):
                assert ws.url==origin.replace("http:","ws:")+"/world"
                ws.on("framereceived",lambda raw:frame(raw,"rx"));ws.on("framesent",lambda raw:frame(raw,"tx"))
            page.on("websocket",ws_handler)
            page.on("pageerror",lambda e:entry["page_errors"].append(type(e).__name__))
            def console(m):
                if any(x in m.text for x in ("SCRIPT ERROR","Parse Error","ERROR:")):entry["engine_errors"].append(m.text[:200].split("eyJ")[0])
            page.on("console",console)
            page.on("request",lambda req:entry["nonlocal_requests"].append(urllib.parse.urlsplit(req.url).netloc) if not req.url.startswith(origin+"/") else None)
            page.on("response",lambda res:entry["http_errors"].append({"status":res.status,"path":urllib.parse.urlsplit(res.url).path}) if res.status>=400 else None)
            await page.goto(origin+"/",wait_until="domcontentloaded",timeout=30000)
            report["database_before"]=await status(ctx,origin)
            entry["archive_before"]=await seed_archive(page)
            await page.evaluate("""async () => {const r=await fetch('/auth/v1/signup',{method:'POST',headers:{'Content-Type':'application/json'},body:'{}'});if(!r.ok)throw Error('fixture auth failed');const t=(await r.json()).access_token;if(!t)throw Error('missing synthetic token');window.bellrootAuthToken=()=>t;}""")
            await page.locator("#customize").click(timeout=12000)
            await page.locator("#player-name").fill(name)
            await page.locator("#quality").select_option("lite")
            start=time.monotonic();await page.locator("#play").click();print("BOOT_BEGIN",flush=True)
            await page.locator("#canvas").wait_for(state="visible",timeout=240000)
            await page.locator("#status").wait_for(state="hidden",timeout=240000)
            report["boot_seconds"]=round(time.monotonic()-start,3);print("BOOT_END",report["boot_seconds"],flush=True)
            await page.wait_for_timeout(1200);await screenshot(page,out,"title")
            await page.mouse.click(320,378);await page.wait_for_timeout(1600);await screenshot(page,out,"calling")
            await page.mouse.click(630,174,delay=200);await page.keyboard.press("Control+a");await page.keyboard.type(name,delay=40)
            await page.mouse.click(880,380,delay=400)
            ck("signed_selected",await wait_pred(page,lambda:latest("character_selected") and latest("progression_state",pred=lambda p:p.get("scope")=="verified_character"),60))
            if not args.baseline:
                ck("safe_chat_mode_initial",await wait_pred(page,lambda:latest("chat_mode",direction="tx",pred=lambda p:p.get("free") is False) and latest("chat_mode",pred=lambda p:"hello" in p.get("phrases",[])),10))
                packets=entry["packets"]
                verified=next(i for i,p in enumerate(packets) if p["type"]=="progression_state" and p["direction"]=="rx" and p.get("scope")=="verified_character")
                sent=[i for i,p in enumerate(packets) if p["type"]=="chat_mode" and p["direction"]=="tx"]
                ck("safe_chat_mode_after_verified_progression",len(sent)==1 and sent[0]>verified)
            ck("signed_no_guest",latest("join",direction="tx",pred=lambda p:p.get("signed") and p.get("realm_mode")==MODE and not p.get("has_guest")))
            welcome=latest("welcome");ck("existing_realm_capability_boundary",welcome and "exploration_discovery_v1" in welcome["features"] and "living_world_v1" not in welcome["features"] and "economy_v1" not in welcome["features"])
            selected=latest("character_selected")["character"]["character_id"]
            report["selected_character_id"]=selected
            report["admission"]=await status(ctx,origin);hero=report["admission"]["characters"][0]
            ck("actual_fresh_ledger",len(report["admission"]["characters"])==1 and int(hero["level"])==1 and int(hero["xp"])==0 and int(hero["coins"])==0 and report["admission"]["receipts"]==0)
            entry["archive_after_admission"]=await archive_digest(page)
            ck("archive_unchanged_admission",entry["archive_before"]==entry["archive_after_admission"])
            await screenshot(page,out,"admission")
            # Start near actual Sentinel without any gameplay packet injection.
            center=(5.,4.)
            await page.bring_to_front();await page.locator("#canvas").focus()
            def pos():
                ack=latest("position_ack",pred=lambda p:isinstance(p.get("x"),(int,float)) and isinstance(p.get("z"),(int,float)))
                return (ack["x"],ack["z"]) if ack else (float(hero["pos_x"]),float(hero["pos_z"]))
            for i in range(12):
                if math.hypot(pos()[0]-center[0],pos()[1]-center[1]) < 4.0:break
                await page.keyboard.down("d");await page.wait_for_timeout(350);await page.keyboard.up("d")
                await page.wait_for_timeout(500)
                print("MOVE",pos(),flush=True)
            ck("near_sentinel",math.hypot(pos()[0]-center[0],pos()[1]-center[1])<4.5)
            cdp=await ctx.new_cdp_session(page)
            # Actual Chromium touch dispatch (not game-memory or input packet injection).
            async def touch(kind,points=[]):
                await cdp.send("Input.dispatchTouchEvent",{"type":kind,"touchPoints":[{"x":x,"y":y,"id":i} for i,x,y in points]})
            # First benign touch enables auto controls on desktop browser.
            await touch("touchStart",[(0,400,360)]);await touch("touchEnd");await page.wait_for_timeout(250)
            await screenshot(page,out,"touch_controls")
            before=len(entry["packets"])
            await touch("touchStart",[(0,1192,632)]);await page.wait_for_timeout(85)
            await touch("touchCancel");await page.wait_for_timeout(900)
            report["cancel_packets"]=[p for p in entry["packets"][before:] if p["type"] in {"encounter_skill","encounter_hit"}]
            c["cancel_does_not_cast"]=not any(p["type"]=="encounter_skill" and p["direction"]=="tx" for p in report["cancel_packets"])
            print("CHECK cancel_does_not_cast",c["cancel_does_not_cast"],report["cancel_packets"],flush=True)
            # A deliberate tap at the same position must submit precisely one action.
            await page.wait_for_timeout(3200)
            before=len(entry["packets"])
            await touch("touchStart",[(0,1192,632)]);await page.wait_for_timeout(85);await touch("touchEnd")
            await page.wait_for_timeout(1200)
            report["tap_packets"]=[p for p in entry["packets"][before:] if p["type"] in {"encounter_skill","encounter_hit"}]
            ck("deliberate_touch_cast_once",len([p for p in report["tap_packets"] if p["direction"]=="tx" and p["type"]=="encounter_skill" and p.get("slot")==0])==1)
            await screenshot(page,out,"after_cast")
            # Open through the rendered ordinary quick button. Baseline uses
            # pointer to reproduce a visible menu even when touch steals the button.
            async def tap(x,y):
                await touch("touchStart",[(0,x,y)]);await page.wait_for_timeout(70);await touch("touchEnd");await page.wait_for_timeout(450)
            def world_actions(start):
                return [q for q in entry["packets"][start:] if q["direction"]=="tx" and (q["type"] in {"encounter_strike","encounter_skill","encounter_support","emote","chat","party_ping"} or (q["type"]=="input" and abs(q.get("dx",0))+abs(q.get("dz",0))>.1))]
            await screenshot(page,out,"quick_before")
            if args.baseline:
                await page.mouse.click(218,414,delay=100);await page.wait_for_timeout(600)
            else:
                await tap(218,414)
            await screenshot(page,out,"emote_open")
            mark=len(entry["packets"])
            await touch("touchStart",[(0,180,350)]);await touch("touchMove",[(0,80,350)]);await page.wait_for_timeout(450);await touch("touchEnd");await page.wait_for_timeout(450)
            report["quick_gesture_packets"]=world_actions(mark)
            print("QUICK_GESTURE",report["quick_gesture_packets"],flush=True)
            if not args.baseline: ck("emote_modal_blocks_world",not report["quick_gesture_packets"])
            await screenshot(page,out,"emote_after_gesture")
            mark=len(entry["packets"])
            await page.keyboard.press("Escape");await page.wait_for_timeout(450);await screenshot(page,out,"quick_escape_once")
            report["escape_world_packets"]=world_actions(mark)
            if args.baseline:
                print("BASELINE_VISUAL_CAPTURE",flush=True)
            else:
                ck("escape_no_world_action",not report["escape_world_packets"])
                # Normal touch open after Escape, then actual touch-selected emote.
                await tap(218,414);await screenshot(page,out,"emote_reopened")
                mark=len(entry["packets"])
                await tap(args.choose_x,args.choose_y)
                ck("actual_wave_transmitted_once",len([q for q in entry["packets"][mark:] if q["direction"]=="tx" and q["type"]=="emote" and q.get("emote")=="wave"])==1)
                ck("server_wave_received",await wait_pred(page,lambda:latest("emote",mark,pred=lambda q:q.get("emote")=="wave") is not None,5))
                ck("emote_only_action",len(world_actions(mark))==1)
                await screenshot(page,out,"emote_selected")
                # Say is server-authorized preset phrase id only, never free text.
                await page.wait_for_timeout(1600)
                await tap(args.say_toggle_x,414)
                await screenshot(page,out,"phrase_open")
                await page.set_viewport_size({"width":640,"height":360});await page.wait_for_timeout(700);await screenshot(page,out,"phrase_compact")
                await page.set_viewport_size({"width":1280,"height":720});await page.wait_for_timeout(450)
                mark=len(entry["packets"])
                await tap(args.phrase_x,args.phrase_y)
                ck("preset_phrase_transmitted_once",len([q for q in entry["packets"][mark:] if q["direction"]=="tx" and q["type"]=="chat" and q.get("phrase")=="hello" and not q.get("text")])==1)
                ck("server_preset_received",await wait_pred(page,lambda:latest("chat",mark,pred=lambda q:q.get("text")=="Hello!") is not None,5))
                ck("phrase_only_action",len(world_actions(mark))==1)
                await screenshot(page,out,"phrase_selected")
            if not args.baseline:
                # Normal closed picker must restore world controls.
                await touch("touchStart",[(0,400,360)]);await touch("touchEnd");await page.wait_for_timeout(250)
                # Drag and cancel: movement reaches authoritative server, then stops.
                before=len(entry["packets"])
                await touch("touchStart",[(0,118,600)]);await touch("touchMove",[(0,190,600)]);await page.wait_for_timeout(500)
                await touch("touchCancel");await page.wait_for_timeout(1200)
                report["stick_packets"]=[p for p in entry["packets"][before:] if p["type"]=="input" and p["direction"]=="tx"]
                ck("touch_stick_moves",any(abs(p.get("dx",0))>.1 or abs(p.get("dz",0))>.1 for p in report["stick_packets"]))
                ck("touch_cancel_stops",report["stick_packets"] and abs(report["stick_packets"][-1].get("dx",0))<.01 and abs(report["stick_packets"][-1].get("dz",0))<.01)
                report["checkpoint_before_drop"]={"x":pos()[0],"z":pos()[1]}
                mark=len(entry["packets"])
                response=await ctx.request.post(origin+"/qa/drop");assert response.ok
                ck("same_character_rejoin",await wait_pred(page,lambda:latest("character_selected",mark,pred=lambda p:p.get("character",{}).get("character_id")==selected) and latest("progression_state",mark,pred=lambda p:p.get("scope")=="verified_character"),60))
                ck("safe_chat_mode_rejoin",await wait_pred(page,lambda:latest("chat_mode",mark,direction="tx",pred=lambda p:p.get("free") is False) and latest("chat_mode",mark,pred=lambda p:"hello" in p.get("phrases",[])),10))
                tail=entry["packets"][mark:]
                verified=next(i for i,p in enumerate(tail) if p["type"]=="progression_state" and p["direction"]=="rx" and p.get("scope")=="verified_character")
                sent=[i for i,p in enumerate(tail) if p["type"]=="chat_mode" and p["direction"]=="tx"]
                ck("safe_chat_mode_rejoin_after_verified",len(sent)==1 and sent[0]>verified)
                report["final"]=await status(ctx,origin)
                joined=latest("character_selected",mark)["character"];checkpoint=report["checkpoint_before_drop"]
                ck("acknowledged_position_durable",math.hypot(float(joined["pos_x"])-checkpoint["x"],float(joined["pos_z"])-checkpoint["z"])<.15 and math.hypot(float(report["final"]["characters"][0]["pos_x"])-checkpoint["x"],float(report["final"]["characters"][0]["pos_z"])-checkpoint["z"])<.15)
                ck("no_unearned_reward",report["final"]["inventory"]==report["admission"]["inventory"] and report["final"]["receipts"]==0 and int(report["final"]["characters"][0]["xp"])==0)
                entry["archive_after_rejoin"]=await archive_digest(page)
                ck("archive_preserved",entry["archive_before"]==entry["archive_after_rejoin"])
                ck("no_legacy_state",report["final"]["legacySaves"]==report["database_before"]["legacySaves"] and not any(p["direction"]=="tx" and p["type"] in {"save_get","save_put","save_peek"} for p in entry["packets"]))
                await screenshot(page,out,"rejoined")
        except Exception as e:
            report["failure"]=f"{type(e).__name__}: {str(e)[:250]}"
            print("FAILURE",report["failure"],flush=True)
            if "page" in locals():await screenshot(page,out,"failure")
        finally:
            c["no_page_errors"]=not entry["page_errors"];c["no_engine_errors"]=not entry["engine_errors"];c["no_http_errors"]=not entry["http_errors"];c["no_off_origin_requests"]=not entry["nonlocal_requests"]
            await ctx.close();await browser.close()
    report["passed"]=bool(c and all(c.values()) and "failure" not in report)
    (out/"report.json").write_text(json.dumps(report,indent=2),encoding="utf8")
    print("QUICK_BROWSER_RESULT",json.dumps({"passed":report["passed"],"checks":c,"failure":report.get("failure")}),flush=True)
    return 0 if report["passed"] else 1

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--web",type=pathlib.Path,required=True);ap.add_argument("--out",type=pathlib.Path,required=True);ap.add_argument("--tag",required=True);ap.add_argument("--render-scale",type=float,default=.5);ap.add_argument("--compact",action="store_true");ap.add_argument("--baseline",action="store_true");ap.add_argument("--choose-x",type=int,default=540);ap.add_argument("--choose-y",type=int,default=300);ap.add_argument("--phrase-x",type=int,default=540);ap.add_argument("--phrase-y",type=int,default=220);ap.add_argument("--say-toggle-x",type=int,default=450);args=ap.parse_args()
    if not args.tag.isdigit() or len(args.tag)>5:raise SystemExit("short numeric synthetic tag only")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1" or os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")!="1" or os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT") not in {"thirtynine","forty","fortyone","fortytwo"}:raise SystemExit("explicit new disposable fixture opt-in required")
    host=subprocess.Popen(["node",str(ROOT/"tools/online_test/persistent_realm_partybrowser_host.js"),str(args.web.resolve()),"candidate","80"],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    try:
        origin=""
        for line in host.stdout:
            if line.startswith("BR_BROWSER_QA_READY "):origin=line.split()[1];break
            print("HOST",line.strip(),flush=True)
        assert origin.startswith("http://127.0.0.1:"),"fixture host startup failed"
        return asyncio.run(run(args,origin))
    finally:
        try:host.communicate(input="stop\n",timeout=12)
        except subprocess.TimeoutExpired:host.terminate();host.wait(timeout=8)
if __name__=="__main__":raise SystemExit(main())
