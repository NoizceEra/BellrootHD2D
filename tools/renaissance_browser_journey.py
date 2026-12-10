#!/usr/bin/env python3
"""Real browser input and persisted IndexedDB checkpoint; loopback only.
No JS gameplay commands, synthetic save writes, auth or live network.
"""
import argparse, base64, functools, http.server, json, math, tempfile, threading, time
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright
from m25_browser_smoke import QuietHandler, DEFAULT_WEB

READ_SAVE = """async () => {
 const dbs=await indexedDB.databases();
 for(const db of dbs.filter(d=>d.name.includes('/userfs'))) {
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
 parser.add_argument('--mobile',action='store_true')
 args=parser.parse_args()
 args.out.mkdir(parents=True,exist_ok=True)
 results={"mobile_emulation":args.mobile,"checks":[],"errors":[],"blocked":[]}
 httpd=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(QuietHandler,directory=str(args.web)))
 thread=threading.Thread(target=httpd.serve_forever,daemon=True);thread.start()
 url=f"http://127.0.0.1:{httpd.server_port}/index.html?qa=solo"
 origin=urlsplit(url).netloc
 try:
  with tempfile.TemporaryDirectory(prefix="bellroot-browser-journey-") as profile,sync_playwright() as pw:
   context=None
   def launch():
    nonlocal context
    context=pw.chromium.launch_persistent_context(profile,executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True,
        viewport={"width":844 if args.mobile else 1280,"height":390 if args.mobile else 720},device_scale_factor=1,is_mobile=args.mobile,has_touch=args.mobile,args=["--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-extensions","--no-first-run"])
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
    page.locator("#play").click(timeout=30000)
    try:
     page.wait_for_function("window.bellrootQASnapshot?.title && document.querySelector('#status').hidden",timeout=150000)
    except Exception:
     results["boot_diagnostic"]=page.evaluate("()=>({snapshot:window.bellrootQASnapshot||null,loading:document.querySelector('#status').hidden,events:localStorage.getItem('bellroot-stability-v2')})")
     shot(page,"boot_failure")
     raise
    return page
   def wait(page,expr,ms=15000):
    page.wait_for_function("()=>{const s=window.bellrootQASnapshot;return !!s&&("+expr+")}",timeout=ms)
    return page.evaluate("window.bellrootQASnapshot")
   def shot(page,name):
    png=context.new_cdp_session(page).send("Page.captureScreenshot",{"format":"png","captureBeyondViewport":False})
    (args.out/(name+".png")).write_bytes(base64.b64decode(png["data"]))
   def tap(page,point):
    s=page.evaluate("window.bellrootQASnapshot")
    box=page.locator("#canvas").bounding_box()
    x=box["x"]+point[0]*box["width"]/s["view"][0]
    y=box["y"]+point[1]*box["height"]/s["view"][1]
    if args.mobile:page.touchscreen.tap(x,y)
    else:page.mouse.click(x,y)
   def click_rect(page,r):tap(page,[r[0]+r[2]/2,r[1]+r[3]/2])
   def click_button(page,label):
    s=wait(page,"s.buttons.some(b=>b.text==="+json.dumps(label)+")")
    click_rect(page,next(b["rect"] for b in s["buttons"] if b["text"]==label))
   def record(name):
    results["checks"].append(name);print("PASS "+name,flush=True)
   def save(page,after=None):
    page.keyboard.press("Escape");wait(page,"s.pause")
    click_button(page,"Save game");wait(page,"!s.pause")
    end=time.monotonic()+35
    while time.monotonic()<end:
     value=page.evaluate(READ_SAVE)
     if value and (after is None or value["saved_at"]>after):return value
     page.wait_for_timeout(500)
    raise AssertionError("No new durable IndexedDB checkpoint")
   try:
    page=None
    page=launch();shot(page,"title")
    assert page.evaluate(READ_SAVE) is None,"fresh profile already has a save"
    click_button(page,"New Journey");s=wait(page,"s.selection && s.cards.length>0")
    click_rect(page,s["cards"][0]);wait(page,"s.started")
    # Let the normal arrival cinematic run, then dismiss with its real control.
    page.wait_for_timeout(1800)
    s=page.evaluate("window.bellrootQASnapshot")
    if s["arrival"]:page.keyboard.press("Escape")
    wait(page,"s.started && !s.locked",40000)
    shot(page,"world");record("new journey and real world")
    for i in range(3):
     page.keyboard.press("KeyK")
     s=wait(page,"s.skill_tab>=0")
     if s["skill_tab"]!=0:
      skill=next(b for b in s["buttons"] if b["text"].startswith("Skills"))
      click_rect(page,skill["rect"]);wait(page,"s.skill_tab===0")
     s=page.evaluate("window.bellrootQASnapshot")
     hero=next((b for b in s["buttons"] if b["text"].startswith("Hero")),None)
     assert hero,"Hero navigation not visible"
     click_rect(page,hero["rect"]);wait(page,"s.skill_tab===2")
     shot(page,"hero")
     page.keyboard.press("Escape");wait(page,"s.skill_tab===-1 && !s.locked")
    record("repeated skills and attributes menu navigation")
    before=page.evaluate("window.bellrootQASnapshot")["pos"]
    page.keyboard.down("KeyD");page.wait_for_timeout(900);page.keyboard.up("KeyD")
    s=wait(page,"!s.locked")
    assert math.dist(before,s["pos"])>.1,"movement did not change player position"
    record("exploration movement")
    first=save(page);assert first["class"]==s["class_id"]
    assert math.dist(first["pos"],before)>.1
    record("actual Save button persisted non-start position to IndexedDB")
    shot(page,"saved")
    context.close();context=None
    page=launch()
    click_button(page,"Continue")
    s=wait(page,"s.started && !s.locked",40000)
    assert s["class_id"]==first["class"]
    assert math.dist(s["pos"],first["pos"])<.15,(s["pos"],first["pos"])
    record("closed browser, reopened, real Continue restored saved position and class")
    shot(page,"continued")
    second=save(page,first["saved_at"])
    assert second["class"]==first["class"] and math.dist(second["pos"],first["pos"])<.15
    record("resaved loaded checkpoint")
    assert not results["errors"] and not results["blocked"],results
    results["pass"]=True
   finally:
    if context:
     if not results.get("pass"):
      try:
       shot(page,"failure");results["last_snapshot"]=page.evaluate("window.bellrootQASnapshot")
      except Exception:pass
     context.close()
 finally:
  httpd.shutdown();httpd.server_close()
  (args.out/"result.json").write_text(json.dumps(results,indent=2),encoding="utf-8")
 if not results.get("pass"):raise RuntimeError(results)
 print("RENAISSANCE_BROWSER_JOURNEY_PASS",flush=True)

if __name__=="__main__":main()
