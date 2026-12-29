#!/usr/bin/env python3
"""Loopback-only Godot browser acceptance; real exported WASM/PCK and real PG.
No existing user profiles, accounts, secrets, or hosted services. Synthetic
tokens are never retained in evidence; only approved protocol fields.
"""
import argparse, asyncio, hashlib, json, os, pathlib, subprocess, time, urllib.parse
from playwright.async_api import async_playwright

ROOT=pathlib.Path(__file__).resolve().parents[2]
MODE="persistent_realm_v1"
VIEWPORT={"width":1280,"height":720}
KINDS={"join","welcome","error","account_ready","character_create","character_created","character_select","character_selected","position_ack","player_move","player_moves","player_join","player_leave","nearby_players","movement_input","move","input","save_get","save_put","save_peek","save_state","save_ok","progression_state","cloud_save_loaded","cloud_save_saved","party_state","party_invite","party_accept","party_deed","loot","reward","encounter_skill","encounter_strike","world_interact","progression_reward","character_inventory","inventory_state","actor_state"}
def scrub(payload, direction):
    try:
        m=json.loads(payload)
        kind=m.get("type")
        if kind not in KINDS:return None
        q={"type":kind,"direction":direction}
        for k in ("code","realm_mode","movement_protocol","name","id","character_id","map","seq","ack_seq","x","z","dx","dz","level","xp","coins","scope","target_id","source","event","duplicate","phase","participant_count"):
            v=m.get(k)
            if isinstance(v,(str,int,float,bool)):q[k]=v
        if kind=="progression_reward" and isinstance(m.get("earned"),dict):q["earned"]={k:m["earned"].get(k) for k in ("xp","coins")}
        if kind=="join":q["signed"]=bool(m.get("oidc_token"));q["has_guest"]=bool(m.get("session"))
        if kind=="welcome":q["players"]=[{k:x.get(k) for k in ("id","name","x","z")} for x in m.get("players",[]) if isinstance(x,dict)]
        for field in ("player","character","spawn","position"):
            x=m.get(field)
            if isinstance(x,dict):q[field]={k:x[k] for k in ("id","name","handle","character_id","level","xp","coins","x","z","pos_x","pos_z") if k in x}
        for field in ("players","moves"):
            if kind=="welcome":continue
            v=m.get(field)
            if isinstance(v,list):
                q[field]=[{k:x[k] for k in ("id","name","x","z","pos_x","pos_z","seq") if k in x} if isinstance(x,dict) else {"id":x[0],"x":x[1],"z":x[2]} for x in v if isinstance(x,dict) or isinstance(x,list) and len(x)>=3]
        return q
    except(ValueError,TypeError,AttributeError):return None

async def screenshot(page,out,name):
    try:await page.screenshot(path=str(out/(name+".png")),timeout=12000)
    except Exception:pass
async def archive_digest(page):
    # Read only synthetic isolated browser profile, return keys and payload
    # digests, not save contents.
    return await page.evaluate(r'''async () => {
      const out=[];
      for(const info of await indexedDB.databases()){
       if(info.name!='/userfs')continue;
       const conn=await new Promise((resolve,reject)=>{const q=indexedDB.open(info.name);q.onsuccess=()=>resolve(q.result);q.onerror=()=>reject(q.error)});
       try {
        if(!conn.objectStoreNames.contains('FILE_DATA'))continue;
        const tx=conn.transaction('FILE_DATA','readonly'),store=tx.objectStore('FILE_DATA');
        const rows=await new Promise((resolve,reject)=>{const a=[],r=store.openCursor();r.onerror=()=>reject(r.error);r.onsuccess=()=>{const c=r.result;if(!c)return resolve(a);if(c.value?.contents&&/save\.json/.test(String(c.key)))a.push({key:String(c.key),contents:c.value.contents,mode:c.value.mode});c.continue()}});
        for(const r of rows){const hash=await crypto.subtle.digest('SHA-256',r.contents);out.push({key:r.key,bytes:r.contents.byteLength,mode:r.mode,sha256:Array.from(new Uint8Array(hash),x=>x.toString(16).padStart(2,'0')).join('')});}
       }finally{conn.close()}
      }
      return out;
    }''')

async def seed_archive(page):
    # Exact tracked fixture copied into this fresh test-only browser context.
    # Deliberately tamper wealth/level in *local* data: a valid historical
    # checksum-less save must not turn into authoritative online progress.
    fixture=json.loads(subprocess.check_output(["git","show","HEAD:tools/fixtures/m25_current.json"],cwd=ROOT))
    fixture.pop("_checksum",None)
    fixture["level"]=20;fixture["xp"]=1740
    fixture["flags"]["coins"]=946217
    fixture["flags"]["player_name"]="ArchivedQA"
    raw=json.dumps(fixture,sort_keys=True,separators=(",",":"))
    expected=hashlib.sha256(raw.encode()).hexdigest()
    key="/userfs/godot/app_userdata/Bellroot/save.json"
    await page.evaluate(r'''async ({key,raw})=>{
      const conn=await new Promise((resolve,reject)=>{
       const r=indexedDB.open('/userfs',21);
       r.onupgradeneeded=()=>{const st=r.result.createObjectStore('FILE_DATA');st.createIndex('timestamp','timestamp',{unique:false})};
       r.onsuccess=()=>resolve(r.result);r.onerror=()=>reject(r.error)
      });
      try {
       const tx=conn.transaction('FILE_DATA','readwrite'), store=tx.objectStore('FILE_DATA');
       for(const name of ['/userfs/godot','/userfs/godot/app_userdata','/userfs/godot/app_userdata/Bellroot'])store.put({timestamp:new Date(),mode:16895},name);
       store.put({timestamp:new Date(),mode:33206,contents:new TextEncoder().encode(raw)},key);
       await new Promise((resolve,reject)=>{tx.oncomplete=resolve;tx.onerror=()=>reject(tx.error)});
      }finally{conn.close()}
    }''',{"key":key,"raw":raw})
    before=await archive_digest(page)
    assert any(x["key"]==key and x["sha256"]==expected for x in before),"synthetic legacy seed did not roundtrip"
    return before

async def status(ctx,origin):
    r=await ctx.request.get(origin+"/qa/status");assert r.ok
    return await r.json()
async def wait_pred(page,pred,sec):
    started=time.monotonic()
    while time.monotonic()-started<sec:
        if pred():return True
        await page.wait_for_timeout(200)
    return False
def packet(entry,t,direction="rx",pred=lambda _:True):
    return next((p for p in entry["packets"] if p["type"]==t and p["direction"]==direction and pred(p)),None)
async def run(args,origin):
    out=args.out;out.mkdir(parents=True,exist_ok=False)
    report={"variant":args.variant,"origin":origin,"delay_per_direction_ms":args.delay,"physical_device":False,"render_scale":args.render_scale,"separate_processes":args.separate_processes,"freeze_first":args.freeze_first,"single_client_only":args.single,"clients":[],"checks":{}}
    async with async_playwright() as pw:
        exe=pathlib.Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe")
        kwargs={"headless":True,"args":["--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-extensions","--no-first-run"]}
        if exe.exists():kwargs["executable_path"]=str(exe)
        browser=await pw.chromium.launch(**kwargs)
        browsers=[browser]
        contexts=[]
        try:
            async def open_client(i):
                name="BR15QA"+args.tag+str(i)
                owner=browser
                if i>1 and args.separate_processes:
                    owner=await pw.chromium.launch(**kwargs);browsers.append(owner)
                ctx=await owner.new_context(viewport=VIEWPORT,device_scale_factor=args.render_scale)
                contexts.append(ctx)
                await ctx.route("**/*",lambda route:route.continue_() if route.request.url.startswith(origin+"/") else route.abort())
                entry={"name":name,"packets":[],"page_errors":[],"engine_errors":[],"nonlocal_requests":[],"http_errors":[],"stage":"landing"}
                report["clients"].append(entry)
                async def socket_route(route):
                    if route.url==origin.replace("http:","ws:")+"/world":route.connect_to_server()
                    else:
                        entry["nonlocal_requests"].append(urllib.parse.urlsplit(route.url).netloc)
                        await route.close()
                await ctx.route_web_socket("**/*",socket_route)
                page=await ctx.new_page()
                await page.bring_to_front()
                def frame(raw,direction):
                    p=scrub(raw,direction)
                    if p is not None:
                        p["time_ms"]=round(time.monotonic()*1000)
                        if len(entry["packets"])<4500:entry["packets"].append(p)
                def ws_handler(ws):
                    assert ws.url.startswith(origin.replace("http:","ws:")+"/world"),"unexpected WebSocket origin"
                    ws.on("framereceived",lambda raw:frame(raw,"rx"));ws.on("framesent",lambda raw:frame(raw,"tx"))
                page.on("websocket",ws_handler)
                page.on("pageerror",lambda error:entry["page_errors"].append(type(error).__name__))
                def console_error(m):
                    if any(x in m.text for x in ("SCRIPT ERROR","Parse Error","ERROR:")):
                        # Keep diagnostics without any tokens, data or packet body.
                        entry["engine_errors"].append(m.text[:200].split("eyJ")[0])
                page.on("console",console_error)
                page.on("request",lambda r:entry["nonlocal_requests"].append(urllib.parse.urlsplit(r.url).netloc) if not r.url.startswith(origin+"/") else None)
                page.on("response",lambda r:entry["http_errors"].append({"status":r.status,"path":urllib.parse.urlsplit(r.url).path}) if r.status>=400 else None)
                await page.goto(origin+"/",wait_until="domcontentloaded",timeout=30000)
                if i==1:report["database_before"]=await status(ctx,origin)
                if args.variant=="candidate":
                    if i==1:entry["archive_before"]=await seed_archive(page)
                    # Synthetic identity from the local fixture, kept only in
                    # a page closure; actual game consumes the usual bridge.
                    await page.evaluate("""async () => {
                       const res=await fetch('/auth/v1/signup',{method:'POST',headers:{'Content-Type':'application/json'},body:'{}'});
                       if(!res.ok)throw Error('fixture authentication failed');
                       const token=(await res.json()).access_token;
                       if(!token)throw Error('no signed fixture token');
                       window.bellrootAuthToken=()=>token;
                    }""")
                await page.locator("#customize").click(timeout=12000)
                await page.locator("#player-name").fill(name)
                await page.locator("#quality").select_option("lite")
                start=time.monotonic()
                await page.locator("#play").click()
                entry["stage"]="boot"
                print("BOOT_BEGIN",name,flush=True)
                await page.locator("#canvas").wait_for(state="visible",timeout=args.boot_timeout*1000)
                try:
                    await page.locator("#status").wait_for(state="hidden",timeout=args.boot_timeout*1000)
                except Exception:
                    entry["boot_failure_dom"]=await page.evaluate("""()=>({title:document.querySelector('#status-title')?.textContent,message:document.querySelector('#status-message')?.textContent,progress:document.querySelector('#status-progress')?.value,visibility:document.visibilityState,events:JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').filter(e=>['boot','error','rejection','context-lost'].includes(e.event))})""")
                    await screenshot(page,out,name+"_boot_failure")
                    raise
                entry["boot_seconds"]=round(time.monotonic()-start,3)
                print("BOOT_END",name,entry["boot_seconds"],flush=True)
                await page.wait_for_timeout(1200)
                entry["stage"]="title"
                await screenshot(page,out,name+"_title")
                await page.mouse.click(args.new_x,args.new_y)
                await page.wait_for_timeout(1600)
                entry["stage"]="calling"
                await screenshot(page,out,name+"_calling")
                await page.mouse.click(630,174,delay=200)
                await page.keyboard.press("Control+a")
                await page.keyboard.type(name,delay=40)
                await page.wait_for_timeout(300)
                await page.mouse.click(args.class_x,args.class_y,delay=400)
                await page.wait_for_timeout(1500)
                await screenshot(page,out,name+"_after_calling")
                entry["stage"]="admission"
                print("JOIN_ATTEMPT",name,flush=True)
                return page,ctx,entry
            a,ctx1,one=await open_client(1)
            success=await wait_pred(a,lambda:packet(one,"error",pred=lambda p:p.get("code")=="realm_mode_required") if args.variant=="baseline" else packet(one,"character_selected"),args.budget)
            await screenshot(a,out,one["name"]+"_admission")
            print("FIRST_ADMISSION",success,flush=True)
            if args.variant=="baseline":
                sent_legacy=bool(packet(one,"join","tx",lambda p:p.get("signed") and not p.get("realm_mode")))
                report["archive_digest"]=await archive_digest(a)
                report["database"]=await status(ctx1,origin)
                # Actual Wave14 browser requires wss://; this HTTP loopback
                # baseline is deliberately not admitted. Report the transport
                # guard separately from an actual signed backend refusal.
                transport_blocked=bool(not sent_legacy and report["database"]["counts"]["connections"]==0 and report["archive_digest"])
                report["baseline_outcome"]={"signed_backend_refusal":bool(sent_legacy and success),"web_transport_guard":transport_blocked}
                report["checks"]["old_web_not_admitted"]=bool(sent_legacy and success or transport_blocked)
                report["checks"]["no_welcome"]=not bool(packet(one,"welcome"))
                before=report["database_before"]
                report["checks"]["no_db_character_or_legacy_write"]=report["database"]["characters"]==before["characters"] and report["database"]["legacySaves"]==before["legacySaves"] and report["database"]["receipts"]==before["receipts"]
            else:
                report["checks"]["first_signed_persistent_join"]=bool(packet(one,"join","tx",lambda p:p.get("signed") and p.get("realm_mode")==MODE and not p.get("has_guest")))
                report["checks"]["first_authoritative_selection"]=bool(success and packet(one,"welcome",pred=lambda p:p.get("realm_mode")==MODE))
                entry_db=await status(ctx1,origin)
                report["first_db"]=entry_db
                hero=next((x for x in entry_db["characters"] if x["handle"]==one["name"]),None)
                report["checks"]["forged_offline_wealth_absent"]=bool(hero and int(hero["level"])==1 and int(hero["xp"])==0 and int(hero["coins"])==0 and entry_db["legacySaves"]==report["database_before"]["legacySaves"])
                one["archive_after_admission"]=await archive_digest(a)
                report["checks"]["archive_unchanged_on_admission"]=one["archive_before"]==one["archive_after_admission"]
                if success and args.single:
                    # Independent actual client movement/rejoin, if this host
                    # cannot boot two heavyweight software-rendered contexts.
                    # This is explicitly NOT the two-player acceptance gate.
                    before=await status(ctx1,origin)
                    old=next(x for x in before["characters"] if x["handle"]==one["name"])
                    start_idx=len(one["packets"])
                    await a.bring_to_front();await a.locator("#canvas").focus()
                    await a.keyboard.down("d");await a.wait_for_timeout(1500);await a.keyboard.up("d")
                    after=before
                    for _ in range(30):
                        await a.wait_for_timeout(350);after=await status(ctx1,origin)
                        moved=next(x for x in after["characters"] if x["handle"]==one["name"])
                        if abs(float(moved["pos_x"])-float(old["pos_x"]))+abs(float(moved["pos_z"])-float(old["pos_z"]))>0.05:break
                    report["movement"]={"before":old,"after":moved,"packets":one["packets"][start_idx:]}
                    report["checks"]["actual_authoritative_movement"]=any(p["type"]=="position_ack" and p["direction"]=="rx" for p in one["packets"][start_idx:]) and any(p["type"]=="input" and p["direction"]=="tx" and (abs(p.get("dx",0))>0.1 or abs(p.get("dz",0))>0.1) for p in one["packets"][start_idx:]) and abs(float(moved["pos_x"])-float(old["pos_x"]))+abs(float(moved["pos_z"])-float(old["pos_z"]))>0.05
                    first=(packet(one,"character_selected") or {}).get("character",{})
                    start_idx=len(one["packets"])
                    if args.watchdog:
                        # Do not force a disconnect. Drop only authoritative
                        # ACK frames for the old WebSocket generation.
                        started=time.monotonic()
                        dropped_before=await status(ctx1,origin)
                        stall=await ctx1.request.post(origin+"/qa/stall_acks");assert stall.ok
                        stall_data=await stall.json()
                        report["checks"]["single_live_socket_stalled"]=stall_data.get("target")==1
                    else:
                        drop=await ctx1.request.post(origin+"/qa/drop");assert drop.ok
                    joined=await wait_pred(a,lambda:any(p["type"]=="character_selected" and (p.get("character") or {}).get("character_id")==first.get("character_id") for p in one["packets"][start_idx:]),args.budget)
                    report["checks"]["same_character_reconnect"]=bool(joined and first.get("character_id"))
                    if args.watchdog:
                        watchdog_db=await status(ctx1,origin)
                        report["watchdog"]={"elapsed_seconds":round(time.monotonic()-started,3),"before":dropped_before["counts"],"after":watchdog_db["counts"]}
                        report["checks"]["ack_blackhole_not_manual_drop"]=watchdog_db["counts"].get("withheldAcks",0)>dropped_before["counts"].get("withheldAcks",0) and watchdog_db["counts"].get("stalledSocketsClosed",0)==dropped_before["counts"].get("stalledSocketsClosed",0)+1 and watchdog_db["counts"]["connections"]==dropped_before["counts"]["connections"]+1
                        report["checks"]["bounded_watchdog_reconnect"]=bool(joined and 4.0<=report["watchdog"]["elapsed_seconds"]<=args.budget)
                        # A new generation must acknowledge a newly sent
                        # input, not merely return character_selected.
                        selected_idx=next((i for i,p in enumerate(one["packets"][start_idx:],start_idx) if p["type"]=="character_selected" and (p.get("character") or {}).get("character_id")==first.get("character_id")),None)
                        ready=bool(selected_idx is not None and await wait_pred(a,lambda:any(p["type"]=="position_ack" and p["direction"]=="rx" and p.get("seq",-1)>=1 for p in one["packets"][selected_idx+1:]),20))
                        report["checks"]["new_generation_ack_restored"]=ready
                        first_account=(packet(one,"welcome") or {}).get("id")
                        report["checks"]["same_realm_account_on_recovery"]=bool(first_account and any(p["type"]=="welcome" and p["id"]==first_account and p.get("realm_mode")==MODE for p in one["packets"][start_idx:]))
                        report["checks"]["watchdog_no_extra_reward_or_legacy"]=watchdog_db["legacySaves"]==dropped_before["legacySaves"] and watchdog_db["receipts"]==dropped_before["receipts"]
                    fresh=next((p["character"] for p in one["packets"][start_idx:] if p["type"]=="character_selected"),{})
                    report["checks"]["durable_position_reconnect"]=bool(fresh and abs(float(fresh["pos_x"])-float(moved["pos_x"]))+abs(float(fresh["pos_z"])-float(moved["pos_z"]))<0.1)
                    one["archive_after_reconnect"]=await archive_digest(a)
                    report["checks"]["archive_unchanged_after_reconnect"]=one["archive_before"]==one["archive_after_reconnect"]
                    report["database"]=await status(ctx1,origin)
                    report["checks"]["no_legacy_save_blobs"]=report["database"]["legacySaves"]==report["database_before"]["legacySaves"]
                    await screenshot(a,out,one["name"]+"_rejoined")
                elif success:
                    lifecycle=None
                    if args.freeze_first:
                        # Simulate a browser freezing its background tab during
                        # the expensive second WASM boot; not a server shortcut.
                        lifecycle=await ctx1.new_cdp_session(a)
                        await lifecycle.send("Page.setWebLifecycleState",{"state":"frozen"})
                    try:
                        b,ctx2,two=await open_client(2)
                    finally:
                        if lifecycle:
                            await lifecycle.send("Page.setWebLifecycleState",{"state":"active"})
                            await lifecycle.detach()
                            await a.wait_for_timeout(1500)
                    success2=await wait_pred(b,lambda:packet(two,"character_selected"),args.budget)
                    print("SECOND_ADMISSION",success2,flush=True)
                    report["checks"]["second_authoritative_selection"]=bool(success2 and packet(two,"welcome",pred=lambda p:p.get("realm_mode")==MODE))
                    report["checks"]["second_signed_persistent_join"]=bool(packet(two,"join","tx",lambda p:p.get("signed") and p.get("realm_mode")==MODE and not p.get("has_guest")))
                    if success2:
                        def seen(entry,other):
                            return any((p.get("player") or {}).get("name")==other or any(x.get("name")==other for x in p.get("players",[])) for p in entry["packets"])
                        await wait_pred(b,lambda:seen(one,two["name"]) and seen(two,one["name"]),15)
                        report["checks"]["two_way_visibility"]=seen(one,two["name"]) and seen(two,one["name"])
                        # Actual UI action against the authored shared Harmony Bell,
                        # not a constructed WS packet. Server should apply one
                        # verified reward receipt for each distinct character.
                        before_bell=await status(ctx2,origin)
                        await wait_pred(b,lambda:all(packet(e,"world_interactable_state") for e in (one,two)),12)
                        await screenshot(a,out,one["name"]+"_before_bell")
                        await screenshot(b,out,two["name"]+"_before_bell")
                        for page in (a,b):
                            await page.bring_to_front();await page.locator("#canvas").focus()
                            await page.keyboard.press("e")
                            await page.wait_for_timeout(900)
                        got_bell=await wait_pred(b,lambda:all(packet(e,"progression_reward",pred=lambda p:p.get("scope")=="verified_character" and p.get("source")=="chimecross_harmony_bell" and not p.get("duplicate")) for e in (one,two)),18)
                        after_bell=await status(ctx2,origin)
                        report["bell"]={"before":before_bell["characters"],"after":after_bell["characters"],"receipt_delta":after_bell["receipts"]-before_bell["receipts"]}
                        report["checks"]["actual_shared_bell_reward"]=bool(got_bell and all(packet(e,"world_interact","tx",lambda p:p.get("target_id")=="chimecross_harmony_bell") for e in (one,two)) and after_bell["receipts"]-before_bell["receipts"]==2)
                        before=await status(ctx2,origin)
                        start_idx=len(two["packets"])
                        other_start_idx=len(one["packets"])
                        await b.bring_to_front();await b.locator("#canvas").focus()
                        await b.keyboard.down("d");await b.wait_for_timeout(1500);await b.keyboard.up("d")
                        old=next(x for x in before["characters"] if x["handle"]==two["name"])
                        after=before
                        for _ in range(30):
                            await b.wait_for_timeout(350);after=await status(ctx2,origin)
                            moved=next(x for x in after["characters"] if x["handle"]==two["name"])
                            if abs(float(moved["pos_x"])-float(old["pos_x"]))+abs(float(moved["pos_z"])-float(old["pos_z"]))>0.05:break
                        report["movement"]={"before":old,"after":moved,"packets":two["packets"][start_idx:],"peer_packets":one["packets"][other_start_idx:]}
                        report["checks"]["actual_authoritative_movement"]=any(p["type"]=="position_ack" and p["direction"]=="rx" for p in two["packets"][start_idx:]) and any(p["type"]=="input" and p["direction"]=="tx" and (abs(p.get("dx",0))>0.1 or abs(p.get("dz",0))>0.1) for p in two["packets"][start_idx:]) and abs(float(moved["pos_x"])-float(old["pos_x"]))+abs(float(moved["pos_z"])-float(old["pos_z"]))>0.05
                        peer_id=(packet(two,"welcome") or {}).get("id")
                        report["checks"]["actual_remote_movement_packet"]=any((p["type"]=="player_move" and p.get("id")==peer_id or p["type"]=="player_moves" and any(x["id"]==peer_id for x in p.get("players",[]))) for p in one["packets"][other_start_idx:])
                        cid=(packet(two,"character_selected") or {}).get("character",{}).get("character_id")
                        start_idx=len(two["packets"]);drop=await ctx2.request.post(origin+"/qa/drop");assert drop.ok
                        rejoined=await wait_pred(b,lambda:any(p["type"]=="character_selected" and (p.get("character") or {}).get("character_id")==cid for p in two["packets"][start_idx:]),args.budget)
                        report["checks"]["same_character_reconnect"]=bool(cid and rejoined)
                        one["archive_after_reconnect"]=await archive_digest(a)
                        report["checks"]["archive_unchanged_after_reconnect"]=one["archive_before"]==one["archive_after_reconnect"]
                        report["database"]=await status(ctx2,origin)
                        report["checks"]["two_accounts_no_legacy_save_blobs"]=len(report["database"]["characters"])==len(report["database_before"]["characters"])+2 and report["database"]["legacySaves"]==report["database_before"]["legacySaves"]
                        await screenshot(b,out,two["name"]+"_rejoined")
                report["checks"]["no_local_save_transfer_packets"]=not any(p["direction"]=="tx" and p["type"] in {"save_get","save_put","save_peek"} for e in report["clients"] for p in e["packets"])
            report["checks"]["no_off_origin_requests"]=not any(e["nonlocal_requests"] for e in report["clients"])
            report["checks"]["no_page_errors"]=not any(e["page_errors"] for e in report["clients"])
            report["checks"]["no_engine_errors"]=not any(e["engine_errors"] for e in report["clients"])
        except Exception as error:
            report["failure"]=f"{type(error).__name__}: {str(error)[:250]}"
        finally:
            for c in contexts:
                try:await c.close()
                except Exception:pass
            for owner in browsers:await owner.close()
    report["passed"]=bool(report["checks"] and all(report["checks"].values()) and "failure" not in report)
    (out/"report.json").write_text(json.dumps(report,indent=2),encoding="utf8")
    print("BR_BROWSER_QA_REPORT",json.dumps({k:v for k,v in report.items() if k not in ("clients","movement")}),flush=True)
    return 0 if report["passed"] else 1

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--web",type=pathlib.Path,required=True);ap.add_argument("--variant",choices=("baseline","candidate"),required=True);ap.add_argument("--out",type=pathlib.Path,required=True);ap.add_argument("--budget",type=int,default=60);ap.add_argument("--tag",default=str(int(time.time()))[-5:]);ap.add_argument("--delay",type=int,default=80);ap.add_argument("--render-scale",type=float,default=0.5,choices=(0.5,1.0));ap.add_argument("--boot-timeout",type=int,default=240);ap.add_argument("--separate-processes",action="store_true");ap.add_argument("--freeze-first",action="store_true");ap.add_argument("--single",action="store_true");ap.add_argument("--watchdog",action="store_true");ap.add_argument("--new-x",type=int,default=320);ap.add_argument("--new-y",type=int);ap.add_argument("--class-x",type=int,default=390);ap.add_argument("--class-y",type=int,default=380)
    args=ap.parse_args()
    if args.new_y is None:args.new_y=378 if args.variant=="candidate" else 334
    if not args.tag.isdigit() or len(args.tag)>5:raise SystemExit("numeric isolated tag only (1-5 digits; avoid phone-like fixture handle)")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1":raise SystemExit("explicit QA opt-in required")
    if args.watchdog and (args.variant!="candidate" or not args.single or os.environ.get("BELLROOT_REALM_WATCHDOG_QA")!="1"):raise SystemExit("watchdog requires dedicated synthetic single-client fixture opt-in")
    host=subprocess.Popen(["node",str(ROOT/"tools/online_test/persistent_realm_browser_host.js"),str(args.web.resolve()),args.variant,str(args.delay)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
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
