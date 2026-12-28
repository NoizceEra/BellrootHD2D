"""Emit self-running in-browser QA page beside an exact local export.
Only for managed browser runs where Playwright Chromium is unavailable.
"""
import json
from pathlib import Path
import re
import sys
folder = Path(sys.argv[1])
manifest=json.loads((folder/"packs/manifest.json").read_text())["prologue"]
html=(folder/"index.html").read_text()
assert 'const soloQA = true;' in html
html=re.sub(r'<script src="index\.js" defer></script>','''<script>
class Engine {static getMissingFeatures(){return []} startGame(o){o.onProgress(1,1);return Promise.resolve()} copyToFS(path,buf){window.copies.push({path,bytes:buf.byteLength,head:[...new Uint8Array(buf.slice(0,4))]})}}
window.copies=[];window.requests=0;window.qaErrors=[];
window.addEventListener("error",e=>window.qaErrors.push(e.message));
const fetchOriginal=window.fetch.bind(window);
window.fetch=async (url,options)=>{if(String(url).includes("/prologue-")||String(url).startsWith("packs/prologue-")){window.requests++;if(window.requests===1)return new Response("fail",{status:503});const original=await fetchOriginal(url,options);if(window.requests===2)return new Response((await original.arrayBuffer()).slice(0,-1));if(window.requests===3){let b=new Uint8Array(await original.arrayBuffer());b[0]^=1;return new Response(b)}return original}return fetchOriginal(url,options)};
</script>''',html)
assert 'class Engine {static getMissingFeatures()' in html
html=re.sub(r'const laterPack = .*?;', 'const laterPack = null;',html)
test=r'''<script>
window.addEventListener("DOMContentLoaded",async ()=>{
 const result=document.createElement("pre");result.id="qa-result";result.style="position:fixed;inset:4%;z-index:99999;background:#122619;color:white;padding:20px;overflow:auto;white-space:pre-wrap;";result.textContent="Running prologue QA…";document.body.append(result);
 const assert=(s,m)=>{if(!s)throw Error(m)};
 const until=async fn=>{let t=performance.now();while(!fn()){if(performance.now()-t>30000)throw Error("timeout");await new Promise(r=>setTimeout(r,100))}};
 try{
 assert(window.isSecureContext,"secure context required for hash");
 assert(window.requests===0,"eager prologue request");
 document.querySelector("#play").click();
 await until(()=>typeof window.bellrootRequestPrologue==="function"&&document.querySelector("#status").hidden);
 assert(window.requests===0&&window.bellrootPrologueState==="idle","no download before opt-in");
 for(let i=0;i<3;i++){window.bellrootRequestPrologue();await until(()=>window.bellrootPrologueState==="failed");assert(window.copies.length===0,"bad download copied")}
 window.bellrootRequestPrologue();window.bellrootRequestPrologue();window.bellrootRequestPrologue();
 await until(()=>window.bellrootPrologueState==="ready");
 assert(window.copies.length===1&&window.requests===4,"deduplication/retry");
 assert(window.copies[0].path==="/tmp/bellroot-prologue.pck"&&window.copies[0].bytes===PACK_BYTES&&window.copies[0].head.join(",")==="71,68,80,67","exact real package");
 window.bellrootRequestPrologue();assert(window.requests===4&&window.qaErrors.length===0,"no duplicate or errors");
 result.textContent="PASS — real browser, exact shell + real PCK, isolated mocked Engine\n"+JSON.stringify({requests:window.requests,copies:window.copies,secureContext:window.isSecureContext,errors:window.qaErrors},null,2);
 document.title="PASS Bellroot opt-in prologue QA";
 }catch(e){result.textContent="FAIL: "+e.message+"\n"+JSON.stringify({requests:window.requests,copies:window.copies,state:window.bellrootPrologueState,errors:window.qaErrors});document.title="FAIL Bellroot opt-in prologue QA"}
});
</script>'''.replace('PACK_BYTES',str(manifest["bytes"]))
(folder/"prologue-qa.html").write_text(html.replace("</body>",test+"</body>"),encoding="utf8")
