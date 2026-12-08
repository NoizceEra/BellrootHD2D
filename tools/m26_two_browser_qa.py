#!/usr/bin/env python3
"""Two real browser sessions through Bellroot's production Godot entry.
Writes diagnostic evidence even when boot/presence assertions fail.
"""
import argparse
import base64
import json
import time
from pathlib import Path
from playwright.sync_api import sync_playwright

SITE = "https://www.bellroot.fun"
OUT = Path(__file__).resolve().parents[1] / "build" / "qa" / "m26"

def capture(page, path):
    try:
        client = page.context.new_cdp_session(page)
        result = client.send("Page.captureScreenshot", {"format": "png", "captureBeyondViewport": False})
        path.write_bytes(base64.b64decode(result["data"]))
        client.detach()
        return str(path)
    except Exception as exc:
        return "screenshot_error: " + str(exc)[:250]

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--site", default=SITE)
    parser.add_argument("--budget", type=int, default=95)
    parser.add_argument("--screenshots", action="store_true", help="Capture extra visual evidence (slow in software WebGL)")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    results = []
    with sync_playwright() as pw:
        browser = pw.chromium.launch(
            headless=True,
            executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
            args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--disable-extensions", "--no-first-run"]
        )
        contexts, pages = [], []
        try:
            for i in range(2):
                ctx = browser.new_context(viewport={"width": 1180, "height": 750})
                contexts.append(ctx)
                page = ctx.new_page()
                pages.append(page)
                entry = {"name": f"M26_GroveQA_{i+1}", "packets": [],
                         "sockets": [], "errors": [], "failed_requests": []}
                results.append(entry)
                page.on("pageerror", lambda error, e=entry: e["errors"].append(str(error)[:350]))
                page.on("console", lambda m, e=entry: e["errors"].append(m.text[:350]) if m.type == "error" else None)
                page.on("requestfailed", lambda r, e=entry: e["failed_requests"].append(r.url + " " + str(r.failure)))
                def ws_handler(ws, e=entry):
                    e["sockets"].append(ws.url)
                    def handle_frame(payload):
                        try:
                            data = json.loads(payload)
                            if data.get("type") in ("welcome", "player_join", "player_move", "player_leave", "position_ack", "error", "nearby_players"):
                                e["packets"].append({
                                    "type": data.get("type"), "id": data.get("id"),
                                    "code": data.get("code"), "name": (data.get("player") or {}).get("name"),
                                    "players": [p.get("name") for p in data.get("players", [])] if data.get("type") == "welcome" else []
                                })
                        except Exception:
                            pass
                    ws.on("framereceived", handle_frame)
                page.on("websocket", ws_handler)
                try:
                    page.goto(args.site, wait_until="domcontentloaded", timeout=30000)
                    page.locator("#player-name").fill(entry["name"], timeout=12000)
                    # M28 acceptance uses the server-authoritative movement
                    # preview needed for cooperative Bell and shared Sentinel.
                    page.locator("#grove-trials").check(timeout=12000)
                    entry["trials_enabled"] = True
                    page.locator("#play").click(timeout=12000)
                    entry["entry_clicked"] = True
                except Exception as exc:
                    entry["entry_error"] = str(exc)[:800]
                print("BROWSER_ENTRY", i + 1, json.dumps({k:entry.get(k) for k in ("entry_clicked","entry_error")}), flush=True)
            # Network activation is deliberately gated on starting a journey and
            # selecting a calling. A loaded canvas alone is not a joined player.
            for i, page in enumerate(pages):
                entry = results[i]
                if not entry.get("entry_clicked"):
                    continue
                try:
                    page.wait_for_function(
                        "() => { const c=document.querySelector('#canvas'), s=document.querySelector('#status'); return c && !c.hidden && s && s.hidden && c.width>0; }",
                        timeout=120000)
                    # Fixed 1180x750 acceptance viewport. The title screen's
                    # New Journey button is at x=180..413, y=480..518.
                    page.mouse.click(290, 499)
                    page.wait_for_timeout(900)
                    if args.screenshots:
                        entry["calling_screen"] = capture(page, OUT / f"calling_{i+1}.png")
                    # First calling card occupies x=425..640, y=240..556 at 1180x750.
                    # Clicking x=200 hits the dimmed title screen and never joins.
                    page.mouse.click(530, 400)
                    entry["calling_clicked"] = True
                    print("BROWSER_CALLING", i + 1, "selected first calling card", flush=True)
                except Exception as exc:
                    entry["calling_error"] = str(exc)[:900]
                    print("BROWSER_CALLING_ERROR", i + 1, entry["calling_error"], flush=True)
            deadline = time.monotonic() + args.budget
            while time.monotonic() < deadline:
                if all(any(p["type"] == "welcome" for p in e["packets"]) for e in results):
                    break
                time.sleep(1)
            for i, page in enumerate(pages):
                e = results[i]
                try:
                    e["browser_state"] = page.evaluate("""() => ({
                        title: document.title,
                        canvas: (() => {const c=document.querySelector('#canvas');return c ? {width:c.width,height:c.height,hidden:c.hidden} : null})(),
                        loading: (() => {const s=document.querySelector('#status');return s ? {hidden:s.hidden,title:document.querySelector('#status-title')?.textContent,message:document.querySelector('#status-message')?.textContent} : null})(),
                        landingHidden: document.querySelector('#landing')?.hidden
                    })""")
                except Exception as exc:
                    e["state_error"] = str(exc)[:500]
                if args.screenshots:
                    e["screenshot"] = capture(page, OUT / f"browser_{i+1}.png")
            joined = all(any(p["type"] == "welcome" for p in e["packets"]) for e in results)
            # Prove two-way visibility using exact other-client names, not merely
            # an unrelated join event or a loaded canvas.
            seen = all(any(
                (p["type"] == "player_join" and p.get("name") == results[1-i]["name"])
                or (p["type"] == "welcome" and results[1-i]["name"] in p.get("players", []))
                for p in entry["packets"]) for i, entry in enumerate(results))
            report = {"site":args.site,"joined":joined,"presence_seen":seen,"results":results}
            (OUT / "two_browser_report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
            print("TWO_BROWSER_GODOT_REPORT", json.dumps(report), flush=True)
            if joined and seen:
                print("TWO_BROWSER_SHARED_WORLD_PASS", flush=True)
            elif joined:
                print("TWO_BROWSER_WORLD_JOIN_PASS_PRESENCE_UNCONFIRMED", flush=True)
            else:
                raise RuntimeError("Real Godot browser clients did not both join the shared world; inspect persisted browser report")
        finally:
            for ctx in contexts:
                try: ctx.close()
                except Exception: pass
            browser.close()

if __name__ == "__main__":
    main()
