"""Isolated browser shell QA: original landscape-only assets, real progress events.
No live accounts, production requests or character saves."""
import argparse,functools,http.server,shutil,threading,re
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright
from m25_browser_smoke import QuietHandler
ROOT=Path(__file__).resolve().parents[1]
def run(out):
    out.mkdir(parents=True,exist_ok=True)
    site=out/"shell";site.mkdir()
    for name in ("playtest.css","playtest-cover.webp","favicon.ico","favicon.svg"):
        shutil.copyfile(ROOT/"web"/name,site/name)
    for name in ("Briarhand-Regular.ttf","Briarhand-Bold.ttf"):
        shutil.copyfile(ROOT/"art/fonts"/name,site/name)
    shutil.copytree(ROOT/"web/loading-lore",site/"loading-lore")
    html=(ROOT/"web/playtest.html").read_text(encoding="utf8")
    for k,v in {"$GODOT_HEAD_INCLUDE":"","$GODOT_URL":"stub.js","$GODOT_CONFIG":"{}","$GODOT_THREADS_ENABLED":"false"}.items():html=html.replace(k,v)
    html=re.sub(r"__BELLROOT_[A-Z_]+__","QA",html)
    (site/"index.html").write_text(html,encoding="utf8")
    (site/"stub.js").write_text("""let qaFrames=0, qaShownAt=null;
    function qaFrame(){qaFrames++;requestAnimationFrame(qaFrame)} requestAnimationFrame(qaFrame);
    addEventListener('DOMContentLoaded',()=>new MutationObserver(()=>{
      if(qaShownAt===null && !document.querySelector('#status').hidden) qaShownAt=qaFrames;
    }).observe(document.querySelector('#status'),{attributes:true,attributeFilter:['hidden']}));
    class Engine {static getMissingFeatures(){return []} startGame(opts){
      window.qaLoadingPainted=qaShownAt!==null && qaFrames-qaShownAt>=2 && !document.querySelector('#status').hidden;
      window.qaProgress=opts.onProgress;return new Promise(r=>window.qaFinishBoot=r)
    }}""",encoding="utf8")
    server=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(QuietHandler,directory=str(site)))
    threading.Thread(target=server.serve_forever,daemon=True).start()
    origin=f"http://127.0.0.1:{server.server_port}"
    checks=0
    def check(ok,label):
        nonlocal checks
        checks+=1;assert ok,label;print("PASS",label,flush=True)
    try:
        with sync_playwright() as pw:
            browser=pw.chromium.launch(executable_path=shutil.which('chromium') or r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True)
            for profile,w,h,mobile,reduced in [("desktop",1280,720,False,"no-preference"),("landscape",844,390,True,"no-preference"),("portrait",390,844,True,"reduce")]:
                ctx=browser.new_context(viewport={"width":w,"height":h},device_scale_factor=1,is_mobile=mobile,has_touch=mobile,reduced_motion=reduced)
                ctx.route("**/*",lambda route:route.continue_() if urlsplit(route.request.url).netloc==urlsplit(origin).netloc else route.abort())
                ctx.route_web_socket("**/*",lambda ws:ws.close())
                page=ctx.new_page();errors=[];requests=[]
                page.on("pageerror",lambda e:errors.append(str(e)))
                page.on("request",lambda r:requests.append(r.url))
                page.add_init_script("Object.defineProperty(navigator,'deviceMemory',{get:()=>8})")
                page.goto(origin,wait_until="domcontentloaded")
                if mobile:page.locator("#quality").select_option("lite")
                page.locator("#play").click()
                page.wait_for_function("()=>typeof window.qaFinishBoot==='function'&&document.querySelector('#atlas-art').naturalWidth>0")
                check(page.evaluate('window.qaLoadingPainted') is True,profile+" loading card painted before engine boot")
                check(page.locator('#status-message').evaluate("(e)=>{const r=e.getBoundingClientRect(),s=getComputedStyle(e);return r.width>100&&r.height>10&&s.clipPath==='none'}"),profile+" preparation message visible")
                check(page.locator("#atlas-name").inner_text() in ["Chimecross","Cloudgrove","Lebellia","Willowmere","Underroot","Great Plains"],profile+" region title")
                check(page.locator("#atlas-art").evaluate("(a)=>a.naturalWidth")== (640 if mobile else 960),profile+" asset resolution")
                page.evaluate("window.qaProgress(37,100)")
                check(page.locator("#status-progress").evaluate("(p)=>p.max===100&&p.value===37"),profile+" actual download progress")
                page.evaluate("window.qaProgress(100,100)")
                check('Download complete' in page.locator('#status-message').inner_text(),profile+" completed download explained")
                page.screenshot(path=str(out/(profile+"-startup.png")),animations="disabled")
                page.evaluate("window.qaFinishBoot()")
                page.wait_for_function("()=>document.querySelector('#status').hidden")
                check(not page.locator("#atlas-art").get_attribute("src"),profile+" startup artwork released")
                page.evaluate("window.bellrootMark('travel:lebellia:begin')")
                page.wait_for_function("()=>document.querySelector('#atlas-art').complete&&document.querySelector('#atlas-art').naturalWidth>0")
                check(page.locator("#atlas-name").inner_text()=="Lebellia",profile+" destination artwork")
                check(not page.locator("#status-progress").get_attribute("value"),profile+" unknown progress indeterminate")
                page.evaluate("window.bellrootMark('travel:lebellia:stage:25/53')")
                check(page.locator("#status-progress").evaluate("(p)=>p.max===53&&p.value===25"),profile+" real construction progress")
                check(page.locator("#atlas-art").evaluate("(a)=>getComputedStyle(a).objectFit")=="contain",profile+" uncropped artwork")
                page.screenshot(path=str(out/(profile+".png")),animations="disabled")
                check(page.locator("#status").evaluate("(e)=>e.scrollHeight<=e.clientHeight+1"),profile+" screen fits")
                page.evaluate("window.bellrootMark('travel:lebellia:saved')")
                check(page.locator("#status").is_hidden() and not page.locator("#atlas-art").get_attribute("src"),profile+" travel completion cleanup")
                page.evaluate("window.bellrootMark('travel:lebellia:begin');window.bellrootMark('travel:lebellia:failed')")
                check(page.locator("#status").is_hidden() and not page.locator("#atlas-art").get_attribute("src"),profile+" failed travel cleanup")
                page.evaluate("window.bellrootMark('travel:lebellia:begin');document.querySelector('#canvas').dispatchEvent(new Event('webglcontextlost',{cancelable:true}))")
                check(page.locator("#retry").is_visible() and not page.locator("#atlas-art").get_attribute("src"),profile+" recovery preserved")
                check(not any("-actors.webp" in u for u in requests) and not errors,profile+" no sprite downloads or JS errors")
                ctx.close()
            browser.close()
    finally:
        server.shutdown();server.server_close()
    print(f"LANDSCAPE_SMOKE checks={checks} failures=0",flush=True)
if __name__=="__main__":
    parser=argparse.ArgumentParser();parser.add_argument("--out",type=Path,required=True);run(parser.parse_args().out)
