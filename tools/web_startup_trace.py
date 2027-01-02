"""Opt-in, isolated loopback-only startup boundary trace for an official Web export.

Never edits or publishes any artifact. Only an in-memory index.js response gets
explicit timing calls; original hashes are checked before and after. Not a
performance acceptance benchmark (instrumentation changes timing). No network
outside loopback, user profile, account, saves or telemetry service.
"""
from __future__ import annotations

import argparse
import functools
import hashlib
import http.server
import json
import ctypes
from pathlib import Path
import threading
import sys
import time
from urllib.parse import urlsplit

TRACE = "globalThis.__bellrootStartupTrace"

def mark(name):
    return f'{TRACE}.mark("{name}");'

# Exact generated Godot 4.7.2 export anchors. Fail closed on drift, do not
# guess a new template's boundaries. SHA is supplied by the caller.
ANCHORS = (
    ("WebAssembly.instantiateStreaming(Promise.resolve(r), imports).then(done);",
     mark("wasm:browser_streaming:begin") + "WebAssembly.instantiateStreaming(Promise.resolve(r), imports).then(done);"),
    ("WebAssembly.instantiate(buffer, imports).then(done);",
     mark("wasm:browser_arraybuffer:begin") + "WebAssembly.instantiate(buffer, imports).then(done);"),
    ("onSuccess(result['instance'], result['module']);",
     mark("wasm:browser_api:resolved") + "onSuccess(result['instance'], result['module']);"),
    ("var wasmExports;wasmExports=await (createWasm());run();",
     "var wasmExports;" + mark("wasm:create:begin") + "wasmExports=await (createWasm());" + mark("wasm:create:end") + mark("runtime:run:begin") + "run();" + mark("runtime:run:returned")),
    ("initRuntime();preMain();readyPromiseResolve?.(Module);",
     mark("runtime:init:begin") + "initRuntime();preMain();" + mark("runtime:init:end") + "readyPromiseResolve?.(Module);"),
    ("Godot(me.config.getModuleConfig(loadPath, cloned)).then(function (module) {",
     mark("module:factory:begin") + "Godot(me.config.getModuleConfig(loadPath, cloned)).then(function (module) {" + mark("module:factory:resolved")),
    ("module['initFS'](paths).then(function (err) {",
     mark("vfs:init:begin") + "module['initFS'](paths).then(function (err) {" + mark("vfs:init:resolved")),
    ("for (const file of preloader.preloadedFiles) {",
     mark("vfs:preload:begin") + "for (const file of preloader.preloadedFiles) {"),
    ("preloader.preloadedFiles.length = 0; // Clear memory",
     mark("vfs:preload:end") + "preloader.preloadedFiles.length = 0; // Clear memory"),
    ("me.rtenv['callMain'](me.config.args);",
     mark("engine:callMain:begin") + "me.rtenv['callMain'](me.config.args);" + mark("engine:callMain:returned")),
    ("startGame: function (override) {",
     "startGame: function (override) {" + mark("engine:startGame:begin")),
    ("var ctx=webGLContextAttributes.majorVersion>1?canvas.getContext(\"webgl2\",webGLContextAttributes):canvas.getContext(\"webgl\",webGLContextAttributes);",
     mark("gl:context:begin") + "var ctx=webGLContextAttributes.majorVersion>1?canvas.getContext(\"webgl2\",webGLContextAttributes):canvas.getContext(\"webgl\",webGLContextAttributes);" + mark("gl:context:returned")),
    ("GLctx.createShader(shaderType)", f'{TRACE}.shaderCreated(shaderType,()=>GLctx.createShader(shaderType))'),
    ("GLctx.shaderSource(GL.shaders[shader],source)", f'{TRACE}.source(GL.shaders[shader],source,()=>GLctx.shaderSource(GL.shaders[shader],source))'),
    ("GLctx.attachShader(GL.programs[program],GL.shaders[shader])", f'{TRACE}.attach(GL.programs[program],GL.shaders[shader],()=>GLctx.attachShader(GL.programs[program],GL.shaders[shader]))'),
    ("GLctx.compileShader(GL.shaders[shader])", f'{TRACE}.timed("compileShader",()=>GLctx.compileShader(GL.shaders[shader]),null,GL.shaders[shader])'),
    ("GLctx.linkProgram(program);", f'{TRACE}.link(program,()=>GLctx.linkProgram(program));'),
    ("GLctx.getProgramParameter(program,pname)", f'{TRACE}.timed("getProgramParameter",()=>GLctx.getProgramParameter(program,pname),pname,program)'),
    ("GLctx.getShaderParameter(GL.shaders[shader],pname)", f'{TRACE}.timed("getShaderParameter",()=>GLctx.getShaderParameter(GL.shaders[shader],pname),pname,GL.shaders[shader])'),
    ("GLctx.drawElements(mode,count,type,indices)", f'{TRACE}.draw(()=>GLctx.drawElements(mode,count,type,indices))'),
    ("GLctx.drawArrays(mode,first,count)", f'{TRACE}.draw(()=>GLctx.drawArrays(mode,first,count))'),
    ("GLctx.drawElementsInstanced(mode,count,type,indices,primcount)", f'{TRACE}.draw(()=>GLctx.drawElementsInstanced(mode,count,type,indices,primcount))'),
    ("GLctx.drawArraysInstanced(mode,first,count,primcount)", f'{TRACE}.draw(()=>GLctx.drawArraysInstanced(mode,first,count,primcount))'),
)

# Install only in a Playwright-owned fresh context before the page loads.
# No storage writes, fetch, extra GL context, or GPU synchronization.
INIT = r'''(() => {
  const events = [], longtasks = [], totals = Object.create(null);
  const phaseTotals=Object.create(null),slowCalls=[],programLinks=[];
  const ids=new WeakMap(),shaderMeta=new WeakMap(),attachments=new WeakMap();
  let nextId=1,linkRecordsOmitted=0;
  function objectId(obj) {
    if(!obj || (typeof obj!=='object' && typeof obj!=='function')) return null;
    if(!ids.has(obj)) ids.set(obj,nextId++);
    return ids.get(obj);
  }
  // Bounded sampled FNV1a of UTF-16 code units. Not a cryptographic digest
  // and not exact attribution to a Godot material. Never retain shader code.
  function fingerprint(src) {
    let hash=2166136261, n=Math.min(src.length,1024);
    for(let i=0;i<n;i++) hash=Math.imul(hash^src.charCodeAt(n===1?0:Math.floor(i*(src.length-1)/(n-1))),16777619);
    return (hash>>>0).toString(16).padStart(8,'0');
  }
  function shaderCreated(type,fn) {
    const shader=fn();
    if(!stopped && objectId(shader)!==null)shaderMeta.set(shader,{shader_type:Number.isInteger(type)?type:null,source_length:null,fingerprint:null});
    return shader;
  }
  function source(shader,src,fn) {
    const result=fn();
    if(!stopped && objectId(shader)!==null && typeof src==='string'){
      const meta=shaderMeta.get(shader)||{shader_type:null};
      shaderMeta.set(shader,{...meta,source_length:src.length,fingerprint:fingerprint(src)});
    }
    return result;
  }
  function attach(program,shader,fn) {
    const result=fn();
    if(!stopped && objectId(program)!==null && objectId(shader)!==null){
      if(!attachments.has(program))attachments.set(program,new Set());
      const set=attachments.get(program);if(set.size<64)set.add(shader);
    }
    return result;
  }
  function link(program,fn) {
    if(stopped)return fn();
    const id=objectId(program),at=phase(),t=performance.now();
    const shaders=Array.from(attachments.get(program)||[],shader=>({shader_id:objectId(shader),...(shaderMeta.get(shader)||{shader_type:null,source_length:null,fingerprint:null})}));
    let linkReturned=false;
    try{const result=timed('linkProgram',fn,null,program);linkReturned=true;return result;} finally {
      if(programLinks.length<512)programLinks.push({program_id:id,phase:at,start_ms:t,end_ms:performance.now(),link_returned:linkReturned,shaders});
      else linkRecordsOmitted++;
    }
  }
  let drawing=false, stopped=false, main=false, returned=false, drew=false, setupLogged=false;
  function phase() {
    if(returned) return 'after_callMain';
    if(!main) return 'before_callMain';
    return 'callMain_'+(drew?'after_first_draw':'before_first_draw')+'_'+(setupLogged?'after_setup_log':'before_setup_log');
  }
  const mark = (name, detail = null) => {
    if(stopped) return;
    if(name==='engine:callMain:begin') main=true;
    if(name==='engine:callMain:returned') returned=true;
    if(name==='gl:first_draw:begin') drew=true;
    if(name==='godot:startup_stages:log') setupLogged=true;
    if(events.length<128) events.push({name,t_ms:performance.now(),detail});
  };
  function addDuration(bucket,key,dt){
    const v=bucket[key] ||= {count:0,sum_ms:0,max_ms:0};
    v.count++;v.sum_ms+=dt;v.max_ms=Math.max(v.max_ms,dt);
  }
  function timed(name, fn, pname=null, subject=null) {
    if (stopped) return fn();
    const at=phase();
    // Only record numeric WebGL enum arguments, never source or return values.
    const enumValue=Number.isInteger(pname)?pname:null, subjectId=objectId(subject);
    const key=enumValue===null?name:name+':0x'+enumValue.toString(16);
    const t=performance.now();
    try {return fn();} finally {
      const end=performance.now(), dt=end-t;
      addDuration(totals,name,dt);
      addDuration(phaseTotals[at] ||= Object.create(null),key,dt);
      if(dt>=25) {
        const row={name,pname:enumValue,subject_id:subjectId,phase:at,start_ms:t,end_ms:end,duration_ms:dt};
        if(slowCalls.length<64) slowCalls.push(row);
        else {
          let i=0;
          for(let j=1;j<slowCalls.length;j++) if(slowCalls[j].duration_ms<slowCalls[i].duration_ms) i=j;
          if(dt>slowCalls[i].duration_ms) slowCalls[i]=row;
        }
      }
    }
  }
  function draw(fn) {
    if (drawing || stopped) return fn();
    drawing=true; mark('gl:first_draw:begin');
    try { return fn(); } finally {
      mark('gl:first_draw:returned');
      requestAnimationFrame(()=>mark('browser:raf_after_first_draw'));
    }
  }
  const trace = {mark,timed,draw,events,longtasks,totals,phaseTotals,slowCalls,programLinks,shaderCreated,source,attach,link,get linkRecordsOmitted(){return linkRecordsOmitted;},stop(){stopped=true;}};
  Object.defineProperty(globalThis,'__bellrootStartupTrace',{value:trace});
  // Synchronous console hook identifies exact arrival of the existing Godot log.
  // Preserve the original receiver, arguments, result, and exception behavior.
  const original=console.log;
  console.log=function(...args){
    if(typeof args[0]==='string' && args[0].startsWith('Startup stages (ms):')) mark('godot:startup_stages:log',args[0]);
    return Reflect.apply(original,this,args);
  };
  document.addEventListener('click',e=>{if(e.target?.closest?.('#play')) mark('shell:play:click');},true);
  new MutationObserver(()=>{
    const s=document.querySelector('#status'), c=document.querySelector('#canvas'), l=document.querySelector('#landing');
    if(s?.hidden && c && !c.hidden && l?.hidden && document.documentElement.classList.contains('game-active') && !events.some(e=>e.name==='shell:overlay_hidden:observed')) mark('shell:overlay_hidden:observed');
  }).observe(document,{attributes:true,subtree:true,attributeFilter:['hidden','class']});
  try { new PerformanceObserver(list=>{for(const e of list.getEntries()) if(longtasks.length<128) longtasks.push({start_ms:e.startTime,duration_ms:e.duration});}).observe({type:'longtask',buffered:true}); } catch (_) {}
})()'''


def sha(data):
    return hashlib.sha256(data).hexdigest()


def instrument(source: bytes) -> bytes:
    # Read bytes, not newline-normalized text; preserve all non-anchor bytes.
    s = source.decode('utf-8')
    for old,new in ANCHORS:
        n=s.count(old)
        if n != 1:
            raise ValueError(f'Expected exactly one generated anchor, got {n}: {old[:100]}')
        s=s.replace(old,new,1)
    return s.encode('utf-8')


def verify_sha(path, expected):
    value=sha(path.read_bytes())
    if value != expected:
        raise ValueError(f'Mismatched SHA256 for {path.name}: {value}')
    return value

class LocalHandler(http.server.SimpleHTTPRequestHandler):
    """Serve original export files; substitute only one validated JS response."""
    def __init__(self,*args,script=None,**kwargs):
        self.script=script
        super().__init__(*args,**kwargs)
    def log_message(self,*args):
        pass
    def do_GET(self):
        if urlsplit(self.path).path == '/index.js':
            self.send_response(200)
            self.send_header('Content-Type','application/javascript')
            self.send_header('Content-Length',str(len(self.script)))
            self.send_header('Cache-Control','no-store')
            self.end_headers()
            self.wfile.write(self.script)
            return
        return super().do_GET()


def validate_trace(trace):
    events=trace["events"]
    names={e["name"]:e["t_ms"] for e in events}
    ordered=["shell:play:click","engine:startGame:begin","module:factory:begin","wasm:create:begin","wasm:create:end","runtime:run:begin","runtime:init:begin","runtime:init:end","module:factory:resolved","vfs:init:begin","vfs:init:resolved","vfs:preload:begin","vfs:preload:end","engine:callMain:begin","engine:callMain:returned","shell:overlay_hidden:observed"]
    if any(k not in names for k in ordered):
        raise ValueError("Missing startup boundary: "+str([k for k in ordered if k not in names]))
    if any(names[a]>names[b] for a,b in zip(ordered,ordered[1:])):
        raise ValueError("Startup boundaries out of order")
    browser_begins=[n for n in ("wasm:browser_streaming:begin","wasm:browser_arraybuffer:begin") if n in names]
    if len(browser_begins)!=1 or "wasm:browser_api:resolved" not in names or not (names["wasm:create:begin"]<=names[browser_begins[0]]<=names["wasm:browser_api:resolved"]<=names["wasm:create:end"]):
        raise ValueError("Missing or invalid browser WASM API boundaries")
    for a,b in [("gl:context:begin","gl:context:returned"),("gl:first_draw:begin","gl:first_draw:returned")]:
        if a not in names or b not in names or names[a]>names[b]:
            raise ValueError("Missing or invalid GL boundary: "+a)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('web',type=Path);p.add_argument('--index-sha',required=True);p.add_argument('--html-sha',required=True)
    p.add_argument('--pck-sha',required=True);p.add_argument('--wasm-sha',required=True)
    p.add_argument('--output',type=Path,required=True)
    p.add_argument('--browser',type=Path,default=Path(r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'))
    p.add_argument('--static-only',action='store_true');p.add_argument('--trial',choices=['cold','cold-warm'],default='cold-warm')
    args=p.parse_args();web=args.web.resolve(strict=True);out=args.output.resolve();
    if out == web or web in out.parents:
        raise ValueError("Diagnostic output must be outside the export tree")
    out.mkdir(parents=True,exist_ok=False)
    expected={'index.js':args.index_sha,'index.html':args.html_sha,'index.pck':args.pck_sha,'index.wasm':args.wasm_sha}
    baseline={n:verify_sha(web/n,v) for n,v in expected.items()}
    source=(web/'index.js').read_bytes();patched=instrument(source)
    result={'scope':'diagnostic in-memory modified index.js; unchanged official HTML/PCK/WASM; routed loopback HTTP (Playwright disables normal HTTP cache), warm same JS/browser context not CDN/cache warm; no performance acceptance or presented-FPS claim','source_hashes':baseline,'instrumented_index_sha256':sha(patched),'anchors':len(ANCHORS),'trials':[],'errors':[],'off_origin':[]}
    # Static-only output is a diagnostic copy; never place it in web output.
    (out/'index.instrumented.js').write_bytes(patched)
    if args.static_only:
        result['static_only']=True
    else:
        from playwright.sync_api import sync_playwright
        server=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(LocalHandler,script=patched,directory=str(web)))
        thread=threading.Thread(target=server.serve_forever,daemon=True);thread.start()
        origin=f'http://127.0.0.1:{server.server_port}';url=origin+'/index.html?qa=solo'
        result['origin']=origin
        stop=threading.Event();cpu=[];start=time.monotonic()
        def monitor_cpu():
            # Windows host-wide CPU utilization, not browser-exclusive CPU.
            if sys.platform!='win32':return
            class FT(ctypes.Structure):_fields_=[('lo',ctypes.c_uint32),('hi',ctypes.c_uint32)]
            def sample():
                a,b,c=FT(),FT(),FT()
                if not ctypes.windll.kernel32.GetSystemTimes(ctypes.byref(a),ctypes.byref(b),ctypes.byref(c)):raise OSError('GetSystemTimes failed')
                return tuple(x.hi<<32|x.lo for x in (a,b,c))
            try:
                last=sample()
                while not stop.wait(1):
                    q=sample();d=[x-y for x,y in zip(q,last)];last=q;total=d[1]+d[2]
                    cpu.append({'elapsed_sec':round(time.monotonic()-start,3),'host_busy_percent':round(100*(total-d[0])/total,3) if total else None})
            except OSError as exc:result['cpu_monitor_error']=str(exc)
        cpu_thread=threading.Thread(target=monitor_cpu,daemon=True);cpu_thread.start()
        try:
            with sync_playwright() as pw:
                browser=pw.chromium.launch(executable_path=str(args.browser),headless=True,args=['--use-angle=d3d11','--disable-extensions','--no-first-run','--disable-background-networking','--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE localhost, EXCLUDE 127.0.0.1','--proxy-server=http://127.0.0.1:1'])
                try:
                    ctx=browser.new_context(viewport={'width':1280,'height':720},device_scale_factor=1)
                    ctx.add_init_script(INIT)
                    ctx.route_web_socket('**/*',lambda ws:ws.close())
                    def local_only(route):
                        u=urlsplit(route.request.url)
                        if u.scheme in ('http','https') and f'{u.scheme}://{u.netloc}'!=origin:
                            # Record origin only, never third party URL credentials/queries.
                            result['off_origin'].append(f'{u.scheme}://{u.netloc}');route.abort()
                        else:route.continue_()
                    ctx.route('**/*',local_only)
                    page=ctx.new_page()
                    page.on('pageerror',lambda e:result['errors'].append(str(e)))
                    page.on('console',lambda msg:result['errors'].append(msg.text[:300]) if msg.type=='error' else None)
                    cdp=ctx.new_cdp_session(page)
                    syscdp=browser.new_browser_cdp_session();result['gpu']=syscdp.send('SystemInfo.getInfo').get('gpu');result['browser']=syscdp.send('Browser.getVersion')
                    for trial in (['cold'] if args.trial=='cold' else ['cold','warm']):
                        row={'trial':trial};result['trials'].append(row)
                        if trial=='cold':page.goto(url,wait_until='domcontentloaded',timeout=30000)
                        else:page.reload(wait_until='domcontentloaded',timeout=30000)
                        try:
                            page.locator('#quality').select_option('lite');page.locator('#play').click(timeout=30000)
                            page.wait_for_function("()=>{const t=globalThis.__bellrootStartupTrace;return t?.events.some(e=>e.name==='shell:overlay_hidden:observed') && t.events.some(e=>e.name==='engine:callMain:returned') && t.events.some(e=>e.name==='gl:first_draw:returned')}",timeout=120000)
                            page.wait_for_timeout(750)
                        except Exception as exc:
                            row['failure']=repr(exc)
                        try:
                            row['trace']=page.evaluate("()=>{const t=globalThis.__bellrootStartupTrace;t.stop();return {events:t.events,longtasks:t.longtasks,totals:t.totals,phase_totals:t.phaseTotals,slow_calls:t.slowCalls,program_links:t.programLinks,link_records_omitted:t.linkRecordsOmitted,resources:performance.getEntriesByType('resource').map(e=>e.toJSON())};}")
                            page.screenshot(path=str(out/(trial+'-title.png')),timeout=10000)
                        except Exception as exc:
                            row['capture_failure']=repr(exc)
                            raise
                        if 'failure' in row:
                            raise RuntimeError(row['failure'])
                        validate_trace(row['trace'])
                        print(f'{trial} trace observed ({len(row["trace"]["events"])} events)',flush=True)
                finally:browser.close()
        except Exception as e:
            result['errors'].append(repr(e))
        finally:
            stop.set();cpu_thread.join(timeout=5);result['host_cpu_samples']=cpu
            server.shutdown();server.server_close();thread.join(timeout=5)
    result['after_hashes']={n:verify_sha(web/n,v) for n,v in expected.items()}
    (out/'trace.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
    return 1 if result['errors'] or result['off_origin'] else 0

if __name__=='__main__':
    raise SystemExit(main())
