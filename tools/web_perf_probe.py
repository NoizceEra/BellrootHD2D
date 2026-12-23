#!/usr/bin/env python3
"""First-visit timing and draw-call probe for a locally served web export.

Desktop emulation only: a fresh Chromium profile on a real desktop GPU. It
does not stand in for a phone. Serve build/web on localhost first:
  python -m http.server 8765 --bind 127.0.0.1 --directory build/web
  python tools/web_perf_probe.py --gpu nvidia --out D:/tmp/perf/run1
  ... --click 320,333 --click 640,360 --walk d,s,a,w   (menu clicks, then hold keys)
--device phone-land / phone-port emulate a touch phone's viewport, pixel
ratio and user agent. --click x,y (CSS px, repeatable) presses on-canvas
buttons after the load settles, measuring stalls and draws after each.
"""
import argparse, io, json, shutil, tempfile, time
from pathlib import Path
from urllib.parse import urlsplit
from playwright.sync_api import sync_playwright

PROBE = """
(() => {
  const P = window.__perf = {gaps: [], draws: 0, frames: [], programs: 0, links: [], errors: []};
  const G = window.WebGL2RenderingContext && WebGL2RenderingContext.prototype;
  if (G) {
    for (const name of ['drawArrays','drawElements','drawArraysInstanced','drawElementsInstanced','drawRangeElements']) {
      const f = G[name];
      G[name] = function(...a) { P.draws++; return f.apply(this, a); };
    }
    const link = G.linkProgram;
    G.linkProgram = function(p) { P.programs++; P.links.push(Math.round(performance.now())); return link.call(this, p); };
    // Time spent blocked in shader calls (ANGLE translates and compiles HLSL here).
    P.gl_ms = {};
    for (const name of ['compileShader','linkProgram','getProgramParameter','getShaderParameter','getUniformLocation','getUniformBlockIndex','texImage2D','texImage3D','compressedTexImage2D','compressedTexImage3D','texSubImage3D','bufferData','drawElements','drawArrays','drawElementsInstanced','drawArraysInstanced']) {
      const f = G[name];
      if (!f) continue;
      G[name] = function(...a) {
        const t = performance.now(); const r = f.apply(this, a);
        P.gl_ms[name] = (P.gl_ms[name] || 0) + performance.now() - t; return r;
      };
    }
  }
  let last = performance.now(), seen = 0;
  const tick = now => {
    const dt = now - last; last = now;
    if (dt > 250) P.gaps.push([Math.round(now), Math.round(dt)]);
    P.frames.push([Math.round(now), P.draws - seen, Math.round(dt * 10) / 10]);
    if (P.frames.length > 600) P.frames.shift();
    seen = P.draws;
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
})();
"""

DEVICES = {
    "desktop": dict(viewport={"width": 1280, "height": 720}, device_scale_factor=1),
    "phone-land": dict(viewport={"width": 844, "height": 390}, device_scale_factor=3, is_mobile=True, has_touch=True,
                       user_agent="Mozilla/5.0 (Linux; Android 14; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0 Mobile Safari/537.36"),
    "phone-port": dict(viewport={"width": 390, "height": 844}, device_scale_factor=3, is_mobile=True, has_touch=True,
                       user_agent="Mozilla/5.0 (Linux; Android 14; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0 Mobile Safari/537.36"),
}
CARD = (239, 226, 195)  # scripts/warmup.gd loading card


def is_card(page):
    """True while the warm-up card covers the canvas (its corner is flat parchment)."""
    from PIL import Image
    shot = page.screenshot(clip={"x": 4, "y": 4, "width": 8, "height": 8}, timeout=300000)
    pixel = Image.open(io.BytesIO(shot)).convert("RGB").getpixel((4, 4))
    return all(abs(a - b) <= 6 for a, b in zip(pixel, CARD))


def settle(page, start_ms, quiet=8.0, cap=300.0):
    """Wait until no warm-up card and no frame gap over 250 ms for `quiet` seconds."""
    deadline = time.time() + cap
    card_gone, card_seen = None, False
    while time.time() < deadline:
        time.sleep(1.0)
        now = page.evaluate("performance.now()")
        if is_card(page):
            card_seen, card_gone = True, None
            continue
        if card_gone is None:
            card_gone = page.evaluate("performance.now()")
        last_gap = page.evaluate("__perf.gaps.length ? __perf.gaps.at(-1)[0] : 0")
        if now - max(last_gap, card_gone, start_ms) > quiet * 1000:
            break
    return card_seen, card_gone, time.time() >= deadline


def summary(page, start_ms, label):
    gaps = [g for g in page.evaluate("__perf.gaps") if g[0] > start_ms]
    frames = page.evaluate("__perf.frames.slice(-120)")
    draws = sorted(f[1] for f in frames)
    times = sorted(f[2] for f in frames)
    return {
        "label": label,
        "longest_stall_s": round(max((g[1] for g in gaps), default=0) / 1000, 2),
        "total_stall_s": round(sum(g[1] for g in gaps) / 1000, 2),
        "stalls_over_1s": sum(1 for g in gaps if g[1] > 1000),
        "last_stall_end_s": round((gaps[-1][0] - start_ms) / 1000, 2) if gaps else 0,
        "programs_linked": page.evaluate("__perf.programs"),
        "draws_per_frame_median": draws[len(draws) // 2] if draws else None,
        "frame_ms_median": times[len(times) // 2] if times else None,
        "frame_ms_p90": times[int(len(times) * 0.9)] if times else None,
    }


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--url", default="http://127.0.0.1:8765/index.html")
    ap.add_argument("--gpu", choices=("nvidia", "intel"), default="nvidia")
    ap.add_argument("--device", choices=DEVICES, default="desktop")
    ap.add_argument("--out", required=True, type=Path)
    ap.add_argument("--click", action="append", default=[])
    ap.add_argument("--walk", default="", help="keys held in turn for --walk-seconds each, after the clicks")
    ap.add_argument("--walk-seconds", type=float, default=6.0)
    ap.add_argument("--profile", type=Path, help="reuse a browser profile (repeat visit)")
    ap.add_argument("--mbps", type=float, default=0, help="throttle downloads (serve compressed for realism)")
    args = ap.parse_args()
    if urlsplit(args.url).hostname not in ("127.0.0.1", "localhost"):
        ap.error("localhost only")
    args.out.mkdir(parents=True, exist_ok=True)
    profile = args.profile or Path(tempfile.mkdtemp(prefix="bellroot-probe-", dir=args.out))
    flags = ["--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE 127.0.0.1, EXCLUDE localhost",  # never reach live servers
             "--use-angle=d3d11", "--enable-gpu", "--ignore-gpu-blocklist",
             "--force_high_performance_gpu" if args.gpu == "nvidia" else "--force_low_power_gpu"]
    result = {"device": args.device, "gpu_requested": args.gpu, "steps": []}
    with sync_playwright() as p:
        context = p.chromium.launch_persistent_context(str(profile), channel="chromium", headless=True,
                                                       args=flags, **DEVICES[args.device])
        context.add_init_script(PROBE)
        page = context.pages[0] if context.pages else context.new_page()
        page.set_default_timeout(600000)
        if args.mbps:
            cdp = context.new_cdp_session(page)
            cdp.send("Network.enable")
            cdp.send("Network.emulateNetworkConditions", {"offline": False, "latency": 40,
                     "downloadThroughput": args.mbps * 125000, "uploadThroughput": 1250000})
        log = []
        page.on("console", lambda m: log.append(f"{m.type}: {m.text}"))
        page.on("pageerror", lambda e: log.append(f"pageerror: {e}"))
        t0 = time.time()
        page.goto(args.url)
        result["renderer"] = page.evaluate("(()=>{const g=document.createElement('canvas').getContext('webgl2',{powerPreference:'high-performance'});const e=g.getExtension('WEBGL_debug_renderer_info');return e?g.getParameter(e.UNMASKED_RENDERER_WEBGL):''})()")
        page.evaluate("__perf.programs = 0")
        page.click("#play")
        start = page.evaluate("performance.now()")
        t_click = time.time()
        page.wait_for_function("document.getElementById('status').hidden && !document.getElementById('canvas').hidden", timeout=600000, polling=100)
        result["engine_started_s"] = round(time.time() - t_click, 2)
        card_seen, card_gone, capped = settle(page, start)
        result["warmup_card_seen"] = card_seen
        result["ready_s"] = round((card_gone - start) / 1000, 2) if card_gone else None
        result["gave_up"] = capped
        result["page_load_s"] = round(t_click - t0, 2)
        result["steps"].append(summary(page, start, "load"))
        page.screenshot(path=str(args.out / "0-load.png"))
        for n, spec in enumerate(args.click, 1):
            x, y = (float(v) for v in spec.split(",")[:2])
            mark = page.evaluate("performance.now()")
            if DEVICES[args.device].get("has_touch"):
                page.touchscreen.tap(x, y)
            else:
                page.mouse.click(x, y)
            settle(page, mark, quiet=6.0, cap=180.0)
            result["steps"].append(summary(page, mark, f"click {spec}"))
            page.screenshot(path=str(args.out / f"{n}-click.png"))
        for n, key in enumerate(filter(None, args.walk.split(",")), 1):
            mark = page.evaluate("performance.now()")
            page.keyboard.down(key)
            time.sleep(args.walk_seconds)
            page.keyboard.up(key)
            result["steps"].append(summary(page, mark, f"walk {key}"))
            page.screenshot(path=str(args.out / f"walk{n}.png"))
        result["link_times_s"] = [round((t - start) / 1000, 1) for t in page.evaluate("__perf.links")]
        result["gl_blocked_s"] = {k: round(v / 1000, 2) for k, v in page.evaluate("__perf.gl_ms").items() if v > 50}
        if "const laterPack = {" in page.content():   # it downloads after the game is up
            page.wait_for_function("performance.getEntriesByType('resource').some(e=>e.name.includes('packs/later-'))", timeout=600000, polling=250)
            time.sleep(3)
        later = page.evaluate("performance.getEntriesByType('resource').filter(e=>e.name.includes('packs/later-')).map(e=>e.responseEnd)")
        result["later_pack_arrived_s"] = round((later[0] - start) / 1000, 2) if later else None
        result["downloads"] = page.evaluate("performance.getEntriesByType('resource').filter(e=>/[.](pck|wasm)$/.test(e.name)).map(e=>[e.name.split('/').pop().slice(0,12),e.encodedBodySize,Math.round(e.responseEnd)])")
        result["transfer_bytes"] = page.evaluate("performance.getEntriesByType('resource').reduce((n,e)=>n+e.encodedBodySize,0)")
        (args.out / "console.log").write_text("\n".join(log), encoding="utf-8")
        context.close()
    if not args.profile:
        shutil.rmtree(profile, ignore_errors=True)
    (args.out / "result.json").write_text(json.dumps(result, indent=1), encoding="utf-8")
    print(json.dumps(result, indent=1))


if __name__ == "__main__":
    main()
