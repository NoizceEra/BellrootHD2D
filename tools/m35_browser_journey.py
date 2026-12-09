"""Actual exported Godot Web client, isolated local HTTPS, synthetic auth.
Does not send credentials or write production data. Viewport emulation != physical devices.
"""
import argparse, asyncio, base64, datetime, ipaddress, json, os, subprocess, tempfile, time
from pathlib import Path
from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.x509.oid import NameOID
from playwright.async_api import async_playwright

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"build/qa"/os.environ.get("BELLROOT_BROWSER_QA_DIR","m35")
def certs(folder):
    key=rsa.generate_private_key(public_exponent=65537,key_size=2048)
    name=x509.Name([x509.NameAttribute(NameOID.COMMON_NAME,"localhost")])
    now=datetime.datetime.now(datetime.timezone.utc)
    cert=x509.CertificateBuilder().subject_name(name).issuer_name(name).public_key(key.public_key()).serial_number(x509.random_serial_number()).not_valid_before(now-datetime.timedelta(minutes=1)).not_valid_after(now+datetime.timedelta(hours=2)).add_extension(x509.SubjectAlternativeName([x509.DNSName("localhost"),x509.IPAddress(ipaddress.ip_address("127.0.0.1"))]),critical=False).sign(key,hashes.SHA256())
    k,c=folder/"key.pem",folder/"cert.pem"
    k.write_bytes(key.private_bytes(serialization.Encoding.PEM,serialization.PrivateFormat.PKCS8,serialization.NoEncryption()))
    c.write_bytes(cert.public_bytes(serialization.Encoding.PEM))
    return k,c
async def main(args,origin):
    results=[]
    async with async_playwright() as p:
        browser=await p.chromium.launch(headless=not args.headed,executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",args=["--ignore-certificate-errors","--disable-extensions","--no-first-run","--enable-unsafe-swiftshader"])
        contexts=[]
        async def run(name,viewport,mobile=False):
            context=await browser.new_context(viewport={"width":viewport[0],"height":viewport[1]},ignore_https_errors=True,is_mobile=mobile,has_touch=mobile,device_scale_factor=1)
            contexts.append(context)
            await context.route("**/*",lambda route: route.continue_() if route.request.url.startswith(origin+"/") else route.abort())
            page=await context.new_page()
            entry={"name":name,"viewport":viewport,"quality":args.quality,"stage":"navigate","packets":[],"errors":[]}
            results.append(entry)
            def frame(raw):
                try:
                    m=json.loads(raw)
                    t=m.get("type")
                    if t in ["welcome","account_ready","character_created","character_selected","player_join","player_moves","progression_state","save_state","save_ok","living_state","error"]:
                        if len(entry["packets"])<350:
                            entry["packets"].append({"type":t,"code":m.get("code"),"name":(m.get("player") or {}).get("name"),"features":m.get("features",[]) if t=="welcome" else [],"players":[q.get("name") for q in m.get("players",[]) if isinstance(q,dict)] if t=="welcome" else []})
                except (ValueError,TypeError,AttributeError):
                    pass
            page.on("websocket",lambda ws: ws.on("framereceived",frame) if ws.url.startswith(origin.replace("https:","wss:")) else None)
            page.on("pageerror",lambda _:entry["errors"].append("page_error"))
            async def snap(label):
                cdp=await context.new_cdp_session(page)
                png=await cdp.send("Page.captureScreenshot",{"format":"png","captureBeyondViewport":False})
                (OUT/(name+"_"+label+".png")).write_bytes(base64.b64decode(png["data"]))
                await cdp.detach()
            try:
                await page.goto(origin+"/",wait_until="domcontentloaded",timeout=30000)
                await snap("landing")
                entry["stage"]="customize"
                await page.locator("#customize").click(timeout=10000)
                await page.locator("#player-name").fill(name)
                await page.locator("#quality").select_option(args.quality)
                boot_started=time.monotonic()
                await page.locator("#play").click()
                entry["stage"]="engine_boot"
                print("M35_BROWSER_STAGE",name,entry["stage"],flush=True)
                await page.locator("#canvas").wait_for(state="visible",timeout=args.boot_timeout*1000)
                await page.locator("#status").wait_for(state="hidden",timeout=args.boot_timeout*1000)
                entry["boot_seconds"]=round(time.monotonic()-boot_started,3)
                await page.wait_for_timeout(1800)
                await snap("title")
                entry["canvas_booted"]=True
                if mobile:
                    entry["stage"]="mobile_viewport_boot"
                    return page,entry
                entry["stage"]="calling"
                # Coordinates are proportional to the desktop viewport. Actual captures
                # retained for diagnosis; no synthetic injection into the Godot game.
                await page.mouse.click(viewport[0]*args.new_x,viewport[1]*args.new_y)
                await page.wait_for_timeout(1000)
                await snap("calling")
                await page.mouse.click(viewport[0]*args.class_x,viewport[1]*args.class_y)
                entry["stage"]="character_selection"
                for _ in range(60):
                    if any(m["type"]=="character_selected" for m in entry["packets"]):break
                    await page.wait_for_timeout(1000)
                await snap("world")
                entry["account_selected"]=any(m["type"]=="character_selected" for m in entry["packets"])
                entry["living_state"]=any(m["type"]=="living_state" for m in entry["packets"])
                entry["stage"]="world" if entry["account_selected"] else "character_selection_open"
            except Exception as exc:
                entry["errors"].append(type(exc).__name__)
                try:
                    entry["dom"]=await page.evaluate("() => ({canvas:!document.querySelector('#canvas').hidden,status:document.querySelector('#status').hidden,title:document.querySelector('#status-title').textContent})")
                except Exception:pass
                try:await snap("failure")
                except Exception:pass
                print("M35_BROWSER_STAGE_FAILED",name,entry["stage"],type(exc).__name__,flush=True)
            return page,entry
        try:
            a,one=await run("QA35_Moss",(1180,750))
            if one.get("account_selected"):
                b,two=await run("QA35_Fern",(1180,750))
                await b.wait_for_timeout(2500)
                for e,other in [(one,"QA35_Fern"),(two,"QA35_Moss")]:
                    e["peer_seen"]=any(m.get("name")==other or other in m.get("players",[]) for m in e["packets"])
                if two.get("account_selected"):
                    # Drive the actual canvas with a movement key and observe network snapshots.
                    await b.keyboard.down("d")
                    await b.wait_for_timeout(1000)
                    await b.keyboard.up("d")
                    await b.wait_for_timeout(1000)
                    one["remote_movement_seen"]=any(m["type"]=="player_moves" for m in one["packets"])
                await b.context.close()
            await a.context.close()
            if not args.skip_mobile:await run("QA35_Mobile",(390,844),True)
        finally:
            for c in contexts:
                try:await c.close()
                except Exception:pass
            await browser.close()
    report={"local_synthetic_auth":True,"physical_device":False,"results":results}
    (OUT/"browser_journey.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
    print("M35_BROWSER_REPORT",json.dumps([{k:v for k,v in r.items() if k!="packets"} for r in results]),flush=True)
    return 0 if len(results)>=2 and all(r.get("canvas_booted") for r in results) and all(r.get("account_selected") and r.get("peer_seen") and r.get("living_state") for r in results if r["name"]!="QA35_Mobile") and results[0].get("remote_movement_seen") else 1
if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--web",type=Path,required=True)
    parser.add_argument("--boot-timeout",type=int,default=100)
    parser.add_argument("--headed",action="store_true")
    parser.add_argument("--quality",choices=("auto","lite"),default="auto")
    parser.add_argument("--skip-mobile",action="store_true")
    parser.add_argument("--new-x",type=float,default=.25)
    parser.add_argument("--new-y",type=float,default=.63)
    parser.add_argument("--class-x",type=float,default=.15)
    parser.add_argument("--class-y",type=float,default=.52)
    args=parser.parse_args()
    OUT.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="bellroot-m35-local-") as temp:
        key,cert=certs(Path(temp))
        host=subprocess.Popen(["node",str(ROOT/"tools/m35_local_browser_host.js"),str(args.web.resolve()),str(key),str(cert)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        try:
            line=host.stdout.readline().strip()
            if not line.startswith("M35_LOCAL_BROWSER_HOST "):raise RuntimeError("Local host failed: "+line[:200])
            origin=line.split(" ")[1]
            raise SystemExit(asyncio.run(main(args,origin)))
        finally:
            host.terminate()
            try:host.wait(timeout=5)
            except subprocess.TimeoutExpired:host.kill();host.wait()
