#!/usr/bin/env python3
"""Screenshot-guided real-browser desktop acceptance, loopback only.

Uses actual mouse/keyboard and read-only IndexedDB. No game-state injection.
Optional manual coordinate handoff is restricted to the named checkpoints and
expires after 90s. Keep the local browser origin and profile across restarts.
"""
import argparse, base64, functools, hashlib, http.server, json, math, tempfile, threading, time
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright
from m25_browser_smoke import QuietHandler, DEFAULT_WEB

READ_SAVE = """async () => {
 for(const db of (await indexedDB.databases()).filter(d=>d.name.includes('/userfs'))) {
  const conn=await new Promise((resolve,reject)=>{const r=indexedDB.open(db.name);r.onsuccess=()=>resolve(r.result);r.onerror=()=>reject(r.error)});
  try {
   if(!conn.objectStoreNames.contains('FILE_DATA'))continue;
   const tx=conn.transaction('FILE_DATA','readonly'),store=tx.objectStore('FILE_DATA');
   const found=await new Promise((resolve,reject)=>{const r=store.openCursor();r.onerror=()=>reject(r.error);r.onsuccess=()=>{const c=r.result;if(!c)return resolve(null);if(String(c.key).endsWith('/save.json'))return resolve(c.value);c.continue()}});
   if(found?.contents)return JSON.parse(new TextDecoder().decode(found.contents));
  } finally {conn.close()}
 }
 return null;
}"""

def main():
 parser=argparse.ArgumentParser(description=__doc__)
 parser.add_argument('--web',type=Path,default=DEFAULT_WEB)
 parser.add_argument('--out',type=Path,required=True)
 parser.add_argument('--guided',action='store_true',help='Read explicit click coordinates from checkpoint files beside screenshots')
 parser.add_argument('--hero',nargs=2,type=float,default=[326,84])
 parser.add_argument('--save',nargs=2,type=float,default=[640,380])
 parser.add_argument('--performance',action='store_true')
 parser.add_argument('--render-scale',type=float,default=1.0,choices=[0.5,1.0])
 args=parser.parse_args()
 args.out.mkdir(parents=True,exist_ok=True)
 results={"viewport":"1280x720","checks":[],"errors":[],"blocked":[],"render_scale":args.render_scale,"source":json.loads((args.web/"release.json").read_text())["commit"]}
 httpd=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(QuietHandler,directory=str(args.web)))
 threading.Thread(target=httpd.serve_forever,daemon=True).start()
 url=f"http://127.0.0.1:{httpd.server_port}/index.html?qa=solo"
 origin=urlsplit(url).netloc
 try:
  with tempfile.TemporaryDirectory(prefix="bellroot-browser-journey-") as profile,sync_playwright() as pw:
   context=None
   page=None
   def shot(name):
    png=context.new_cdp_session(page).send("Page.captureScreenshot",{"format":"png","captureBeyondViewport":False})
    path=args.out/(name+".png")
    path.write_bytes(base64.b64decode(png["data"]))
    return hashlib.sha256(path.read_bytes()).hexdigest()
   def launch():
    nonlocal context,page
    context=pw.chromium.launch_persistent_context(profile,executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True,viewport={"width":1280,"height":720},device_scale_factor=args.render_scale,args=["--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-extensions","--no-first-run"])
    def route(r):
     if urlsplit(r.request.url).netloc==origin:r.continue_()
     else:results["blocked"].append(urlsplit(r.request.url).hostname);r.abort()
    context.route("**/*",route)
    def socket(s):results["blocked"].append(urlsplit(s.url).hostname);s.close()
    context.route_web_socket("**/*",socket)
    page=context.pages[0] if context.pages else context.new_page()
    page.on("pageerror",lambda e:results["errors"].append(str(e)))
    page.on("console",lambda m:results["errors"].append(m.text[:500]) if m.type=="error" else None)
    page.on("requestfailed",lambda r:results["errors"].append(str(r.failure)+": "+r.url))
    page.on("response",lambda r:results["errors"].append(str(r.status)+": "+r.url) if r.status>=400 else None)
    page.goto(url,wait_until="domcontentloaded",timeout=30000)
    if args.performance:page.locator("#quality").select_option("lite")
    page.locator("#play").click(timeout=30000)
    page.wait_for_function("""()=>{const c=document.querySelector('#canvas'),s=document.querySelector('#status'),l=document.querySelector('#landing');return c&&!c.hidden&&s.hidden&&l.hidden&&document.documentElement.classList.contains('game-active')&&JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').some(e=>e.event==='boot')}""",timeout=150000)
    page.wait_for_timeout(2200)
   def record(name):
    results["checks"].append(name);print("PASS "+name,flush=True)
   def click(name,default):
    shot(name)
    point=default
    if args.guided:
     f=args.out/(name+".click.json")
     deadline=time.monotonic()+90
     print("CHECKPOINT "+name,flush=True)
     while not f.exists() and time.monotonic()<deadline:page.wait_for_timeout(400)
     if not f.exists():raise TimeoutError("No reviewed coordinates for "+name)
     point=json.loads(f.read_text(encoding="utf-8-sig"))
    assert len(point)==2 and 0<=point[0]<1280 and 0<=point[1]<720
    # Hold the button across several software-rendered frames.
    page.mouse.click(*point,delay=400)
    page.wait_for_timeout(1400)
   def wait_save(after=None):
    end=time.monotonic()+90
    value=None
    while time.monotonic()<end:
     value=page.evaluate(READ_SAVE)
     if value and (after is None or value["saved_at"]>after):return value
     page.wait_for_timeout(500)
    results['save_diagnostic']={'previous_timestamp':after,'observed_timestamp':value.get('saved_at') if value else None,'events':page.evaluate("localStorage.getItem('bellroot-stability-v2')")}
    raise AssertionError("No new durable IndexedDB checkpoint")
   def save(name,after=None):
    page.keyboard.press("Escape");page.wait_for_timeout(1200)
    previous=page.evaluate("JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').filter(e=>e.event.startsWith('save:')).at(-1)?.at||0")
    click(name,args.save)
    try:
     page.wait_for_function("(at)=>JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').some(e=>e.at>at&&(e.event==='save:committed'||e.event==='save:failed'))",arg=previous,timeout=25000)
    except Exception:
     results["save_diagnostic"]={"stage":name,"reason":"no save button outcome","events":page.evaluate("localStorage.getItem('bellroot-stability-v2')")}
     raise
    outcome=page.evaluate("JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').filter(e=>e.event==='save:committed'||e.event==='save:failed').at(-1)")
    results.setdefault("save_outcomes",[]).append({"stage":name,"event":outcome})
    assert outcome["event"]=="save:committed",outcome
    return wait_save(after)
   try:
    launch()
    assert page.evaluate(READ_SAVE) is None,"fresh profile already has save"
    click("title",[320,468])
    click("calling",[190,374])
    page.wait_for_timeout(2200)
    # Escape is the normal tour skip. If the tour has already finished,
    # the following pause screenshot will reveal the unexpected UI.
    page.keyboard.press("Escape");page.wait_for_timeout(1800)
    shot("world")
    prior=page.evaluate(READ_SAVE)
    first=save("pause_before_move",prior["saved_at"] if prior else None)
    record("first UI Save produced durable IndexedDB checkpoint")
    page.keyboard.press("KeyK");page.wait_for_timeout(1200)
    click("skills",args.hero)
    shot("hero")
    page.keyboard.press("Escape");page.wait_for_timeout(800)
    shot("closed_menu")
    page.keyboard.down("KeyD");page.wait_for_timeout(1100);page.keyboard.up("KeyD");page.wait_for_timeout(500)
    shot("moved")
    second=save("pause_after_move",first["saved_at"])
    assert second["class"]==first["class"] and math.dist(first["pos"],second["pos"])>.1,(first["pos"],second["pos"])
    record("movement and second UI save changed persisted position")
    context.close();context=None
    launch()
    click("continue_title",[320,410])
    page.wait_for_timeout(1200)
    shot("continued")
    third=save("pause_after_continue",second["saved_at"])
    assert third["class"]==second["class"] and math.dist(third["pos"],second["pos"])<.15
    record("closed browser, reopened, Continue restored saved position and class")
    results["positions"]=[first["pos"],second["pos"],third["pos"]]
    results["class_id"]=third["class"]
    assert not results["errors"] and not results["blocked"],results
    results["pass"]=True
   finally:
    if context:
     if not results.get("pass"):
      try:shot("failure")
      except Exception:pass
     context.close()
 finally:
  httpd.shutdown();httpd.server_close()
  (args.out/"result.json").write_text(json.dumps(results,indent=2),encoding="utf-8")
 if not results.get("pass"):raise RuntimeError(results)
 print("RENAISSANCE_BROWSER_SAVE_CONTINUE_PASS; manually inspect captured Skills/Hero screenshots",flush=True)

if __name__=="__main__":main()
