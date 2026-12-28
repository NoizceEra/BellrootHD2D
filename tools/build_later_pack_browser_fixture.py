#!/usr/bin/env python3
"""Create a self-running browser QA fixture for isolated localhost viewing.

The actual prior and candidate HTML shell is exercised with an in-frame
Engine stub and fixed binary response. LocalStorage is an in-memory fixture.
No live endpoints, authentication, or real player saves. Useful where the
browser exists separately from the Python Playwright runtime.
"""
from pathlib import Path
import argparse,hashlib,json,re,shutil
repo=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--baseline-html',type=Path,required=True)
p.add_argument('--out',type=Path,required=True)
args=p.parse_args()
base=args.baseline_html.read_text(encoding='utf-8'); cand=(repo/'web/playtest.html').read_text(encoding='utf-8')
# Actual entry script and markup; isolate with synthetic Engine, no live network.
def shell(s):
    for a,b in {'$GODOT_HEAD_INCLUDE':'','$GODOT_CONFIG':'{}','$GODOT_THREADS_ENABLED':'false'}.items():s=s.replace(a,b)
    s=re.sub(r'__BELLROOT_[A-Z_]+__','QA',s)
    fixture = b"BELLROOT" + bytes(32768-8)
    s=s.replace('const laterPack = null;', 'const laterPack = '+json.dumps({"file":"fixture.pck","bytes":len(fixture),"sha256":hashlib.sha256(fixture).hexdigest()})+';')
    s=re.sub(r'const soloQA = (?:true|false);','const soloQA = true;',s)
    s=s.replace('<script src="$GODOT_URL" defer></script>','<script>class Engine {static getMissingFeatures(){return []} startGame(opts){window.qaBoot=performance.now();opts.onProgress(10,10);if(window.qaDemand)window.bellrootRequestLaterPack?.();return Promise.resolve()} copyToFS(path,buffer){window.qaCopies.push({path,size:buffer.byteLength,at:performance.now(),head:[...new Uint8Array(buffer.slice(0,8))]})}}</script>')
    # Hosted shell CSS/data stay local. The browser parent fixture suppresses
    # any network fetch except the simulated pack; this is not a public build.
    s=s.replace('<head>','<head><base href="repo/web/">')
    return s
html=r'''<!doctype html><meta charset="utf-8"><title>Bellroot protected far-lands QA</title>
<style>body{background:#17221d;color:#f9e9c4;font:16px system-ui;padding:16px}pre{white-space:pre-wrap}iframe{width:390px;height:330px;border:1px solid #d3b985}h1{font-size:20px}</style><h1>Bellroot far-lands browser regression</h1><p id="status">Running real Chrome scheduler against exact entry and synthetic engine. No live network or save writes.</p><div id="frame"></div><pre id="results"></pre>
<script>
const old=BASELINE, candidate=CANDIDATE;
const rows=[];const results=document.querySelector('#results');const status=document.querySelector('#status');
const wait=ms=>new Promise(r=>setTimeout(r,ms));
const until=async (fn,limit=20000)=>{const start=performance.now();while(!fn()){if(performance.now()-start>limit)throw Error('timeout');await wait(50)}};
const check=(ok,msg)=>{if(!ok)throw Error(msg)};
async function run(label,shell,opt={}){
 const frame=document.createElement('iframe');frame.style.width=opt.mobile?'390px':'1000px';frame.style.height=opt.mobile?'500px':'400px';
 const instrument=`<script>window.qaDemand=${!!opt.demand};window.qaCopies=[];window.qaRequests=[];window.qaBackground=false;window.qaRetries=0;window.qaErrors=[];window.qaFrames=0;window.qaIdle=0;window.qaIdleDone=0;const __qaRaf=window.requestAnimationFrame.bind(window);window.requestAnimationFrame=cb=>__qaRaf(t=>{if(window.qaBoot!==undefined)window.qaFrames++;cb(t)});if(window.requestIdleCallback){const i=window.requestIdleCallback.bind(window);window.requestIdleCallback=(cb,opt)=>{window.qaIdle++;return i(t=>{window.qaIdleDone++;cb(t)},opt)}};const __qaStorage=new Map();Object.defineProperty(window,'localStorage',{value:{getItem:k=>__qaStorage.get(k)??null,setItem:(k,v)=>__qaStorage.set(k,String(v)),removeItem:k=>__qaStorage.delete(k)},configurable:true});window.addEventListener('error',e=>window.qaErrors.push(e.message));Object.defineProperty(document,'hidden',{get:()=>window.qaBackground,configurable:true});window.qaVisibility=v=>{window.qaBackground=v;document.dispatchEvent(new Event('visibilitychange'))};window.fetch=(url,init={})=>{if(!String(url).includes('fixture.pck'))return Promise.reject(Error('external fetch blocked'));let n=window.qaRequests.length;window.qaRequests.push({at:performance.now(),priority:init.priority||'default'});const b=new Uint8Array(32768-(${!!opt.retry}&&n===0?1:0));b.set([66,69,76,76,82,79,79,84]);return Promise.resolve(new Response(b))};${opt.slow?"window.requestAnimationFrame=cb=>setTimeout(()=>cb(performance.now()),80);window.cancelAnimationFrame=clearTimeout;":""}</`+`script>`;
 frame.srcdoc=shell.replace('<head>','<head>'+instrument);
 document.querySelector('#frame').replaceChildren(frame);await until(()=>frame.contentWindow&&frame.contentDocument?.querySelector('#play')&&frame.contentDocument.readyState==='complete');
 const w=frame.contentWindow,d=frame.contentDocument;check(w.qaRequests.length===0,label+' no download before play');if(opt.mobile)d.querySelector('#quality').value='lite';d.querySelector('#play').click();
 await until(()=>w.qaBoot!==undefined&&d.querySelector('#status').hidden);
 if(opt.late){await wait(1000);check(w.qaRequests.length===0,'late demand no premature download');w.bellrootRequestLaterPack()}
 if(opt.retry){await until(()=>w.qaRequests.length===1);await wait(100);w.qaVisibility(true);await wait(5500);check(w.qaRequests.length===1&&w.qaCopies.length===0,'background retry suppressed');w.qaVisibility(false)}
 try{await until(()=>w.qaCopies.length===1)}catch(e){throw Error(label+" copy timeout; state="+JSON.stringify({req:w.qaRequests,copies:w.qaCopies,errors:w.qaErrors,hidden:w.document.hidden,boot:w.qaBoot,now:w.performance.now(),raf:w.qaFrames,idle:w.qaIdle,idleDone:w.qaIdleDone,diagnostics:w.localStorage.getItem("bellroot-stability-v2")}))}await wait(150);
 let q=w.qaRequests,c=w.qaCopies[0],out={label,request_ms:Math.round(q[0].at-w.qaBoot),copy_ms:Math.round(c.at-w.qaBoot),priority:q[0].priority,requests:q.length,bytes:c.size};
 check(c.path==='/tmp/bellroot-later.pck'&&c.size===32768&&c.head.join(',')==='66,69,76,76,82,79,79,84',label+' byte/path');check(q.length===(opt.retry?2:1),label+' no duplicate');check(!w.qaErrors.length,label+' JS errors '+w.qaErrors.join(','));rows.push(out);results.textContent=JSON.stringify(rows,null,2);return out;
}
(async()=>{let b=await run('baseline',old),f=await run('fresh desktop',candidate),m=await run('fresh narrow',candidate,{mobile:true}),r=await run('returning',candidate,{demand:true}),late=await run('late demand',candidate,{late:true}),s=await run('loaded renderer',candidate,{slow:true}),h=await run('background retry',candidate,{demand:true,retry:true});check(f.request_ms-b.request_ms>=2500,'quiet-window delta');for(const a of [f,m])check(a.request_ms>=3700&&a.request_ms<=8600&&a.priority==='low','fresh bounded transfer');check(r.request_ms<2000&&r.priority==='auto','returning priority preserved');check(late.request_ms>=900&&late.request_ms<2600&&late.priority==='auto','late demand supersedes idle');check(s.request_ms>=7500&&s.request_ms<=9600,'slow no starvation');check(h.requests===2,'bounded retry delay without duplicate');status.textContent='PASS — seven real browser scenarios, exact shell, synthetic engine';document.title='PASS Bellroot far-lands QA';})().catch(e=>{status.textContent='FAIL — '+e.message;document.title='FAIL Bellroot far-lands QA';results.textContent+='\n'+e.stack});
</script>'''
# prevent literal </script> in JSON string from terminating parent script
for k,v in [('BASELINE',shell(base)),('CANDIDATE',shell(cand))]:html=html.replace(k,json.dumps(v).replace('</','<\\/'),1)
out=args.out
out.mkdir(parents=True,exist_ok=True)
(out/'index.html').write_text(html,encoding='utf-8')
assets=out/'repo/web'
(assets/'loading-lore').mkdir(parents=True,exist_ok=True)
for name in ('playtest.css','playtest-cover.webp','favicon.ico','favicon.svg','chimecross-discover.webp','cloudgrove-discover.webp'):
    shutil.copyfile(repo/'web'/name,assets/name)
for src in (repo/'web/loading-lore').iterdir():
    if src.suffix in ('.js','.webp'):
        shutil.copyfile(src,assets/'loading-lore'/src.name)
for name in ('Briarhand-Regular.ttf','Briarhand-Bold.ttf'):
    shutil.copyfile(repo/'art/fonts'/name,assets/name)
print(out/'index.html')
