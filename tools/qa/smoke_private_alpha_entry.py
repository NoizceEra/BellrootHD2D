"""Browser UI regression for Bellroot private co-op entry without contacting an alpha server.
Loads a static preview with a stub Godot Engine and validates the exact launch args.
"""
from pathlib import Path
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import threading
from playwright.sync_api import sync_playwright

ROOT=Path(__file__).resolve().parents[2]
BUILD=ROOT/"build/web"
class Quiet(SimpleHTTPRequestHandler):
    def log_message(self,*_args):pass

stub_js="""(() => {
  class MockEngine {
    constructor(config) { window.__engineConfig = config; }
    async startGame(options) {
      window.__launchArgs=options.args;
      options.canvas.width=1280;options.canvas.height=720;
      options.onProgress?.(100,100);
    }
  }
  MockEngine.getMissingFeatures=()=>[];
  window.Engine=MockEngine;
})();"""
def check(url):
  with sync_playwright() as playwright:
    browser=playwright.chromium.launch(channel="chrome")
    for w,h,label in [(1280,720,"desktop"),(390,844,"phone")]:
      context=browser.new_context(viewport={"width":w,"height":h})
      page=context.new_page()
      page.add_init_script(stub_js)
      page.goto(url,wait_until="domcontentloaded",timeout=30000)
      page.evaluate("document.fonts.ready")
      assert page.locator("#private-alpha").count()==1
      assert page.locator("#private-alpha").evaluate("(el)=>!el.open")
      assert page.get_by_role("button",name="Play Bellroot").count()==1
      assert page.evaluate("document.documentElement.scrollWidth<=innerWidth")
      page.locator("#private-alpha summary").click()
      assert page.get_by_label("Invite ticket").count()==1
      assert page.locator("#alpha-room").input_value()=="chimecross"
      assert not page.evaluate("Object.keys(localStorage).some(k=>/invite|ticket|alpha/i.test(k))")
      page.get_by_role("button",name="Play co-op alpha").click()
      assert not page.locator("#landing").evaluate("(el)=>el.hidden")
      ticket="test-signed-ticket-not-a-secret"
      page.get_by_label("Invite ticket").fill(ticket)
      page.get_by_role("button",name="Play co-op alpha").click()
      page.wait_for_function("window.__launchArgs !== undefined")
      args=page.evaluate("window.__launchArgs")
      assert args==[
        "--mp-url=wss://bellroot-coop-alpha.onrender.com/ws",
        "--mp-room=chimecross",
        "--mp-ticket="+ticket,
        "--mp-auto=1",
      ],args
      assert page.locator("#alpha-invite").input_value()==""
      assert page.locator("#status").evaluate("(el)=>el.hidden")
      assert not page.evaluate("Object.keys(localStorage).some(k=>/invite|ticket|alpha/i.test(k))")
      print(f"PRIVATE_ALPHA_WEB_ENTRY_PASS {label}: collapsed invite panel; no invalid launch; verified secure launch args; cleared token; no storage",flush=True)
      context.close()
    # Separate normal solo launch must not include invite flags.
    context=browser.new_context(viewport={"width":1280,"height":720})
    page=context.new_page()
    page.add_init_script(stub_js)
    page.goto(url,wait_until="domcontentloaded",timeout=30000)
    page.get_by_role("button",name="Play Bellroot").click()
    page.wait_for_function("window.__launchArgs !== undefined")
    assert page.evaluate("window.__launchArgs")==[]
    print("SOLO_WEB_ENTRY_PASS: no automatic alpha ticket or server URL",flush=True)
    browser.close()
if __name__=="__main__":
    import sys
    if len(sys.argv)>1:directory=Path(sys.argv[1])
    else:directory=BUILD
    with ThreadingHTTPServer(("127.0.0.1",0),partial(Quiet,directory=str(directory))) as server:
        thread=threading.Thread(target=server.serve_forever,daemon=True);thread.start()
        try:check(f"http://127.0.0.1:{server.server_port}/")
        finally:server.shutdown()
