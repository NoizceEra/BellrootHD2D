#!/usr/bin/env python3
"""Loopback-only Godot dual-browser party and Sentinel combat acceptance; real exported WASM/PCK and real PG.
No existing user profiles, accounts, secrets, or hosted services. Synthetic
tokens are never retained in evidence; only approved protocol fields.
"""
import argparse, asyncio, hashlib, json, os, pathlib, subprocess, time, urllib.parse
from PIL import Image
from playwright.async_api import async_playwright

ROOT=pathlib.Path(__file__).resolve().parents[2]
MODE="persistent_realm_v1"
VIEWPORT={"width":1280,"height":720}
KINDS={"encounter_state","encounter_hit","encounter_pulse","party_invite_sent","join","welcome","error","account_ready","character_create","character_created","character_select","character_selected","position_ack","player_move","player_moves","player_join","player_leave","nearby_players","movement_input","move","input","save_get","save_put","save_peek","save_state","save_ok","progression_state","cloud_save_loaded","cloud_save_saved","party_state","party_invite","party_accept","party_decline","party_invite_declined","party_leave","party_left","party_deed","loot","reward","encounter_skill","encounter_strike","world_interact","progression_reward","character_inventory","inventory_state","actor_state","party_marker","party_markers","chat_mute","chat_mute_ack","social_state","chat_report","social_action","social_ack","inspect","inspect_result","party_kick","party_promote"}
def scrub(payload, direction):
    try:
        m=json.loads(payload)
        kind=m.get("type")
        if kind not in KINDS:return None
        q={"type":kind,"direction":direction}
        for k in ("code","realm_mode","movement_protocol","name","id","character_id","map","seq","ack_seq","x","z","dx","dz","level","xp","coins","scope","target_id","source","event","duplicate","phase","participant_count","hp","max_hp","revision","damage","remaining_hp","defeated","source_id","source_name","action","slot","receipt_id","invite_id","expires_at","leader","by","target","marker","target_id","muted","handle"):
            v=m.get(k)
            if isinstance(v,(str,int,float,bool)):q[k]=v
        if kind=="progression_reward" and isinstance(m.get("earned"),dict):q["earned"]={k:m["earned"].get(k) for k in ("xp","coins","sentinel_leaf")}
        if kind=="party_state":q["members"]=[{k:x.get(k) for k in ("id","name")} for x in m.get("members",[]) if isinstance(x,dict)]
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
async def run_lifecycle(a,b,ctx1,ctx2,one,two,report,out,origin,args,first_id,second_id):
    """Ordinary UI lifecycle, real 30s anti-spam clock, explicit leave and rejoin.
    No synthesized application protocol messages or injected game state.
    """
    def latest(entry, start, kind, direction="rx", pred=lambda _:True):
        return next((p for p in entry["packets"][start:] if p["type"]==kind and p["direction"]==direction and pred(p)),None)
    async def chat(page, text):
        await page.bring_to_front();await page.locator("#canvas").focus()
        await page.keyboard.press("Enter");await page.wait_for_timeout(450)
        await page.keyboard.type(text,delay=50);await page.keyboard.press("Enter")
        # The chat LineEdit intentionally retains focus after a nonempty
        # submission. Escape releases it, not the world pause menu.
        await page.wait_for_timeout(300);await page.keyboard.press("Escape")
    async def invite():
        ai,bi=len(one["packets"]),len(two["packets"])
        await chat(a,"/invite "+two["name"])
        ok=await wait_pred(b,lambda:latest(two,bi,"party_invite") and latest(one,ai,"party_invite","tx"),12)
        assert ok,"ordinary invite not delivered"
        return ai,bi,latest(two,bi,"party_invite")
    d0=await status(ctx1,origin)
    report["lifecycle_before"]=d0
    report["verify_revoke"]=bool(args.verify_revoke)
    if args.verify_revoke:
        ia,ib,stale=await invite()
        # Even without an already formed party, /leave cancels the inviter's
        # outgoing intent. Receiver still has an old invite UI; an ordinary
        # pointer Accept must receive the server refusal, never enroll A.
        cancel_index=len(one["packets"])
        await chat(a,"/leave")
        assert await wait_pred(a,lambda:latest(one,cancel_index,"party_leave","tx"),5)
        await a.wait_for_timeout(900)
        await b.bring_to_front();await b.mouse.click(578,140,delay=350)
        blocked=await wait_pred(b,lambda:latest(two,ib,"party_accept","tx",lambda q:q.get("invite_id")==stale.get("invite_id")) and latest(two,ib,"error",pred=lambda q:q.get("code")=="invalid_party_invite"),10)
        report["checks"]["explicit_cancel_refuses_stale_accept"]=bool(blocked and not any(latest(e,j,"party_state",pred=lambda q:len(q.get("members",[]))>1) for e,j in ((one,ia),(two,ib))))
        assert report["checks"]["explicit_cancel_refuses_stale_accept"],"stale accept after explicit inviter cancel was not refused"
        await screenshot(b,out,"stale_accept_refused")
        await a.wait_for_timeout(3200)
    ai,bi,first=await invite()
    await b.bring_to_front();await b.wait_for_timeout(350)
    await screenshot(b,out,"first_invite")
    # Slash /decline is a supported player command. The original implementation
    # leaves the popup visible even though the pending id was consumed. Capture
    # screen evidence of the stale overlay; then click its Decline button once
    # to prove no duplicate network action and to clear the obsolete dialog.
    await chat(b,"/decline")
    ok=await wait_pred(a,lambda:latest(two,bi,"party_decline","tx") and latest(one,ai,"party_invite_declined"),10)
    assert ok,"ordinary /decline not observed"
    declined=latest(two,bi,"party_decline","tx")
    report["checks"]["matching_slash_decline"]=declined.get("invite_id")==first.get("invite_id")
    report["checks"]["no_party_after_decline"]=not any(latest(e,j,"party_state",pred=lambda q:len(q.get("members",[]))>1) for e,j in ((one,ai),(two,bi)))
    await b.wait_for_timeout(500)
    await screenshot(b,out,"after_slash_decline")
    before_click=len(two["packets"])
    await b.mouse.click(704,140,delay=250);await b.wait_for_timeout(700)
    await screenshot(b,out,"after_old_popup_click")
    report["checks"]["old_popup_cannot_repeat_decline"]=not latest(two,before_click,"party_decline","tx")
    print("DECLINE_CONFIRMED",report["checks"]["matching_slash_decline"],flush=True)
    # Attempt once during the legitimate decline rest period. No client-side
    # packet, server clock or cooldown is altered.
    await a.wait_for_timeout(3200)
    n1,n2=len(one["packets"]),len(two["packets"])
    await chat(a,"/invite "+two["name"])
    blocked=await wait_pred(a,lambda:latest(one,n1,"error",pred=lambda q:q.get("code")=="party_invite_cooldown"),8)
    report["checks"]["decline_cooldown_enforced"]=bool(blocked and latest(one,n1,"party_invite","tx") and not latest(two,n2,"party_invite"))
    assert report["checks"]["decline_cooldown_enforced"]
    remaining=declined["time_ms"]+32000-round(time.monotonic()*1000)
    if remaining>0:await a.wait_for_timeout(remaining)
    ai,bi,second=await invite()
    report["checks"]["fresh_invite_after_rest"]=second.get("invite_id")!=first.get("invite_id") and second["time_ms"]-declined["time_ms"]>=30000
    # Actual pointer Accept, never the slash fallback.
    await b.bring_to_front();await b.wait_for_timeout(700)
    await b.mouse.click(578,140,delay=400)
    formed=await wait_pred(a,lambda:all(latest(e,j,"party_state",pred=lambda q:len(q.get("members",[]))==2) for e,j in ((one,ai),(two,bi))),15)
    accept=latest(two,bi,"party_accept","tx")
    party_a=latest(one,ai,"party_state",pred=lambda q:len(q.get("members",[]))==2)
    party_b=latest(two,bi,"party_state",pred=lambda q:len(q.get("members",[]))==2)
    report["checks"]["fresh_pointer_accept"]=bool(formed and accept and accept.get("invite_id")==second.get("invite_id") and accept["time_ms"]-second["time_ms"]<30000 and party_a["id"]==party_b["id"])
    assert report["checks"]["fresh_pointer_accept"]
    await screenshot(b,out,"party_formed")
    # Real nonleader roster's Leave Party button from exact 1280x720 layout.
    # Previous rendered screenshot established its centre at CSS (105,190).
    la,lb=len(one["packets"]),len(two["packets"])
    await b.bring_to_front();await b.mouse.click(105,190,delay=350)
    left=await wait_pred(b,lambda:latest(two,lb,"party_leave","tx") and latest(two,lb,"party_left"),12)
    report["checks"]["pointer_leave_ack"]=bool(left)
    assert left,"actual roster Leave Party button did not emit"
    changed=await wait_pred(a,lambda:latest(one,la,"party_state",pred=lambda q:len(q.get("members",[]))==1) or latest(one,la,"party_left"),10)
    report["checks"]["other_roster_after_leave"]=bool(changed and not latest(one,la,"party_state",pred=lambda q:any(m.get("name")==two["name"] for m in q.get("members",[]))))
    await screenshot(a,out,"remaining_leader");await screenshot(b,out,"after_leave")
    # Force ordinary socket failure in fixture as used by existing reconnect
    # QA; game uses its usual reselect path, no injected party messages.
    ma,mb=len(one["packets"]),len(two["packets"])
    before_rejoin=await status(ctx1,origin)
    dropped=await ctx1.request.post(origin+"/qa/drop");assert dropped.ok
    rejoined=await wait_pred(b,lambda:all(latest(e,j,"character_selected",pred=lambda q:(q.get("character") or {}).get("character_id")==cid) for e,j,cid in ((one,ma,first_id),(two,mb,second_id))),args.budget)
    report["checks"]["same_characters_after_explicit_leave"]=bool(rejoined)
    assert rejoined
    await b.wait_for_timeout(2400)
    report["checks"]["no_held_party_restored_after_explicit_leave"]=not latest(two,mb,"party_state",pred=lambda q:len(q.get("members",[]))>0)
    final=await status(ctx2,origin);report["database"]=final
    report["checks"]["no_rewards_or_progression_mutation"]=final["inventory"]==d0["inventory"] and final["quests"]==d0["quests"] and final["rewardReceipts"]==d0["rewardReceipts"] and final["legacySaves"]==d0["legacySaves"] and final["receipts"]==d0["receipts"] and [(x["character_id"],x["xp"],x["coins"]) for x in final["characters"]]==[(x["character_id"],x["xp"],x["coins"]) for x in d0["characters"]]
    one["archive_after_rejoin"]=await archive_digest(a)
    report["checks"]["archive_unchanged_after_reconnect"]=one["archive_before"]==one["archive_after_rejoin"]
    await screenshot(b,out,"after_rejoin")
    print("LIFECYCLE_COMPLETE",report["checks"],flush=True)

async def run(args,origin):
    out=args.out;out.mkdir(parents=True,exist_ok=False)
    report={"artifact_release":json.loads((args.web/"release.json").read_bytes()),"artifact_boot_sha256":hashlib.sha256((args.web/"index.pck").read_bytes()).hexdigest(),"artifact_wasm_sha256":hashlib.sha256((args.web/"index.wasm").read_bytes()).hexdigest(),"server_source_commit":subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip(),"variant":args.variant,"origin":origin,"delay_per_direction_ms":args.delay,"physical_device":False,"render_scale":args.render_scale,"separate_processes":args.separate_processes,"freeze_first":args.freeze_first,"single_client_only":args.single,"renderer":args.renderer,"fixture_slot":os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT","one"),"clients":[],"checks":{}}
    async with async_playwright() as pw:
        exe=pathlib.Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe")
        renderer_args=["--use-angle=d3d11","--enable-webgl"] if args.renderer=="d3d11" else ["--enable-unsafe-swiftshader","--use-angle=swiftshader"]
        kwargs={"headless":True,"args":renderer_args+["--disable-extensions","--no-first-run","--disable-renderer-backgrounding","--disable-background-timer-throttling","--disable-backgrounding-occluded-windows"]}
        # Test-only explicit executable for pinned isolated Linux Chromium.
        # Do not implicitly discover or launch a user's native browser profile.
        pinned=os.environ.get("BELLROOT_QA_CHROMIUM","")
        if pinned:
            assert os.environ.get("BELLROOT_PERSISTENT_REALM_QA")=="1" and os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")=="1"
            exact=pathlib.Path(pinned)
            assert exact.is_absolute() and exact.is_file() and os.access(exact,os.X_OK),"QA Chromium must be an explicit executable"
            kwargs["executable_path"]=str(exact)
        elif exe.exists():kwargs["executable_path"]=str(exe)
        browser=await pw.chromium.launch(**kwargs)
        browsers=[browser]
        contexts=[]
        try:
            async def open_client(i):
                name="BR25QA"+args.tag+str(i)
                owner=browser
                if i>1 and args.separate_processes:
                    owner=await pw.chromium.launch(**kwargs);browsers.append(owner)
                ctx=await owner.new_context(viewport=VIEWPORT,device_scale_factor=args.render_scale,has_touch=True)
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
                        if len(entry["packets"])<18000:entry["packets"].append(p)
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
                await page.mouse.click(880 if i==1 else 390,args.class_y,delay=400)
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
                    before_move=await status(ctx1,origin)
                    first=(packet(one,"character_selected") or {}).get("character",{})
                    await a.bring_to_front();await a.locator("#canvas").focus()
                    idx=len(one["packets"])
                    # Approach with ordinary keyboard inputs; the starter
                    # Sentinel pulses to radius 2.8, strikes to 4.5. Aim
                    # for a safe annulus, confirmed by server ACKs.
                    await a.keyboard.down("d");await a.wait_for_timeout(450);await a.keyboard.up("d")
                    await a.wait_for_timeout(900)
                    def recent_ack():
                        return next((p for p in reversed(one["packets"][idx:]) if p["type"]=="position_ack" and isinstance(p.get("x"),(int,float)) and isinstance(p.get("z"),(int,float))),None)
                    for _ in range(12):
                        pos=recent_ack()
                        if not pos:
                            await a.wait_for_timeout(250);continue
                        dist=((pos["x"]-5)**2+(pos["z"]-4)**2)**.5
                        if 3.3<=dist<=4.1:break
                        key="d" if pos["x"]<1.6 else "a"
                        await a.keyboard.down(key);await a.wait_for_timeout(160);await a.keyboard.up(key)
                        await a.wait_for_timeout(500)
                    report["checks"]["actual_keyboard_move"]=any(p["type"]=="input" and p["direction"]=="tx" and abs(p.get("dx",0))>0.1 for p in one["packets"][idx:])
                    assert report["checks"]["actual_keyboard_move"]
                    finalpos=recent_ack();report["combat_position"]=finalpos
                    distance=((finalpos["x"]-5)**2+(finalpos["z"]-4)**2)**.5 if finalpos else 999
                    print("COMBAT_DISTANCE",distance,finalpos,flush=True)
                    report["checks"]["actual_authoritative_in_range"]=bool(3.3<=distance<=4.1)
                    assert report["checks"]["actual_authoritative_in_range"],"actual movement did not reach safe strike annulus"
                    await screenshot(a,out,"single_in_range")
                    # Prior actual rendered screenshots establish the
                    # Challenge button on this exact viewport.
                    coords=[660,190]
                    await a.wait_for_timeout(950)
                    report["strike_button"]=coords
                    before=await status(ctx1,origin);report["before_combat"]=before
                    mark=len(one["packets"])
                    for i in range(35):
                        if any(p["type"]=="encounter_hit" and p.get("defeated") for p in one["packets"][mark:]):break
                        await a.mouse.click(*coords)
                        await a.wait_for_timeout(1700)
                        if i in (1,5,9):await screenshot(a,out,f"single_fight_{i}")
                    defeated=await wait_pred(a,lambda:any(p["type"]=="encounter_hit" and p.get("defeated") for p in one["packets"][mark:]),12)
                    report["checks"]["actual_sentinel_defeated"]=bool(defeated)
                    hits=[p for p in one["packets"][mark:] if p["type"]=="encounter_hit" and p["direction"]=="rx" and p.get("id")=="grove_sentinel"]
                    report["checks"]["ui_strikes_and_authoritative_hps"]=bool(hits and sum(p.get("damage",0) for p in hits)==180 and {p.get("source_name") for p in hits}=={one["name"]} and any(p["type"]=="encounter_strike" and p["direction"]=="tx" for p in one["packets"][mark:]))
                    reward=await wait_pred(a,lambda:packet(one,"progression_reward",pred=lambda p:p.get("scope")=="verified_character" and p.get("source")=="grove_sentinel" and p.get("earned")=={"xp":30,"coins":6,"sentinel_leaf":1} and not p.get("duplicate")),20)
                    after=await status(ctx1,origin);report["after_combat"]=after
                    report["checks"]["one_exact_reward"]=bool(reward and after["receipts"]-before["receipts"]==1 and int(after["characters"][0]["xp"])-int(before["characters"][0]["xp"])==30 and int(after["characters"][0]["coins"])-int(before["characters"][0]["coins"])==6)
                    report["checks"]["exact_inventory_quest"]=any(x["handle"]==one["name"] and x["item_id"]=="sentinel_leaf" and int(x["quantity"])==1 for x in after["inventory"]) and any(x["handle"]==one["name"] and x["quest_id"]=="grove_vigil" and int(x["stage"])==1 for x in after["quests"])
                    await screenshot(a,out,"single_reward")
                    await a.mouse.click(*coords);await a.wait_for_timeout(1000)
                    rested=await status(ctx1,origin);report["checks"]["resting_no_extra_receipt"]=rested["receipts"]==after["receipts"]
                    mark=len(one["packets"])
                    drop=await ctx1.request.post(origin+"/qa/drop");assert drop.ok
                    joined=await wait_pred(a,lambda:any(p["type"]=="character_selected" and (p.get("character") or {}).get("character_id")==first.get("character_id") for p in one["packets"][mark:]),args.budget)
                    report["checks"]["same_character_rejoin"]=bool(joined and first.get("character_id"))
                    final=await status(ctx1,origin);report["database"]=final
                    report["checks"]["durable_reward_ledger"]=final["inventory"]==after["inventory"] and final["quests"]==after["quests"] and final["rewardReceipts"]==after["rewardReceipts"] and [(x["character_id"],x["xp"],x["coins"]) for x in final["characters"]]==[(x["character_id"],x["xp"],x["coins"]) for x in after["characters"]]
                    one["archive_after_rejoin"]=await archive_digest(a)
                    report["checks"]["archive_unchanged_after_reconnect"]=one["archive_before"]==one["archive_after_rejoin"]
                    report["checks"]["no_legacy_blobs"]=final["legacySaves"]==report["database_before"]["legacySaves"]
                    await screenshot(a,out,"single_rejoined")
                elif success:
                    first_id=(packet(one,"character_selected") or {}).get("character",{}).get("character_id")
                    lifecycle=await ctx1.new_cdp_session(a)
                    await lifecycle.send("Page.setWebLifecycleState",{"state":"frozen"})
                    before_resume=len(one["packets"])
                    try:
                        b,ctx2,two=await open_client(2)
                    finally:
                        await lifecycle.send("Page.setWebLifecycleState",{"state":"active"})
                        await lifecycle.detach()
                    success2=await wait_pred(b,lambda:packet(two,"character_selected"),args.budget)
                    # A frozen browser may resume before the client clock's
                    # timeout: accept either same-character reselection or the
                    # original socket with actual new advancing authoritative ACK.
                    first_ackmax=max((p.get("seq",-1) for p in one["packets"][:before_resume] if p["type"]=="position_ack"),default=-1)
                    def resumed():
                        recent=one["packets"][before_resume:]
                        if any(p["type"]=="character_selected" and (p.get("character") or {}).get("character_id")==first_id for p in recent):
                            return any(p["type"]=="position_ack" and p.get("seq",-1)>=1 for p in recent)
                        return not any(p["type"]=="join" for p in recent) and any(p["type"]=="position_ack" and p.get("seq",-1)>first_ackmax for p in recent)
                    first_live=await wait_pred(a,resumed,args.budget)
                    second_id=(packet(two,"character_selected") or {}).get("character",{}).get("character_id")
                    resumed_db=await status(ctx1,origin)
                    report["resumed_database"]=resumed_db
                    report["checks"]["both_signed_bound_live"]=bool(success2 and first_live and first_id and second_id and first_id!=second_id and packet(two,"join","tx",lambda p:p.get("signed") and p.get("realm_mode")==MODE and not p.get("has_guest")) and {p["character_id"] for p in resumed_db["characters"]}=={first_id,second_id})
                    print("TWO_CLIENTS",report["checks"]["both_signed_bound_live"],flush=True)
                    assert report["checks"]["both_signed_bound_live"]
                    # Observe fresh peer state (not stale pre-freeze events).
                    def seen(entry,other,start=0):
                        return any((p.get("player") or {}).get("name")==other or any(x.get("name")==other for x in p.get("players",[])) for p in entry["packets"][start:])
                    ready=await wait_pred(a,lambda:seen(one,two["name"],before_resume) and seen(two,one["name"]),30)
                    report["checks"]["two_way_visibility"]=bool(ready)
                    assert ready,"both peers not visible"
                    if args.lifecycle:
                        await run_lifecycle(a,b,ctx1,ctx2,one,two,report,out,origin,args,first_id,second_id)
                    else:
                        # Render observations from the prior actual DPR .5 pilot.
                        # Use a held pointer input and bounded retries to avoid
                        # losing a tap between software-rendered game frames.
                        await a.bring_to_front();await a.locator("#canvas").focus()
                        await a.wait_for_timeout(850)
                        await screenshot(a,out,"pre_invite_a");await screenshot(b,out,"pre_invite_b")
                        # Both newly selected characters spawn at same location;
                        # actual click on nearby player's body opens the menu.
                        # Try chat command first (ordinary player keyboard input),
                        # then context-menu coordinates if no packet observed.
                        invite_start=len(one["packets"])
                        await a.keyboard.press("Enter");await a.wait_for_timeout(500)
                        await a.keyboard.type("/invite "+two["name"],delay=75)
                        await a.keyboard.press("Enter");await a.wait_for_timeout(700)
                        report["invite_via_chat"]=bool(packet(one,"party_invite","tx"))
                        if not report["invite_via_chat"]:
                            await a.keyboard.press("Escape")
                            for x,y in ((640,386),(640,370),(640,408),(625,386),(660,386)):
                                await a.mouse.click(x,y,delay=350);await a.wait_for_timeout(600)
                                await screenshot(a,out,f"invite_menu_{x}_{y}")
                                await a.mouse.click(x+94,86,delay=350)
                                if await wait_pred(b,lambda:packet(two,"party_invite"),3):break
                        invite=await wait_pred(b,lambda:packet(two,"party_invite"),10)
                        report["checks"]["actual_invite"]=bool(invite and packet(one,"party_invite","tx"))
                        if not report["checks"]["actual_invite"]:await screenshot(a,out,"invite_failure_a");await screenshot(b,out,"invite_failure_b")
                        assert report["checks"]["actual_invite"],"actual nearby invite not delivered"
                        received=packet(two,"party_invite")
                        # Do not block awaiting screenshot or human analysis inside
                        # the invitation's 30 second validity window. Popup's
                        # exact Accept target is stable on this authored viewport.
                        await b.bring_to_front();await b.wait_for_timeout(700)
                        for _ in range(3):
                            await b.mouse.click(578,140,delay=400)
                            if await wait_pred(b,lambda:packet(two,"party_accept","tx"),2):break
                        if not packet(two,"party_accept","tx"):
                            # Independent, supported keyboard equivalent. If this
                            # succeeds, the popup is not considered verified.
                            await b.keyboard.press("Enter");await b.wait_for_timeout(600)
                            await b.keyboard.type("/accept",delay=100);await b.keyboard.press("Enter")
                            report["accept_via_keyboard_fallback"]=True
                        else:report["accept_via_keyboard_fallback"]=False
                        formed=await wait_pred(a,lambda:all(packet(e,"party_state",pred=lambda p:len(p.get("members",[]))==2) for e in (one,two)),20)
                        sent=packet(two,"party_accept","tx")
                        report["accept_elapsed_ms"]=sent["time_ms"]-received["time_ms"] if sent else None
                        report["checks"]["actual_party_formed"]=bool(formed and sent and sent.get("invite_id")==received.get("invite_id") and report["accept_elapsed_ms"]<30000)
                        print("PARTY_FORMED",report["checks"]["actual_party_formed"],report["accept_elapsed_ms"],flush=True)
                        await screenshot(a,out,"party_a");await screenshot(b,out,"party_b")
                        assert report["checks"]["actual_party_formed"],"party formation not observed"
                        # The slash command leaves Godot's LineEdit focused. The
                        # game intentionally suppresses movement while typing.
                        # Use the ordinary Escape gesture only on the inviter
                        # who actually typed the invite; don't inject focus state.
                        if report["invite_via_chat"]:
                            await a.bring_to_front();await a.keyboard.press("Escape");await a.wait_for_timeout(450)
                            report["inviter_escape_after_chat"]=True
                            await screenshot(a,out,"inviter_after_escape")
                        if report["accept_via_keyboard_fallback"]:
                            await b.bring_to_front();await b.keyboard.press("Escape");await b.wait_for_timeout(450)
                            await screenshot(b,out,"acceptor_after_escape")
                        # Actual roster row opens the exact named peer menu.
                        await a.bring_to_front();await a.wait_for_timeout(600)
                        await a.mouse.click(82,160,delay=250);await a.wait_for_timeout(500)
                        await screenshot(a,out,"peer_menu_open")
                        # At compact internal viewport the old menu overflows to
                        # the bottom. Resize while open, then scroll or Close.
                        await a.set_viewport_size({"width":640,"height":360});await a.wait_for_timeout(900)
                        await screenshot(a,out,"compact_menu")
                        if args.menu_baseline:
                            await a.mouse.move(90,170);await a.mouse.wheel(0,1600);await a.wait_for_timeout(650)
                            await screenshot(a,out,"compact_scroll")
                            report["checks"]["baseline_menu_capture"]=True
                        else:
                            # Ordinary touch scroll inside the bounded action list. CDP
                            # supplies actual browser gestures, never game data/packets.
                            oldtouch=len(one["packets"])
                            cdp=await ctx1.new_cdp_session(a)
                            for _ in range(3):
                                await cdp.send("Input.dispatchTouchEvent",{"type":"touchStart","touchPoints":[{"x":160,"y":232,"id":0}]})
                                for y in range(222,119,-12):
                                    await cdp.send("Input.dispatchTouchEvent",{"type":"touchMove","touchPoints":[{"x":160,"y":y,"id":0}]})
                                    await a.wait_for_timeout(18)
                                await cdp.send("Input.dispatchTouchEvent",{"type":"touchEnd","touchPoints":[]})
                                await a.wait_for_timeout(250)
                            await cdp.detach()
                            await screenshot(a,out,"compact_touch_scroll")
                            # Fixed touch page controls cover engines/browsers
                            # that do not scroll the list via native drag.
                            await a.touchscreen.tap(201,260);await a.wait_for_timeout(450)
                            await screenshot(a,out,"compact_touch_page")
                            await a.touchscreen.tap(201,260);await a.wait_for_timeout(300)
                            report["checks"]["touch_scroll_no_world_movement"]=not any(p["direction"]=="tx" and p["type"]=="input" and (abs(p.get("dx",0))>.1 or abs(p.get("dz",0))>.1) for p in one["packets"][oldtouch:])
                            report["checks"]["touch_scroll_no_combat_or_moderation"]=not any(p["direction"]=="tx" and p["type"] in {"encounter_strike","encounter_skill","party_kick","party_promote","party_marker","chat_report","social_action","chat_mute"} for p in one["packets"][oldtouch:])
                            # Confirm independent mouse wheel path too.
                            await a.mouse.move(160,180)
                            for _ in range(6):
                                await a.mouse.wheel(0,480);await a.wait_for_timeout(80)
                            await a.wait_for_timeout(650)
                            await screenshot(a,out,"compact_scroll")
                            # Safety picker remains reachable after scrolling.
                            if args.safety_x is not None:
                                old=len(one["packets"])
                                await a.touchscreen.tap(args.safety_x,args.safety_y);await a.wait_for_timeout(550)
                                await screenshot(a,out,"safety_picker")
                                # Opening the picker never sends an action.
                                report["checks"]["safety_open_no_action"]=not any(p["direction"]=="tx" and p["type"] in {"social_action","chat_mute","chat_report","party_kick","party_promote","party_marker"} for p in one["packets"][old:])
                                if args.mute_x is not None:
                                    await a.touchscreen.tap(args.mute_x,args.mute_y)
                                    mute=await wait_pred(a,lambda:any(p["direction"]=="tx" and ((p["type"]=="social_action" and p.get("action")=="mute" and p.get("handle")==two["name"]) or (p["type"]=="chat_mute" and p.get("muted") is True and p.get("target_id")==packet(two,"welcome").get("id"))) for p in one["packets"][old:]),8)
                                    report["checks"]["exact_peer_mute_action"]=bool(mute)
                                    await screenshot(a,out,"mute_result")
                            # Actual candidate button positions selected from
                            # compact screenshot using standard pointer input.
                            if args.mute_x is not None:
                                await screenshot(a,out,"menu_closed")
                            elif args.close_x is not None:
                                await a.mouse.click(args.close_x,args.close_y,delay=200);await a.wait_for_timeout(600)
                                await screenshot(a,out,"menu_closed")
                            else:
                                await a.keyboard.press("Escape");await a.wait_for_timeout(600)
                                await screenshot(a,out,"menu_closed")
                            await a.set_viewport_size({"width":1280,"height":720});await a.wait_for_timeout(650)
                            await a.mouse.click(82,160,delay=250);await a.wait_for_timeout(450)
                            await screenshot(a,out,"menu_reopened")
                            if args.close_x is not None and args.mute_x is not None:
                                closed_before=len(one["packets"])
                                await a.mouse.click(args.close_x,args.close_y,delay=200);await a.wait_for_timeout(450)
                                await screenshot(a,out,"fixed_close_after_reopen")
                                report["checks"]["close_no_action"]=not any(p["direction"]=="tx" and p["type"] in {"social_action","chat_mute","chat_report","party_kick","party_promote","party_marker"} for p in one["packets"][closed_before:])
                                await a.mouse.click(82,160,delay=250);await a.wait_for_timeout(450)
                            await a.keyboard.press("Escape")
                            await a.wait_for_timeout(450)
                            await screenshot(a,out,"escape_closed")
                            report["checks"]["bounded_peer_menu_pictures"]=all((out/(f+".png")).is_file() for f in ("peer_menu_open","compact_menu","compact_scroll","menu_closed","menu_reopened"))
                        before=await status(ctx1,origin)
                        report["before_drop"]=before
                        report["checks"]["menu_does_not_move_character"]=all(abs(float(x["pos_x"])-.6)<.15 and abs(float(x["pos_z"])-1.8)<.15 for x in before["characters"])
                        # After the explicit close, ordinary movement must work
                        # again. Remain in the starter area and verify durable ACK.
                        if not args.menu_baseline:
                            move_mark=len(one["packets"])
                            await a.bring_to_front();await a.locator("#canvas").focus()
                            await a.keyboard.down("d");await a.wait_for_timeout(250);await a.keyboard.up("d")
                            moved=await wait_pred(a,lambda:any(p["type"]=="position_ack" and p["direction"]=="rx" and p.get("x",0)>.8 for p in one["packets"][move_mark:]),6)
                            report["checks"]["movement_restored_after_close"]=bool(moved)
                            await a.wait_for_timeout(900)
                            checkpoint=next((p for p in reversed(one["packets"][move_mark:]) if p["type"]=="position_ack" and p["direction"]=="rx" and "x" in p),None)
                            report["movement_checkpoint"]=checkpoint
                        a_mark=len(one["packets"]);b_mark=len(two["packets"])
                        await ctx1.request.post(origin+"/qa/drop")
                        same=await wait_pred(a,lambda:any(p["type"]=="character_selected" and p.get("character",{}).get("character_id")==first_id for p in one["packets"][a_mark:]),60)
                        report["checks"]["same_character_rejoin"]=bool(same)
                        final=await status(ctx1,origin);report["database"]=final
                        if not args.menu_baseline:
                            after=next((x for x in final["characters"] if x["character_id"]==first_id),None)
                            cp=report.get("movement_checkpoint")
                            report["checks"]["rejoined_position_durable"]=bool(after and cp and abs(after["pos_x"]-cp["x"])<.15 and abs(after["pos_z"]-cp["z"])<.15)
                        report["checks"]["no_reward_or_legacy"]=final["receipts"]==before["receipts"]==0 and final["inventory"]==before["inventory"] and final["legacySaves"]==before["legacySaves"]
                        one["archive_after_rejoin"]=await archive_digest(a)
                        report["checks"]["archive_unchanged_after_rejoin"]=one["archive_before"]==one["archive_after_rejoin"]
                report["checks"]["no_local_save_transfer_packets"]=not any(p["direction"]=="tx" and p["type"] in {"save_get","save_put","save_peek"} for e in report["clients"] for p in e["packets"])
            report["checks"]["no_off_origin_requests"]=not any(e["nonlocal_requests"] for e in report["clients"])
            report["checks"]["no_http_errors"]=not any(e["http_errors"] for e in report["clients"])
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
    print("BR_MENU_QA_REPORT",json.dumps({k:v for k,v in report.items() if k not in ("clients","movement")}),flush=True)
    return 0 if report["passed"] else 1

def main():
    ap=argparse.ArgumentParser();ap.add_argument("--web",type=pathlib.Path,required=True);ap.add_argument("--variant",choices=("baseline","candidate"),required=True);ap.add_argument("--out",type=pathlib.Path,required=True);ap.add_argument("--budget",type=int,default=60);ap.add_argument("--tag",default=str(int(time.time()))[-5:]);ap.add_argument("--delay",type=int,default=80);ap.add_argument("--render-scale",type=float,default=0.5,choices=(0.25,0.5,1.0));ap.add_argument("--boot-timeout",type=int,default=240);ap.add_argument("--separate-processes",action="store_true");ap.add_argument("--freeze-first",action="store_true");ap.add_argument("--single",action="store_true");ap.add_argument("--watchdog",action="store_true");ap.add_argument("--new-x",type=int,default=320);ap.add_argument("--new-y",type=int);ap.add_argument("--class-x",type=int,default=390);ap.add_argument("--class-y",type=int,default=380)
    ap.add_argument("--renderer",choices=("swiftshader","d3d11"),default="swiftshader")
    ap.add_argument("--inspect-buttons",action="store_true")
    ap.add_argument("--lifecycle",action="store_true")
    ap.add_argument("--verify-revoke",action="store_true")
    ap.add_argument("--menu-baseline",action="store_true");ap.add_argument("--close-x",type=int);ap.add_argument("--close-y",type=int);ap.add_argument("--safety-x",type=int);ap.add_argument("--safety-y",type=int);ap.add_argument("--mute-x",type=int);ap.add_argument("--mute-y",type=int)
    args=ap.parse_args()
    if args.verify_revoke and not args.lifecycle:raise SystemExit("revoke verification requires lifecycle mode")
    if args.new_y is None:args.new_y=378 if args.variant=="candidate" else 334
    if not args.tag.isdigit() or len(args.tag)>5:raise SystemExit("numeric isolated tag only (1-5 digits; avoid phone-like fixture handle)")
    if os.environ.get("BELLROOT_PERSISTENT_REALM_QA")!="1":raise SystemExit("explicit QA opt-in required")
    if os.environ.get("BELLROOT_REALM_PARTYBROWSER_SLOT") not in {"twentyseven","twentyeight","twentynine","thirty","thirtyone","thirtytwo","thirtythree","thirtyfour"}:raise SystemExit("dedicated Wave25 slot required")
    if args.variant!="candidate" or args.watchdog or args.single or (not args.separate_processes or not args.freeze_first) or os.environ.get("BELLROOT_REALM_BROWSERCOMBAT_QA")!="1":raise SystemExit("dedicated browser combat only")
    if args.watchdog and (args.variant!="candidate" or not args.single or os.environ.get("BELLROOT_REALM_WATCHDOG_QA")!="1"):raise SystemExit("watchdog requires dedicated synthetic single-client fixture opt-in")
    host=subprocess.Popen(["node",str(ROOT/"tools/online_test/persistent_realm_partybrowser_host.js"),str(args.web.resolve()),args.variant,str(args.delay)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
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
