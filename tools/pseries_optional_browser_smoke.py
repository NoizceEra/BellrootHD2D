"""Exercise the actual optional-pack runtime in a minimal Godot Web export.
No production authentication, saves, endpoints, or full-game FPS claim.
"""
import functools, json, os, shutil, subprocess, threading
from pathlib import Path
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parents[1]
qa=root/"build/qa"/os.environ.get("BELLROOT_PACK_QA_DIR","pseries4")
project=qa/"browser-project"
out=qa/"browser-web"
project.mkdir(exist_ok=True);out.mkdir(exist_ok=True)
for filename in ("optional_packs.gd","pixelfx.gd"):
    shutil.copyfile(root/"scripts"/filename,project/filename)
(project/"scripts").mkdir(exist_ok=True)
shutil.copyfile(root/"scripts/pack_catalog.gd",project/"scripts/pack_catalog.gd")
shutil.copytree(qa/"packs",out/"packs",dirs_exist_ok=True)
manifest=json.loads((out/"packs/manifest.json").read_text())
(project/"project.godot").write_text('config_version=5\n[application]\nconfig/name="Bellroot Optional QA"\nrun/main_scene="res://qa.tscn"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',encoding="utf8")
(project/"qa.tscn").write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://qa.gd" id="1"]\n[node name="QA" type="Node"]\nscript=ExtResource("1")\n',encoding="utf8")
(project/"qa.gd").write_text("""extends Node
const Packs=preload("res://optional_packs.gd")
const Fx=preload("res://pixelfx.gd")
var manifest:Dictionary=JSON.parse_string('MANIFEST')
func wait_pack(p:Node,id:String)->void:
	for i in 1000:
		if p.state(id)!="loading":
			return
		await get_tree().create_timer(.02).timeout
func _ready()->void:
	var origin:=str(JavaScriptBridge.eval("location.origin"))
	var p:=Packs.new()
	add_child(p)
	p.cache_prefix="qa_web_"
	p.configure(origin+"/bad",manifest)
	p.request_pack("fog")
	await wait_pack(p,"fog")
	var rejected:=p.state("fog")=="failed" and not Fx.has_sheet("optional/fog")
	p.base=origin+"/packs"
	p.retry_at.fog=0
	p.request_pack("fog")
	await wait_pack(p,"fog")
	var fx:=Fx.new()
	fx.setup("optional/fog",{"height":4.4})
	var rendered:=not fx.frames.is_empty() and fx._sprite.texture!=null
	fx.free()
	var deferred:=not Fx.has_sheet("optional/falling-leaves")
	p.request_pack("falling-leaves")
	await wait_pack(p,"falling-leaves")
	var cache:=Packs.new()
	add_child(cache)
	cache.cache_prefix=p.cache_prefix
	cache.configure(origin+"/missing",manifest)
	cache.request_pack("fog")
	var report:Dictionary={"corrupt_rejected":rejected,"texture_created":rendered,"independent":deferred,"both_ready":p.state("fog")=="ready" and p.state("falling-leaves")=="ready","cache_hit":cache.cache_hits==1,"downloaded_bytes":p.downloaded_bytes}
	JavaScriptBridge.eval("window.__bellrootOptionalResult="+JSON.stringify(report))
""".replace("MANIFEST",json.dumps(manifest,separators=(",",":"))),encoding="utf8")
(project/"export_presets.cfg").write_text('[preset.0]\nname="Web"\nplatform="Web"\nrunnable=true\nexport_filter="all_resources"\nexport_path="index.html"\n[preset.0.options]\nvariant/thread_support=false\n',encoding="utf8")
godot=os.environ["BELLROOT_GODOT"]
subprocess.run([godot,"--headless","--path",str(project),"--editor","--import"],check=True)
subprocess.run([godot,"--headless","--path",str(project),"--export-release","Web",str(out/"index.html")],check=True)
class Handler(SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path.startswith("/bad/"):
            filename=self.path.split("/")[-1]
            if filename!=manifest["fog"]["file"]:
                self.send_error(404);return
            data=(out/"packs"/filename).read_bytes()
            self.send_response(200);self.send_header("Content-Length",str(len(data)));self.end_headers()
            self.wfile.write(bytes([data[0]^1])+data[1:]);return
        super().do_GET()
server=ThreadingHTTPServer(("127.0.0.1",0),functools.partial(Handler,directory=str(out)))
threading.Thread(target=server.serve_forever,daemon=True).start()
try:
    with sync_playwright() as pw:
        browser=pw.chromium.launch(executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True,args=["--use-angle=swiftshader","--enable-unsafe-swiftshader","--disable-gpu-sandbox"])
        page=browser.new_page()
        page.on("console",lambda msg: print("BROWSER",msg.type,msg.text[:250],flush=True) if msg.type=="error" else None)
        page.goto(f"http://127.0.0.1:{server.server_port}/index.html")
        page.wait_for_function("window.__bellrootOptionalResult !== undefined",timeout=90000)
        report=page.evaluate("window.__bellrootOptionalResult")
        print("BROWSER_OPTIONAL_REPORT",json.dumps(report),flush=True)
        assert all(report[k] for k in ("corrupt_rejected","texture_created","independent","both_ready","cache_hit"))
        (qa/"browser.json").write_text(json.dumps(report),encoding="utf8")
        browser.close()
finally:
    server.shutdown();server.server_close()
