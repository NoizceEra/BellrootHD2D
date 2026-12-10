#!/usr/bin/env python3
"""M25 desktop/mobile-viewport browser boot smoke for an already built Web export.

No deployment or real mobile device is implied. Starts a localhost HTTP server,
boots the actual Godot Web package in an installed Chromium browser, records
screenshots, browser console/network failures, WebGL and IndexedDB availability.
"""
import argparse
import base64
import functools
import hashlib
import http.server
import json
import logging
import statistics
import threading
import time
from pathlib import Path
from urllib.parse import urlsplit

from PIL import Image, ImageStat
from playwright.sync_api import sync_playwright, TimeoutError as BrowserTimeout

PROJECT = Path(__file__).resolve().parents[1]
DEFAULT_WEB = PROJECT / "build" / "web"
DEFAULT_OUT = PROJECT / "build" / "qa"


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, fmt, *args):
        logging.debug(fmt, *args)


def boot(browser, url, out, name, viewport, mobile=False, budget=65):
    context = browser.new_context(
        viewport={"width": viewport[0], "height": viewport[1]},
        device_scale_factor=1,
        is_mobile=mobile,
        has_touch=mobile,
    )
    # Fail closed on all off-origin traffic, including WebSockets. The local
    # QA launch flag also suppresses the real auth/world clients at source.
    origin = urlsplit(url).netloc
    blocked = []
    def only_local(route):
        if urlsplit(route.request.url).netloc == origin:
            route.continue_()
        else:
            blocked.append(urlsplit(route.request.url).hostname)
            route.abort()
    context.route("**/*", only_local)
    def deny_socket(ws):
        blocked.append(urlsplit(ws.url).hostname)
        ws.close()
    context.route_web_socket("**/*", deny_socket)
    page = context.new_page()
    errors, bad_requests, http_errors = [], [], []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.on("console", lambda m: errors.append(m.text[:600]) if m.type == "error" else None)
    page.on("requestfailed", lambda r: bad_requests.append(r.url + ": " + str(r.failure)))
    page.on("response", lambda r: http_errors.append(f"{r.status}: {r.url}") if r.status >= 400 else None)
    began = time.monotonic()
    page.goto(url, wait_until="domcontentloaded", timeout=30000)
    # Current Web exports use a launch page; older exports boot directly.
    play = page.locator("#play")
    if play.count() and play.is_visible():
        play.click(timeout=30000)
    page.wait_for_selector("#canvas", state="visible", timeout=budget * 1000)
    # Hidden at initial load as well as after boot: waiting only for a hidden
    # overlay races the landing animation and can capture the loading screen.
    page.wait_for_function(
        """() => {
            const c=document.querySelector('#canvas');
            const status=document.querySelector('#status');
            const landing=document.querySelector('#landing');
            let events=[];
            try { events=JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]'); } catch {}
            return document.documentElement.classList.contains('game-active')
                && c && !c.hidden && c.width>0 && c.height>0
                && status && status.hidden && landing && landing.hidden
                && events.some(e=>e.event==='boot');
        }""", timeout=budget * 1000,
    )
    # The shell reports boot completion; allow the actual title to render.
    page.wait_for_timeout(1800)
    path = out / f"{name}.png"
    # CDP screenshot avoids Playwright's font-ready wait, which can time out
    # while Godot's Web canvas is already rendering.
    cdp = context.new_cdp_session(page)
    png = cdp.send("Page.captureScreenshot", {
        "format": "png", "captureBeyondViewport": False,
    })
    path.write_bytes(base64.b64decode(png["data"]))
    pixels = Image.open(path).convert("RGB")
    stddev = ImageStat.Stat(pixels).stddev
    status = page.evaluate(
        """async () => ({
            canvasCount: document.querySelectorAll('canvas').length,
            canvasSize: (()=>{const c=document.querySelector('#canvas');return [c.width,c.height]})(),
            webgl2: Boolean(document.createElement('canvas').getContext('webgl2')),
            indexedDB: typeof indexedDB !== 'undefined',
            dbs: typeof indexedDB !== 'undefined' && indexedDB.databases
                ? (await indexedDB.databases()).map(d=>d.name).filter(Boolean) : [],
            title: document.title,
            bootCompleted: JSON.parse(localStorage.getItem('bellroot-stability-v2')||'[]').some(e=>e.event==='boot'),
            loadingHidden: document.querySelector('#status').hidden,
            visibility: document.visibilityState
        })"""
    )
    elapsed = round(time.monotonic() - began, 1)
    result = {
        "viewport": f"{viewport[0]}x{viewport[1]}",
        "mobile_emulation": mobile,
        "elapsed_seconds": elapsed,
        "image": str(path),
        "image_stddev_rgb": [round(x, 1) for x in stddev],
        "page_errors": errors[:20],
        "failed_requests": bad_requests[:20],
        "http_errors": http_errors[:20],
        "blocked_external_hosts": blocked[:20],
        **status,
    }
    context.close()
    if (not status["bootCompleted"] or not status["loadingHidden"] or not status["webgl2"] or not status["indexedDB"] or
            not any("/userfs" in name for name in status["dbs"]) or
            min(stddev) < 10 or errors or bad_requests or http_errors or blocked):
        raise RuntimeError(f"{name}: WebGL/storage/error-free boot did not pass: {result}")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--web", type=Path, default=DEFAULT_WEB)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    parser.add_argument("--edge", type=Path,
                        default=Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"))
    parser.add_argument("--boot-seconds", type=int, default=55)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    for name in ("index.html", "index.js", "index.wasm", "index.pck"):
        if not (args.web / name).is_file():
            raise RuntimeError(f"missing Web export: {name}")
    handler = functools.partial(QuietHandler, directory=str(args.web))
    httpd = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    thread.start()
    try:
        with sync_playwright() as p:
            kwargs = {"headless": True, "args": [
                "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
                "--disable-extensions", "--no-first-run",
            ]}
            if args.edge.exists():
                kwargs["executable_path"] = str(args.edge)
            browser = p.chromium.launch(**kwargs)
            try:
                url = f"http://127.0.0.1:{httpd.server_address[1]}/index.html?qa=solo"
                results = {}
                results["desktop"] = boot(browser, url, args.out, "m25_desktop",
                                          (1280, 720), budget=args.boot_seconds)
                results["mobile_viewport"] = boot(browser, url, args.out,
                                                  "m25_chromium_mobile_viewport",
                                                  (390, 844), mobile=True,
                                                  budget=args.boot_seconds)
                (args.out / "m25_browser_results.json").write_text(
                    json.dumps(results, indent=2), encoding="utf-8"
                )
                for name, result in results.items():
                    print(f"M25_BROWSER_PASS {name}: {result['viewport']} "
                          f"WebGL2={result['webgl2']} IndexedDB={result['indexedDB']} "
                          f"databases={result['dbs']} errors={len(result['page_errors'])} "
                          f"requests_failed={len(result['failed_requests'])} "
                          f"render_variance={result['image_stddev_rgb']}")
            finally:
                browser.close()
    finally:
        httpd.shutdown()
        httpd.server_close()


if __name__ == "__main__":
    main()
