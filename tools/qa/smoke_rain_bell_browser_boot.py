"""Verify the exact C02 desktop build actually renders, without a GPU screenshot.
Install Playwright in the Python used to invoke this script. This is a boot
gate only: it does not pass the Rain Bell journey, gameplay or save/reload.
"""
import argparse
import functools
import hashlib
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import re
import threading

from playwright.sync_api import sync_playwright


class QuietHandler(SimpleHTTPRequestHandler):
    def log_message(self, *_args):
        pass


DRAW_PROBE = r"""
(() => {
    let draws = 0;
    const proto = window.WebGL2RenderingContext.prototype;
    for (const name of [
        'drawArrays', 'drawElements', 'drawArraysInstanced',
        'drawElementsInstanced', 'drawRangeElements'
    ]) {
        const descriptor = Object.getOwnPropertyDescriptor(proto, name);
        if (!descriptor || typeof descriptor.value !== 'function') continue;
        const original = descriptor.value;
        Object.defineProperty(proto, name, {...descriptor, value: function(...args) {
            const result = Reflect.apply(original, this, args);
            if (this.canvas && this.canvas.id === 'canvas' && !this.isContextLost()) draws++;
            return result;
        }});
    }
    Object.defineProperty(window, '__bellrootQaDraws', {get: () => draws});
})();
"""


def validate_bundle(root, revision, digest, wasm_digest):
    manifest = json.loads((root / "release.json").read_text(encoding="utf-8"))
    if manifest.get("commit") != revision or manifest.get("world_endpoint") != "":
        raise ValueError("Expected the exact isolated solo release")
    for suffix in ("pck", "wasm"):
        target = root / f"index.{suffix}"
        if target.stat().st_size != manifest.get(f"{suffix}_bytes"):
            raise ValueError(f"Incorrect {suffix} size")
    with (root / "index.wasm").open("rb") as module:
        if hashlib.file_digest(module, "sha256").hexdigest() != wasm_digest:
            raise ValueError("WebAssembly digest does not match the tested export")
    with (root / "index.pck").open("rb") as pack:
        if hashlib.file_digest(pack, "sha256").hexdigest() != digest:
            raise ValueError("Pack digest does not match the tested export")


def check_browser(root, browser_exe):
    handler = functools.partial(QuietHandler, directory=str(root))
    with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
        url = f"http://127.0.0.1:{server.server_port}/"
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            with sync_playwright() as playwright:
                browser = playwright.chromium.launch(
                    executable_path=browser_exe,
                    args=["--enable-webgl", "--use-gl=angle",
                          "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
                )
                try:
                    context = browser.new_context(viewport={"width": 960, "height": 660},
                                                  service_workers="block")
                    context.route("**/*", lambda route: route.continue_()
                                  if route.request.url.startswith(url) else route.abort())
                    context.add_init_script(DRAW_PROBE)
                    page = context.new_page()
                    errors = []
                    page.on("pageerror", lambda error: errors.append(str(error)))
                    page.goto(url, wait_until="domcontentloaded", timeout=30000)
                    page.locator("#play").click(timeout=15000)
                    page.wait_for_function("""() => {
                        const status = document.getElementById('status');
                        return status.hidden && document.activeElement.id === 'canvas'
                            && window.__bellrootQaDraws > 20;
                    }""", timeout=120000)
                    first = page.evaluate("window.__bellrootQaDraws")
                    page.wait_for_function("n => window.__bellrootQaDraws > n + 20",
                                           arg=first, timeout=15000)
                    if errors:
                        raise RuntimeError(str(errors))
                    print("C02_BROWSER_BOOT_PASS: exact isolated pack, focused canvas, continuing draw calls",
                          flush=True)
                except Exception:
                    try:
                        print(page.locator("#status").inner_text(timeout=3000)[:500], flush=True)
                    except Exception:
                        pass
                    raise
                finally:
                    browser.close()
        finally:
            server.shutdown()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path)
    parser.add_argument("commit")
    parser.add_argument("pack_sha256")
    parser.add_argument("wasm_sha256")
    parser.add_argument("--browser-exe")
    args = parser.parse_args()
    if not re.fullmatch(r"[0-9a-f]{40}", args.commit) or not re.fullmatch(
            r"[0-9a-fA-F]{64}", args.pack_sha256):
        parser.error("commit and pack_sha256 must be complete hexadecimal digests")
    if not re.fullmatch(r"[0-9a-fA-F]{64}", args.wasm_sha256):
        parser.error("wasm_sha256 must be a complete hexadecimal digest")
    validate_bundle(args.export, args.commit, args.pack_sha256.lower(), args.wasm_sha256.lower())
    check_browser(args.export, args.browser_exe)
