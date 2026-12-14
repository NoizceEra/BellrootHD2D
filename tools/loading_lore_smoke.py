"""Browser-only loading atlas test. Uses the real shell and a stub engine.
Never loads Godot, production endpoints or character data."""
import argparse, functools, http.server, json, re, shutil, threading
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright
from m25_browser_smoke import QuietHandler

ROOT=Path(__file__).resolve().parents[1]
KEYS=["chimecross","cloudgrove","lebellia","willowmere","underroot","great-plains"]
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
    (site/"stub.js").write_text("class Engine {static getMissingFeatures(){return []} startGame(){return new Promise(r=>window.qaFinishBoot=r)}}",encoding="utf8")
    server=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(QuietHandler,directory=str(site)))
    threading.Thread(target=server.serve_forever,daemon=True).start()
    origin=f"http://127.0.0.1:{server.server_port}"
    checks=0
    def check(ok,label):
        nonlocal checks
        checks+=1
        assert ok,label
        print("PASS",label,flush=True)
    try:
        with sync_playwright() as pw:
            browser=pw.chromium.launch(executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True)
            for profile,width,height,mobile,reduced in [("desktop",1280,720,False,"no-preference"),("phone-landscape",844,390,True,"no-preference"),("phone-portrait",390,844,True,"reduce")]:
                ctx=browser.new_context(viewport={"width":width,"height":height},device_scale_factor=1,is_mobile=mobile,has_touch=mobile,reduced_motion=reduced)
                ctx.route("**/*",lambda route:route.continue_() if urlsplit(route.request.url).netloc==urlsplit(origin).netloc else route.abort())
                ctx.route_web_socket("**/*",lambda ws:ws.close())
                page=ctx.new_page();errors=[];requests=[]
                page.on("request",lambda req:requests.append(req.url))
                page.on("pageerror",lambda err:errors.append(str(err)))
                page.add_init_script("Object.defineProperty(navigator,'deviceMemory',{get:()=>8})")
                page.goto(origin,wait_until="domcontentloaded")
                if mobile:page.locator("#quality").select_option("lite")
                page.locator("#play").click()
                page.wait_for_function("()=>typeof window.qaFinishBoot==='function'&&!document.querySelector('#loading-lore').hidden")
                page.wait_for_function("()=>document.querySelector('#lore-art').complete&&document.querySelector('#lore-art').naturalWidth>0")
                check(page.locator("#lore-name").inner_text()=="Chimecross",profile+" actual launch shows Chimecross")
                check(page.locator("#lore-art").evaluate("(e)=>e.naturalWidth")== (640 if mobile else 960),profile+" correct image size")
                check(page.locator("#lore-vignette").is_hidden()==mobile,profile+" vignette visibility")
                if mobile:
                    check(not page.locator("#lore-actors").evaluate("(e)=>e.style.backgroundImage"),profile+" no sprite source in Lite")
                else:
                    page.wait_for_function("()=>getComputedStyle(document.querySelector('#lore-actors')).backgroundImage.includes('chimecross-actors.webp')")
                    before=page.locator("#lore-actors").evaluate("(e)=>getComputedStyle(e).backgroundPositionX")
                    page.wait_for_timeout(420)
                    after=page.locator("#lore-actors").evaluate("(e)=>getComputedStyle(e).backgroundPositionX")
                    check(before!=after,"desktop animation advances frames")
                check(page.locator("#status").evaluate("(e)=>e.classList.contains('lore-static')")==mobile,profile+" motion policy")
                page.evaluate("window.qaFinishBoot()")
                page.wait_for_function("()=>document.querySelector('#status').hidden")
                check(not page.locator("#lore-art").get_attribute("src"),profile+" boot clears illustration")
                check(page.locator("#lore-vignette").is_hidden() and not page.locator("#lore-actors").evaluate("(e)=>e.style.backgroundImage"),profile+" boot clears sprites")
                page.evaluate("window.bellrootMark('travel:lebellia:begin')")
                page.wait_for_function("()=>document.querySelector('#lore-art').complete&&document.querySelector('#lore-art').naturalWidth>0")
                page.evaluate("window.bellrootMark('travel:lebellia:stage:25/53')")
                check(page.locator("#lore-name").inner_text()=="Lebellia",profile+" correct destination")
                check(page.locator("#lore-art").get_attribute("src")==("loading-lore/lebellia-lite.webp" if mobile else "loading-lore/lebellia.webp"),profile+" polished destination art")
                initial_tip=page.locator("#lore-tip").inner_text()
                if not mobile:
                    page.wait_for_function("()=>getComputedStyle(document.querySelector('#lore-actors')).backgroundImage.includes('lebellia-actors.webp')")
                    check(page.locator("#lore-vignette-label").inner_text()=="Royal Watch sparring","desktop regional sprite scene")
                check(page.locator("#status-progress").evaluate("(p)=>p.value===25&&p.max===53"),profile+" real progress preserved")
                check(page.locator("#status").count()==1 and page.locator("#loading-lore").count()==1,profile+" unique overlay elements")
                bounds=page.locator(".status-card").bounding_box()
                check(bounds and bounds["x"]>=0 and bounds["x"]+bounds["width"]<=width+1,profile+" horizontal fit")
                check(bounds and bounds["y"]>=0 and bounds["y"]+bounds["height"]<=height+1,profile+" vertical fit")
                page.wait_for_timeout(450)
                page.screenshot(path=str(out/(profile+"-lebellia.png")),animations="allow")
                page.evaluate("window.bellrootMark('travel:lebellia:saved')")
                check(page.locator("#status").is_hidden() and not page.locator("#lore-art").get_attribute("src"),profile+" save clears illustration")
                page.evaluate("window.bellrootMark('travel:lebellia:begin')")
                check(page.locator("#lore-tip").inner_text()!=initial_tip,profile+" return visit tip rotates")
                page.evaluate("window.bellrootMark('travel:lebellia:failed')")
                check(page.locator("#status").is_hidden() and not page.locator("#lore-art").get_attribute("src"),profile+" failed travel clears artwork")
                page.evaluate("window.bellrootMark('travel:lebellia:begin');document.querySelector('#canvas').dispatchEvent(new Event('webglcontextlost',{cancelable:true}))")
                check(page.locator("#loading-lore").is_hidden() and page.locator("#retry").is_visible(),profile+" error UI remains visible")
                if profile=="desktop":
                    page.evaluate("window.qaAtlas=window.BellrootLoadingAtlas.mount(document.querySelector('#status'),{lowSpec:()=>true});document.querySelector('#status').hidden=false")
                    for key in KEYS:
                        page.evaluate("(key)=>window.qaAtlas.show(key)",key)
                        page.wait_for_function("(key)=>{const a=document.querySelector('#lore-art');return a.getAttribute('src').endsWith(key+'-lite.webp')&&a.complete&&a.naturalWidth===640}",arg=key)
                        check(page.locator("#lore-copy").inner_text()!="" and page.locator("#lore-tip").inner_text()!="",key+" art, lore and tip")
                        page.locator("#lore-art").screenshot(path=str(out/(key+"-art.png")),animations="disabled")
                    page.evaluate("window.qaAtlas.hide()")
                if mobile:check(not any("-actors.webp" in url for url in requests),profile+" no animation downloads")
                check(not errors,profile+" zero script errors")
                ctx.close()
            browser.close()
    finally:
        server.shutdown();server.server_close()
    print(f"LORE_SMOKE checks={checks} failures=0")
    (out/"result.json").write_text(json.dumps({"checks":checks,"failures":0,"scope":"actual browser shell with stub engine; no game travel"},indent=2),encoding="utf8")
if __name__=="__main__":
    parser=argparse.ArgumentParser();parser.add_argument("--out",type=Path,required=True);run(parser.parse_args().out)
