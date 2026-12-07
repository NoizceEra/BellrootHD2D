"""Validate the generated Godot shell on desktop and on a phone-sized viewport."""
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
        browser = p.chromium.launch(channel="chrome", args=["--enable-webgl", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"])
        desktop = browser.new_context(viewport={"width": 1280, "height": 720})
        page = desktop.new_page()
        requests, errors = [], []
        page.on("request", lambda r: requests.append(r.url))
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.goto(url, wait_until="domcontentloaded", timeout=90000)
        page.get_by_role("heading", name="Bellroot", exact=True).wait_for()
        page.wait_for_timeout(600)
        assert not any(x.endswith((".pck", ".wasm", ".mp4")) for x in requests), requests
        print("PASS no game or trailer payload requested before Play or Watch", flush=True)
        page.screenshot(path=str(output / "desktop.png"))
        watch = page.get_by_role("button", name="Watch trailer")
        watch.click()
        page.wait_for_function("document.querySelector('video').readyState >= 2")
        assert page.evaluate("document.querySelector('video').duration") > 10
        watch.click()
        assert page.evaluate("document.querySelector('video').paused")
        print("PASS tagged trailer plays on demand and stops when closed", flush=True)
        play = page.get_by_role("button", name="Play Bellroot")
        play.focus()
        page.keyboard.press("Enter")
        page.wait_for_function("document.getElementById('landing').hidden", timeout=15000)
        page.wait_for_function("document.getElementById('status').hidden", timeout=150000)
        page.wait_for_timeout(1600)
        assert page.evaluate("document.activeElement.id") == "canvas"
        assert page.evaluate("document.querySelector('canvas').width") > 500
        assert not errors, errors
        print("PASS keyboard launches the actual Godot web game and focuses its canvas", flush=True)
        page.screenshot(path=str(output / "godot-title.png"))
        if engine_only:
            return
        mobile = browser.new_context(viewport={"width": 390, "height": 844}, is_mobile=True,
                                     device_scale_factor=2, has_touch=True)
        tap = mobile.new_page()
        tap.goto(url, wait_until="domcontentloaded", timeout=90000)
        tap.get_by_role("heading", name="Bellroot").wait_for()
        assert tap.evaluate("document.documentElement.scrollWidth <= innerWidth")
        assert tap.get_by_role("button", name="Play Bellroot").bounding_box()["height"] >= 44
        tap.screenshot(path=str(output / "phone.png"), full_page=True)
        tap.get_by_role("button", name="Watch trailer").tap()
        tap.wait_for_function("document.querySelector('video').readyState >= 2")
        assert tap.evaluate("document.documentElement.scrollWidth <= innerWidth")
        tap.get_by_role("button", name="Watch trailer").tap()
        tap.get_by_role("button", name="Play Bellroot").tap()
        tap.wait_for_function("document.getElementById('landing').hidden", timeout=10000)
        tap.wait_for_function("document.getElementById('status').hidden", timeout=150000)
        print("PASS phone-sized layout has no overflow; touch opens trailer and starts Godot", flush=True)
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
