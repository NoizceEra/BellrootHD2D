#!/usr/bin/env python3
"""Real single-browser exploration/reward acceptance on disposable signed PostgreSQL.
No synthetic gameplay packets or real accounts. The fixture supplies only identity,
reads DB status, and drops the loopback socket once for durable reconnect evidence.
"""
import argparse,asyncio,hashlib,json,math,os,pathlib,subprocess,time,urllib.parse
from playwright.async_api import async_playwright
from persistent_realm_partybrowser_qa import ROOT,MODE,archive_digest,seed_archive,status,scrub as prior_scrub,screenshot,wait_pred

def scrub(raw,direction):
    try:
        m=json.loads(raw); k=m.get("type")
        q=prior_scrub(raw,direction)
        if q is None and k not in {"living_get","living_state","living_gather","economy_get","economy_state"}:return None
        if q is None:q={"type":k,"direction":direction}
        for key in ("site_id","region","material","hint","shared"):
            if isinstance(m.get(key),(str,bool)):q[key]=m[key]
        if k=="living_state":
            q["sites"]=[{key:s.get(key) for key in ("id","name","item","x","z","claimed")} for s in m.get("sites",[]) if isinstance(s,dict)]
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
    c=report["checks"]; entry={"name":"BR20QA"+args.tag+"1","packets":[],"page_errors":[],"engine_errors":[],"nonlocal_requests":[],"http_errors":[]}
    report["client"]=entry
    name=entry["name"]
    def latest(kind,start=0,direction="rx",pred=lambda _:True):
        return next((p for p in reversed(entry["packets"][start:]) if p["type"]==kind and p["direction"]==direction and pred(p)),None)
    def ck(key,ok):
        c[key]=bool(ok)
        print("CHECK",key,c[key],flush=True)
        assert c[key],key
    async with async_playwright() as pw:
        exe=pathlib.Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe")
        kw={"headless":True,"args":["--use-angle=d3d11","--disable-extensions","--no-first-run"]}
        if exe.exists():kw["executable_path"]=str(exe)
        browser=await pw.chromium.launch(**kw)
        ctx=await browser.new_context(viewport={"width":1280,"height":720},device_scale_factor=args.render_scale)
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
            ck("signed_no_guest",latest("join",direction="tx",pred=lambda p:p.get("signed") and p.get("realm_mode")==MODE and not p.get("has_guest")))
            welcome=latest("welcome");ck("existing_realm_capability_boundary",welcome and "exploration_discovery_v1" in welcome["features"] and "living_world_v1" not in welcome["features"] and "economy_v1" not in welcome["features"])
            selected=latest("character_selected")["character"]["character_id"]
            report["selected_character_id"]=selected
            report["admission"]=await status(ctx,origin);hero=report["admission"]["characters"][0]
            ck("actual_fresh_ledger",len(report["admission"]["characters"])==1 and int(hero["level"])==1 and int(hero["xp"])==0 and int(hero["coins"])==0 and report["admission"]["receipts"]==0)
            entry["archive_after_admission"]=await archive_digest(page)
            ck("archive_unchanged_admission",entry["archive_before"]==entry["archive_after_admission"])
            await screenshot(page,out,"admission")
            # Authored landmark from exact tracked world_exploration.js.
            # Persistent realm deliberately does not advertise living_gather or economy.
            site={"id":"chimecross_root_patch","x":2.8,"z":-2.5}
            report["authored_landmark"]=site
            ck("no_join_collect",not latest("progression_reward"))
            # Actual input path; every decision uses last acknowledged position,
            # never injects a move/interaction packet or edits game memory.
            await page.bring_to_front();await page.locator("#canvas").focus()
            mark=len(entry["packets"])
            def pos():
                ack=latest("position_ack",pred=lambda p:isinstance(p.get("x"),(int,float)) and isinstance(p.get("z"),(int,float)))
                return (ack["x"],ack["z"]) if ack else (float(hero["pos_x"]),float(hero["pos_z"]))
            for i in range(24):
                x,z=pos()
                dist=math.hypot(x-site["x"],z-site["z"])
                if dist<=2.65:break
                # Aim across the open near-spawn courtyard, then toward root patch.
                dx,dz=site["x"]-x,site["z"]-z
                key=("d" if dx>0 else "a") if abs(dx)>abs(dz)*.8 else ("s" if dz>0 else "w")
                await page.keyboard.down(key);await page.wait_for_timeout(350);await page.keyboard.up(key)
                await page.wait_for_timeout(550)
                print("MOVE",i,key,pos(),flush=True)
            x,z=pos();report["discovery_position"]={"x":x,"z":z}
            ck("actual_keywalk",any(p["type"]=="input" and p["direction"]=="tx" and (abs(p.get("dx",0))>.1 or abs(p.get("dz",0))>.1) for p in entry["packets"][mark:]))
            ck("authoritative_reached_landmark",math.hypot(x-site["x"],z-site["z"])<=3.0)
            ck("actual_discovery",await wait_pred(page,lambda:latest("progression_reward",pred=lambda p:p.get("source")=="exploration:chimecross_root_patch" and p.get("earned")=={"xp":12,"coins":0,"root_fibre":0}),12))
            report["after_discovery"]=await status(ctx,origin)
            ck("one_discovery_receipt",report["after_discovery"]["receipts"]==1 and int(report["after_discovery"]["characters"][0]["xp"])==12)
            await screenshot(page,out,"at_site")
            async def chat(text):
                await page.bring_to_front();await page.locator("#canvas").focus()
                await page.keyboard.press("Enter");await page.wait_for_timeout(450)
                await page.keyboard.type(text,delay=40);await page.keyboard.press("Enter")
                await page.wait_for_timeout(350);await page.keyboard.press("Escape")
            # Open and inspect actual authoritative quest/ledger UI via normal chat.
            # The living-world and economy capability checks must stay closed.
            await chat("/quests")
            await screenshot(page,out,"pinned_ledger")
            await chat("/quests")
            mark=len(entry["packets"])
            await chat("/gather")
            await chat("/inventory")
            ck("gated_actions_do_not_send",not any(p["direction"]=="tx" and p["type"] in {"living_gather","economy_get"} for p in entry["packets"][mark:]))
            # Explicitly leave and return to the actual 4u discovery radius.
            # The original award must remain exactly once.
            async def walk_to(tx,tz,threshold):
                for i in range(24):
                    x,z=pos()
                    if math.hypot(tx-x,tz-z)<=threshold:break
                    dx,dz=tx-x,tz-z
                    key=("d" if dx>0 else "a") if abs(dx)>abs(dz)*.8 else ("s" if dz>0 else "w")
                    await page.keyboard.down(key);await page.wait_for_timeout(350);await page.keyboard.up(key)
                    await page.wait_for_timeout(550)
                    print("WALK",i,key,pos(),flush=True)
            await walk_to(.6,1.8,.40)
            report["left_position"]=dict(zip(("x","z"),pos()))
            ck("left_discovery_radius",math.hypot(pos()[0]-site["x"],pos()[1]-site["z"])>4.15)
            await walk_to(site["x"],site["z"],2.6)
            report["reentry_position"]=dict(zip(("x","z"),pos()))
            ck("reentered_discovery_radius",math.hypot(pos()[0]-site["x"],pos()[1]-site["z"])<3.0)
            await page.wait_for_timeout(1100)
            report["after_reentry"]=await status(ctx,origin)
            ck("discovery_still_once",report["after_reentry"]["receipts"]==1 and int(report["after_reentry"]["characters"][0]["xp"])==12 and len([p for p in entry["packets"] if p["type"]=="progression_reward" and p.get("source")=="exploration:chimecross_root_patch"])==1)
            mark=len(entry["packets"])
            response=await ctx.request.post(origin+"/qa/drop");assert response.ok
            ck("same_character_rejoin",await wait_pred(page,lambda:latest("character_selected",mark,pred=lambda p:p.get("character",{}).get("character_id")==selected) and latest("progression_state",mark,pred=lambda p:p.get("xp")==12),60))
            report["final"]=await status(ctx,origin)
            ck("durable_exact_ledger",report["final"]["inventory"]==report["after_discovery"]["inventory"] and report["final"]["rewardReceipts"]==report["after_discovery"]["rewardReceipts"] and int(report["final"]["characters"][0]["xp"])==12)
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
    print("EXPLORATION_BROWSER_RESULT",json.dumps({"passed":report["passed"],"checks":c,"failure":report.get("failure")}),flush=True)
    return 0 if report["passed"] else 1

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--web",type=pathlib.Path,required=True);ap.add_argument("--out",type=pathlib.Path,required=True);ap.add_argument("--tag",required=True);ap.add_argument("--render-scale",type=float,default=.5);args=ap.parse_args()
    if not args.tag.isdigit() or len(args.tag)>5:raise SystemExit("short numeric synthetic tag only")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1" or os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")!="1" or os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT") not in {"eight","nine"}:raise SystemExit("explicit new disposable fixture opt-in required")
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
