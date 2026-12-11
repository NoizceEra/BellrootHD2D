#!/usr/bin/env python3
"""Disposable real-Godot Web save probe; no live connections or save injection."""
import argparse, functools, http.server, json, os, shutil, subprocess, tempfile, threading, time
from urllib.parse import urlsplit
from pathlib import Path
from playwright.sync_api import sync_playwright
from renaissance_browser_journey import READ_SAVE
from m25_browser_smoke import QuietHandler

ROOT=Path(__file__).resolve().parents[1]
PROJECT='''config_version=5
[application]
config/name="Bellroot Web Save Probe"
run/main_scene="res://probe.tscn"
[display]
window/size/viewport_width=320
window/size/viewport_height=200
[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/vram_compression/import_etc2_astc=true
'''
SCENE='''[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://probe.gd" id="1"]
[node name="Probe" type="Control"]
script = ExtResource("1")
'''
GDSCRIPT='''extends Control
const Store=preload("res://save_store.gd")
const PATH="user://save.json"
func _ready():
	var b:=Button.new()
	b.text="Save checkpoint"
	b.position=Vector2(10,10)
	b.size=Vector2(250,80)
	add_child(b)
	b.pressed.connect(_save)
	var old:=Store.read(PATH)
	JavaScriptBridge.eval("window.probeLoaded="+JSON.stringify(old.get("saved_at",0)))
func _save():
	var previous:=Store.read(PATH)
	var n:=int(previous.get("saved_at",0))+1
	var data:Dictionary={"class":"bellstaff","level":1,"xp":0,"flags":{"coins":40},"pos":[float(n),2.0],"saved_at":n}
	var ok:=Store.write(PATH,data)
	JavaScriptBridge.eval("window.probeSaved="+str(n if ok else -1))
'''
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument("--godot",required=True,type=Path)
 p.add_argument("--out",required=True,type=Path)
 args=p.parse_args()
 args.out=args.out.resolve()
 args.out.mkdir(parents=True,exist_ok=True)
 result={"checks":[],"errors":[]}
 with tempfile.TemporaryDirectory(prefix="bellroot-save-probe-",dir=ROOT/"build") as tmp:
  root=Path(tmp); project=root/"project";project.mkdir();site=root/"site";site.mkdir()
  for name,content in [("project.godot",PROJECT),("probe.tscn",SCENE),("probe.gd",GDSCRIPT)]:
   (project/name).write_text(content,encoding="utf-8")
  shutil.copyfile(ROOT/"scripts/save_store.gd",project/"save_store.gd")
  preset=(ROOT/"export_presets.cfg").read_text(encoding="utf-8")
  preset="\n".join(line.split("=")[0]+'=""' if line.startswith(("include_filter=","exclude_filter=","html/custom_html_shell=")) else line for line in preset.splitlines())
  preset=preset.replace('export_path="build/web/index.html"','export_path="../site/index.html"').replace('html/export_icon=true','html/export_icon=false')
  (project/"build/web").mkdir(parents=True)
  templates=Path(os.environ["APPDATA"])/"Godot/export_templates/4.7.2.stable"
  for mode in ("debug","release"):
   template=templates/f"web_nothreads_{mode}.zip"
   assert template.is_file(), template
   preset=preset.replace(f'custom_template/{mode}=""',f'custom_template/{mode}="{template.as_posix()}"')
  (project/"export_presets.cfg").write_text(preset+"\n",encoding="utf-8")
  for command in [[str(args.godot),"--headless","--path",str(project),"--editor","--import"],[str(args.godot),"--headless","--path",str(project),"--verbose","--export-release","Web",str(project/"build/web/index.html")]]:
   with (args.out/"export.log").open("a",encoding="utf-8") as log:
    subprocess.run(command,check=True,stdout=log,stderr=subprocess.STDOUT,timeout=90)
  for f in (project/"build/web").iterdir():
   if f.is_file():shutil.copyfile(f,site/f.name)
  shutil.copyfile(ROOT/"web/favicon.ico",site/"favicon.ico")
  server=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(QuietHandler,directory=str(site)))
  threading.Thread(target=server.serve_forever,daemon=True).start()
  url=f"http://127.0.0.1:{server.server_port}/index.html"
  try:
   with sync_playwright() as pw:
    profile=root/"profile"
    def launch():
     ctx=pw.chromium.launch_persistent_context(str(profile),executable_path=r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",headless=True,viewport={"width":320,"height":200},args=["--enable-unsafe-swiftshader","--use-angle=swiftshader","--disable-extensions"])
     origin=urlsplit(url).netloc
     def route(r):
      if urlsplit(r.request.url).netloc==origin:r.continue_()
      else:result["errors"].append("blocked external request");r.abort()
     ctx.route("**/*",route)
     ctx.route_web_socket("**/*",lambda ws:ws.close())
     page=ctx.pages[0]
     page.on("response",lambda r:result["errors"].append(f"HTTP {r.status}: {urlsplit(r.url).path}") if r.status>=400 else None)
     page.on("requestfailed",lambda r:result["errors"].append(str(r.failure)+": "+urlsplit(r.url).path))
     page.on("pageerror",lambda e:result["errors"].append(str(e)))
     page.on("console",lambda m:result["errors"].append(m.text) if m.type=="error" else None)
     page.goto(url,wait_until="domcontentloaded")
     page.wait_for_function("typeof window.probeLoaded==='number'",timeout=45000)
     return ctx,page
    def persisted(page,n):
     deadline=time.monotonic()+15
     while time.monotonic()<deadline:
      data=page.evaluate(READ_SAVE)
      if data and data["saved_at"]==n and data["pos"]==[n,2]:return True
      page.wait_for_timeout(250)
     return False
    ctx,page=launch()
    try:
     assert page.evaluate("window.probeLoaded")==0
     for n in [1,2,3]:
      page.mouse.click(100,45,delay=200)
      page.wait_for_function("(n)=>window.probeSaved===n",arg=n,timeout=10000)
      assert persisted(page,n),f"checkpoint {n} not in IndexedDB"
      result["checks"].append(f"actual Web button {n}: durable checkpoint")
      print("PASS",result["checks"][-1],flush=True)
    finally:ctx.close()
    ctx,page=launch()
    try:
     assert page.evaluate("window.probeLoaded")==3,"latest checkpoint not restored by Godot"
     page.mouse.click(100,45,delay=200)
     page.wait_for_function("window.probeSaved===4",timeout=10000)
     assert persisted(page,4)
     result["checks"].append("browser close/reopen restored third checkpoint, fourth persisted")
     assert not result["errors"],result["errors"]
     result["pass"]=True
    finally:ctx.close()
  finally:
   server.shutdown();server.server_close()
   (args.out/"result.json").write_text(json.dumps(result,indent=2),encoding="utf-8")
 print("WEB_SAVE_PERSISTENCE_PROBE_PASS",flush=True)

if __name__=="__main__":main()
