"""Offline browser contract test for Bellroot's actual travel diagnostic handlers.

Does not boot the Godot WebAssembly engine or access player accounts.
Run: python tools/travel_browser_smoke.py --channel msedge
Requires Playwright and an installed compatible browser.
"""
import argparse
import json
from pathlib import Path
from playwright.sync_api import sync_playwright

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--channel", default="msedge")
parser.add_argument("--screenshot-dir", type=Path)
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
shell = (root / "web/playtest.html").read_text(encoding="utf8")
start = shell.index("let launching = false, announced = -1;")
end = shell.index("const fail = detail =>", start)
handlers = shell[start:end]
fixture = """<!doctype html><meta name="viewport" content="width=device-width,initial-scale=1">
<div id="status" hidden><h2 id="status-title"></h2><p id="status-message"></p>
<progress id="status-progress"></progress><button id="retry" hidden>Return</button></div>
<canvas id="game"></canvas><script>
const by=id=>document.getElementById(id);
const status=by('status'),progress=by('status-progress'),canvas=by('game');
window.atlasEvents=[];
window.BellrootLandscapeAtlas={mount:()=>({show:(...a)=>atlasEvents.push(a),hide:()=>atlasEvents.push(['hide'])})};
""" + handlers + "</script>"
checks = 0
def check(ok, label):
    global checks
    assert ok, label
    checks += 1

with sync_playwright() as p:
    browser = p.chromium.launch(channel=args.channel or None, headless=True)
    ctx = browser.new_context(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    ctx.route("**/*", lambda route: route.fulfill(content_type="text/html", body=fixture)
              if route.request.url == "http://bellroot-fixture.invalid/" else route.abort())
    page = ctx.new_page()
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto("http://bellroot-fixture.invalid/")
    def mark(event):
        page.evaluate("(event)=>window.bellrootMark(event)", event)
    for region, title, key in [
        ("cloudgrove", "Cloudgrove", "bellroot-cloud-travel-stage"),
        ("lebellia", "Lebellia", "bellroot-capital-travel-stage"),
    ]:
        mark("travel:"+region+":begin")
        check(page.locator("#status").is_visible(), region+" overlay visible")
        check(title in page.locator("#status-title").inner_text(), region+" title")
        mark("travel:"+region+":stage:3/27")
        check(page.locator("#status-progress").evaluate("(p)=>[p.value,p.max]")==[3,27],region+" progress")
        check(page.evaluate("(key)=>localStorage.getItem(key)",key)=="travel:"+region+":stage",region+" persisted stage")
        if args.screenshot_dir:
            args.screenshot_dir.mkdir(parents=True, exist_ok=True)
            page.screenshot(path=str(args.screenshot_dir/(region+"-overlay.png")))
        mark("travel:"+region+":loaded")
        check(page.locator("#status").is_visible(),region+" keeps overlay until save")
        mark("travel:"+region+":saved")
        check(page.locator("#status").is_hidden(),region+" saved hides overlay")
        check(page.evaluate("(key)=>localStorage.getItem(key)",key)=="travel:"+region+":saved",region+" saved persisted")
    mark("travel:cloudgrove:begin")
    mark("travel:cloudgrove:stage:4/27")
    page.reload()
    check(page.evaluate("localStorage.getItem('bellroot-cloud-travel-stage')")=="travel:cloudgrove:stage","interrupted stage survives reload")
    check(page.evaluate("bellrootPreviousDiagnostics.some(x=>x.event==='travel:cloudgrove:stage:4/27')"),"prior diagnostics recovered")
    mark("travel:cloudgrove:failed")
    check(page.locator("#status").is_hidden(),"failed travel closes overlay")
    mark("travel:cloudgrove:begin")
    page.locator("#game").evaluate("(c)=>c.dispatchEvent(new Event('webglcontextlost',{cancelable:true}))")
    check(page.locator("#status-title").inner_text()=="Graphics interrupted","graphics loss message")
    check(page.locator("#retry").is_visible(),"manual recovery visible")
    mark("travel:cloudgrove:saved")
    check(page.locator("#status").is_visible(),"travel completion does not hide graphics recovery")
    page.locator("#game").evaluate("(c)=>c.dispatchEvent(new Event('webglcontextrestored'))")
    check(page.locator("#status-title").inner_text()=="Graphics context restored","graphics restoration message")
    before=page.evaluate("JSON.parse(localStorage.getItem('bellroot-stability-v2')).length")
    mark("unrecognized:fixture")
    check(page.evaluate("JSON.parse(localStorage.getItem('bellroot-stability-v2')).length")==before,"unrecognized marker ignored")
    for i in range(40):
        mark("visible")
    check(page.evaluate("JSON.parse(localStorage.getItem('bellroot-stability-v2')).length")==32,"bounded diagnostic ring")
    check(not errors,"no JavaScript errors")
    ctx.close()
    browser.close()
print("TRAVEL_BROWSER_PASS:",checks,"checks (offline shell, synthetic graphics events)")
