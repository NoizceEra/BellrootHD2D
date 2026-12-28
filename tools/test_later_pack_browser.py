#!/usr/bin/env python3
"""Browser regression for C04.3's demand/idle far-lands scheduling.

Uses the actual HTML entry, controlled Engine stub and short binary fixture.
No external requests, real credentials, live player saves or Godot FPS claim.
Pass --baseline-html with an unchanged prior release's web/playtest.html for
an apples-to-apples request timing comparison. Uses installed Chromium.
"""
import argparse
import hashlib
import json
import os
import re
import shutil
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
ORIGIN = "http://127.0.0.1:4173/"
PAYLOAD = b"BELLROOT" * 4096
PACK_PATH = "/packs/later-fixture.pck"
STUB = """
class Engine {
  static getMissingFeatures(){return []}
  startGame(opts){
    window.qaBoot=performance.now();
    opts.onProgress(10,10);
    if(window.qaDemandAtBoot) window.bellrootRequestLaterPack?.();
    return Promise.resolve();
  }
  copyToFS(path,buffer){
    window.qaCopies.push({path,size:buffer.byteLength,at:performance.now(),head:[...new Uint8Array(buffer.slice(0,8))]});
  }
}
"""


def shell(html):
    for token, value in {"$GODOT_HEAD_INCLUDE":"", "$GODOT_URL":"stub.js", "$GODOT_CONFIG":"{}", "$GODOT_THREADS_ENABLED":"false"}.items():
        html = html.replace(token, value)
    html = re.sub(r"__BELLROOT_[A-Z_]+__", "QA", html)
    assert html.count("const laterPack = null;") == 1
    html = html.replace("const laterPack = null;", "const laterPack = " + json.dumps({"file":"later-fixture.pck","bytes":len(PAYLOAD),"sha256":hashlib.sha256(PAYLOAD).hexdigest()}) + ";")
    # This is an explicitly isolated fixture even if the source branch later
    # enables the online realm; the route below also aborts every external URL.
    html = re.sub(r"const soloQA = (?:true|false);", "const soloQA = true;", html)
    return html


def one(browser, html, *, demand=False, slow=False, hidden_retry=False, mobile=False, late_demand=False):
    size = {"width":390,"height":844} if mobile else {"width":1280,"height":720}
    ctx = browser.new_context(viewport=size, is_mobile=mobile, has_touch=mobile, reduced_motion="reduce")
    bad, console = [], []
    states = {"n":0}
    def route(r):
        url = urlsplit(r.request.url)
        if url.hostname != "127.0.0.1" or url.port != 4173:
            bad.append(r.request.url); r.abort(); return
        path = url.path
        if path == "/": r.fulfill(body=shell(html), content_type="text/html")
        elif path == "/stub.js": r.fulfill(body=STUB, content_type="text/javascript")
        elif path == PACK_PATH:
            states["n"] += 1
            body = PAYLOAD[:-1] if hidden_retry and states["n"] == 1 else PAYLOAD
            r.fulfill(body=body, content_type="application/octet-stream")
        else:
            entry = ROOT / "web" / path.lstrip("/")
            if entry.is_file(): r.fulfill(path=str(entry))
            else: r.fulfill(status=404, body="fixture asset omitted")
    ctx.route("**/*", route)
    page = ctx.new_page()
    page.on("pageerror", lambda e: console.append(str(e)))
    init = """
    window.qaCopies=[]; window.qaRequests=[];
    window.qaDemandAtBoot=DEMAND;
    window.qaBackground=false;
    Object.defineProperty(document,'hidden',{configurable:true,get:()=>window.qaBackground});
    window.qaVisibility=(hidden)=>{window.qaBackground=hidden;document.dispatchEvent(new Event('visibilitychange'))};
    const realFetch=window.fetch.bind(window);
    window.fetch=(resource,init={})=>{
      if(String(resource).includes('later-fixture.pck')) window.qaRequests.push({at:performance.now(),priority:init.priority||'default'});
      return realFetch(resource,init);
    };
    """.replace("DEMAND", "true" if demand else "false")
    if slow:
        # Controlled loaded-renderer cadence: 12.5 draw frames per second,
        # below the steady-window threshold. Never monkeypatch real player state.
        init += "window.requestAnimationFrame=cb=>setTimeout(()=>cb(performance.now()),80);window.cancelAnimationFrame=clearTimeout;"
    page.add_init_script(init)
    page.goto(ORIGIN,wait_until="domcontentloaded")
    assert page.evaluate("qaRequests.length===0 && qaCopies.length===0"), "no pack fetched before Enter"
    if mobile: page.locator("#quality").select_option("lite")
    page.locator("#play").click()
    page.wait_for_function("window.qaBoot!==undefined && document.querySelector('#status').hidden")
    if late_demand:
        page.wait_for_timeout(1000)
        assert page.evaluate("qaRequests.length===0"), "fresh transfer begins too early"
        page.evaluate("window.bellrootRequestLaterPack()")
    if hidden_retry:
        page.wait_for_function("qaRequests.length===1 && JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').some(x=>x.event==='later-pack:retry')",timeout=10000)
        page.evaluate("window.qaVisibility(true)")
        page.wait_for_timeout(5500)
        assert page.evaluate("qaRequests.length===1 && qaCopies.length===0"), "background retry is not suspended"
        page.evaluate("window.qaVisibility(false)")
    page.wait_for_function("qaCopies.length===1",timeout=18000)
    page.wait_for_timeout(150)
    record=page.evaluate("({boot:qaBoot, requests:qaRequests, copies:qaCopies, diagnostics:JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]')})")
    first=record["requests"][0]; copy=record["copies"][0]
    assert len(record["requests"]) == (2 if hidden_retry else 1), record
    assert len(record["copies"]) == 1
    assert copy["size"]==len(PAYLOAD) and copy["path"]=="/tmp/bellroot-later.pck" and bytes(copy["head"])==b"BELLROOT"
    assert [x["event"] for x in record["diagnostics"]].count("later-pack:ready")==1
    assert not bad and not console, (bad,console)
    result={"first_request_ms":round(first["at"]-record["boot"]),"copy_ms":round(copy["at"]-record["boot"]),"requests":len(record["requests"]),"priority":first["priority"],"copied_bytes":copy["size"]}
    ctx.close()
    return result


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--baseline-html",type=Path)
    p.add_argument("--out",type=Path)
    p.add_argument("--browser",default=os.environ.get("BELLROOT_CHROMIUM") or shutil.which("chromium") or shutil.which("chrome") or shutil.which("msedge"))
    args=p.parse_args()
    html=(ROOT/"web/playtest.html").read_text(encoding="utf8")
    with sync_playwright() as pw:
        browser=pw.chromium.launch(executable_path=args.browser,headless=True,args=["--no-sandbox"])
        out={}
        if args.baseline_html:
            baseline=args.baseline_html.read_text(encoding="utf8")
            out["baseline"]=one(browser,baseline)
        out["fresh_desktop"]=one(browser,html)
        out["fresh_mobile"]=one(browser,html,mobile=True)
        out["returning_demand"]=one(browser,html,demand=True)
        out["late_demand"]=one(browser,html,late_demand=True)
        out["loaded_renderer"]=one(browser,html,slow=True)
        out["hidden_retry"]=one(browser,html,demand=True,hidden_retry=True)
        browser.close()
    for key in ("fresh_desktop","fresh_mobile"):
        assert 3800 <= out[key]["first_request_ms"] <= 8500 and out[key]["priority"]=="low", out[key]
    assert out["returning_demand"]["first_request_ms"] < 2000 and out["returning_demand"]["priority"]=="auto",out["returning_demand"]
    assert 900 <= out["late_demand"]["first_request_ms"] < 2500 and out["late_demand"]["priority"]=="auto",out["late_demand"]
    assert 7500 <= out["loaded_renderer"]["first_request_ms"] <= 9500,out["loaded_renderer"]
    assert out["hidden_retry"]["requests"]==2 and out["hidden_retry"]["copied_bytes"]==len(PAYLOAD)
    if "baseline" in out:
        assert out["fresh_desktop"]["first_request_ms"]-out["baseline"]["first_request_ms"]>=2500
    print(json.dumps(out,indent=2));print("LATER_PACK_BROWSER_CHECK_OK")
    if args.out: args.out.write_text(json.dumps(out,indent=2)+"\n",encoding="utf8")

if __name__=="__main__":main()
