"""M29 public browser acceptance. Creates two isolated QA guest journeys.
Reports protocol evidence only; visual rendering and email delivery are separate gates.
Never writes tokens or complete network messages to evidence.
"""
import argparse, asyncio, json, time
from pathlib import Path
from playwright.async_api import async_playwright

OUT = Path(__file__).resolve().parents[1] / "build" / "qa" / "m29"
async def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--site", default="https://www.bellroot.fun")
    parser.add_argument("--budget", type=int, default=65)
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    stamp = str(int(time.time()))[-8:]
    results = [{"name": f"QA29{i}_{stamp}", "events": [], "errors": []} for i in range(2)]
    async with async_playwright() as pw:
        browser = await pw.chromium.launch(headless=True, executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe", args=["--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-extensions"])
        async def run(entry):
            ctx = await browser.new_context(viewport={"width":1180,"height":750})
            page = await ctx.new_page()
            def frame(raw):
                try:
                    data = json.loads(raw)
                    kind = data.get("type")
                    if kind in ("welcome","account_ready","character_created","character_selected","player_join","player_move","nearby_players","error","cloud_save_loaded","cloud_save_saved"):
                        if len(entry["events"]) < 300:
                            entry["events"].append({"type":kind,"code":data.get("code"),"name":(data.get("player") or {}).get("name"),"players":[p.get("name") for p in data.get("players",[]) if isinstance(p,dict)]})
                except (ValueError, TypeError, AttributeError):
                    pass
            page.on("websocket", lambda ws: ws.on("framereceived",frame) if "/world" in ws.url else None)
            page.on("pageerror", lambda _: entry["errors"].append("page_error"))
            try:
                await page.goto(args.site, wait_until="domcontentloaded", timeout=30000)
                await page.locator("#customize").click(timeout=10000)
                await page.locator("#player-name").fill(entry["name"])
                await page.locator("#play").click()
                await page.wait_for_function("() => !document.querySelector('#canvas').hidden && document.querySelector('#status').hidden", timeout=90000)
                entry["canvas_booted"] = True
                await page.screenshot(path=str(OUT / (entry["name"]+"_title.png")), timeout=15000)
                await page.mouse.click(290,499)
                await page.wait_for_timeout(1200)
                await page.screenshot(path=str(OUT / (entry["name"]+"_calling.png")), timeout=15000)
                await page.mouse.click(530,400)
                await page.wait_for_timeout(args.budget * 1000)
                await page.screenshot(path=str(OUT / (entry["name"]+"_world.png")), timeout=15000)
            except Exception as exc:
                entry["errors"].append(type(exc).__name__)
            return ctx
        contexts = await asyncio.gather(*(run(e) for e in results))
        for ctx in contexts:
            await ctx.close()
        await browser.close()
    for i, e in enumerate(results):
        kinds = {x["type"] for x in e["events"]}
        e["account_selected"] = "character_selected" in kinds
        other = results[1-i]["name"]
        e["peer_seen"] = any(x["name"] == other or other in x["players"] for x in e["events"])
    passed = all(e.get("canvas_booted") and e["account_selected"] and e["peer_seen"] for e in results)
    report = {"site":args.site,"passed":passed,"results":results}
    (OUT / "two_browser_report.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
    print("M29_BROWSER_PROTOCOL_PASS" if passed else "M29_BROWSER_PROTOCOL_OPEN", json.dumps(report), flush=True)
    return 0 if passed else 1

if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))
