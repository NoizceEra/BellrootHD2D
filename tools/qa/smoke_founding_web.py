"""Validate Bellroot's centered Briarhand landing page and real Godot browser launch."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import threading
from playwright.sync_api import sync_playwright


class Quiet(SimpleHTTPRequestHandler):
    def log_message(self, *_):
        pass


def verify(url, output, engine_only=False):
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome", args=["--enable-webgl", "--use-gl=angle",
                                   "--use-angle=swiftshader", "--enable-unsafe-swiftshader"])
        desktop = browser.new_context(viewport={"width": 1280, "height": 720})
        page = desktop.new_page()
        requests, errors = [], []
        page.on("request", lambda request: requests.append(request.url))
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto(url, wait_until="domcontentloaded", timeout=90000)
        page.get_by_role("heading", name="Bellroot", exact=True).wait_for()
        page.evaluate("document.fonts.ready")
        assert page.get_by_role("button", name="Play Bellroot").count() == 1
        assert page.get_by_text("Explore the World Tree.").count() == 1
        assert page.get_by_text("Hear the song of an age.").count() == 1
        assert page.locator("video, #trailer, #trailer-toggle, footer").count() == 0
        assert "Founding Playtest" not in page.title()
        assert page.get_by_text("Leave playtest feedback").count() == 0
        assert page.evaluate("getComputedStyle(document.querySelector('h1')).fontFamily.includes('Briarhand')")
        assert page.evaluate("document.fonts.check('700 32px Briarhand')")
        assert page.evaluate("document.fonts.check('400 18px Briarhand')")
        assert page.evaluate("getComputedStyle(document.querySelector('#landing')).textAlign") == "center"
        assert page.evaluate("""(() => {
          const rect = document.querySelector('.inner').getBoundingClientRect();
          return Math.abs((rect.left+rect.right)/2 - innerWidth/2) < 3;
        })()""")
        assert not any(x.endswith((".pck", ".wasm", ".mp4")) for x in requests), requests
        print("PASS centered Briarhand homepage, new World Tree copy, one CTA, no trailer or founding playtest", flush=True)
        page.screenshot(path=str(output / "desktop.png"))
        play = page.get_by_role("button", name="Play Bellroot")
        play.focus()
        page.keyboard.press("Enter")
        page.wait_for_function("document.getElementById('landing').hidden", timeout=15000)
        page.get_by_role("heading", name="Opening Bellroot").wait_for(timeout=15000)
        assert page.locator("#status video").count() == 0
        page.wait_for_function("document.getElementById('status').hidden", timeout=150000)
        page.wait_for_timeout(1200)
        assert page.evaluate("document.activeElement.id") == "canvas"
        assert page.evaluate("document.querySelector('canvas').width") > 500
        assert not errors, errors
        print("PASS keyboard launches actual Godot game, focused canvas, lightweight loading screen", flush=True)
        page.screenshot(path=str(output / "godot-title.png"))
        if engine_only:
            browser.close()
            return
        mobile = browser.new_context(viewport={"width": 390, "height": 844}, is_mobile=True,
                                     device_scale_factor=2, has_touch=True)
        tap = mobile.new_page()
        tap.goto(url, wait_until="domcontentloaded", timeout=90000)
        tap.get_by_role("heading", name="Bellroot", exact=True).wait_for()
        tap.evaluate("document.fonts.ready")
        assert tap.evaluate("document.documentElement.scrollWidth <= innerWidth")
        assert tap.get_by_role("button", name="Play Bellroot").bounding_box()["height"] >= 44
        assert tap.locator("video, #trailer, #trailer-toggle, footer").count() == 0
        tap.screenshot(path=str(output / "phone.png"), full_page=True)
        tap.get_by_role("button", name="Play Bellroot").tap()
        tap.wait_for_function("document.getElementById('landing').hidden", timeout=10000)
        tap.wait_for_function("document.getElementById('status').hidden", timeout=150000)
        assert tap.evaluate("document.documentElement.scrollWidth <= innerWidth")
        print("PASS phone-sized centered layout; touch launches actual game without overflow", flush=True)
        browser.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--url")
    parser.add_argument("--desktop-only", action="store_true")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    if args.url:
        verify(args.url, args.output, args.desktop_only)
    else:
        with ThreadingHTTPServer(("127.0.0.1", 0), partial(Quiet, directory="build/web")) as server:
            worker = threading.Thread(target=server.serve_forever, daemon=True)
            worker.start()
            try:
                verify("http://127.0.0.1:%d/" % server.server_port, args.output, args.desktop_only)
            finally:
                server.shutdown()
