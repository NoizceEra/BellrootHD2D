"""Create a local-only browser QA page using exact exported launcher and real
far-lands PCK. The mock Engine records FS copies and simulates mount outcomes;
actual native mount is exercised separately by later_pack_recovery_smoke.gd.
Never publish this diagnostic page.
"""
import json
from pathlib import Path
import re
import sys

folder = Path(sys.argv[1])
manifest = json.loads((folder / "packs/manifest.json").read_text())["later"]
html = (folder / "index.html").read_text()
assert 'const soloQA = true;' in html
html = re.sub(r'<script src="index\.js" defer></script>', r'''<script>
class Engine {
  static getMissingFeatures(){return []}
  startGame(o){o.onProgress(1,1);window.bellrootRequestLaterPack();return Promise.resolve()}
  copyToFS(path,buf){window.copies.push({path,bytes:buf.byteLength,head:[...new Uint8Array(buf.slice(0,4))]})}
}
window.copies=[];window.requests=0;window.qaErrors=[];
window.addEventListener("error",e=>window.qaErrors.push(e.message));
const fetchOriginal=window.fetch.bind(window);
window.fetch=async (url,options)=>{
 if(String(url).startsWith("packs/later-")){
  const attempt=++window.requests;
  if(attempt===1)return new Response("fail",{status:503});
  const real=await fetchOriginal(url,options);
  if(attempt===2){const bad=new Uint8Array(await real.arrayBuffer());bad[0]^=1;return new Response(bad)}
  return real
 }
 return fetchOriginal(url,options)
};
</script>''', html)
assert "class Engine {" in html
test = r'''<script>
window.addEventListener("DOMContentLoaded",async ()=>{
 const result=document.createElement("pre");result.id="qa-result";result.style="position:fixed;inset:4%;z-index:99999;background:#142b20;color:white;padding:20px;overflow:auto;white-space:pre-wrap;";
 result.textContent="Running far-lands integrity and retry QA…";document.body.append(result);
 const check=(condition,label)=>{if(!condition)throw Error(label)};
 const until=async fn=>{let t=performance.now();while(!fn()){if(performance.now()-t>90000)throw Error("timeout");await new Promise(r=>setTimeout(r,100))}};
 const exactCopy=c=>c.path==="/tmp/bellroot-later.pck"&&c.bytes===PACK_BYTES&&c.head.join(",")==="71,68,80,67";
 try{
  check(window.isSecureContext,"secure browser context");
  check(window.requests===0,"no eager request");
  document.querySelector("#play").click();
  await until(()=>window.bellrootLaterPackState==="failed");
  check(window.requests===2&&window.copies.length===0,"HTTP failure and same-length hash corruption rejected; no endless retries");
  window.bellrootRequestLaterPack();window.bellrootRequestLaterPack();
  await until(()=>window.bellrootLaterPackState==="staged");
  check(window.requests===3&&window.copies.length===1&&exactCopy(window.copies[0]),"user retry copied one exact real PCK");
  // Simulate the native mount result, not another downloaded buffer.
  window.bellrootRejectLaterPack();
  check(window.bellrootLaterPackState==="failed","native mount rejection exposed");
  window.bellrootRequestLaterPack();window.bellrootRequestLaterPack();
  await until(()=>window.bellrootLaterPackState==="staged");
  check(window.requests===4&&window.copies.length===2&&exactCopy(window.copies[1]),"mount failure recovered by explicit retry");
  window.bellrootAcceptLaterPack();window.bellrootRequestLaterPack();
  check(window.bellrootLaterPackState==="mounted"&&window.requests===4&&window.qaErrors.length===0,"mounted state is final; no duplicate request");
  result.textContent="PASS — actual browser, exact launcher, real PCK, mocked Engine/mount\n"+JSON.stringify({requests:window.requests,copies:window.copies,state:window.bellrootLaterPackState,secureContext:window.isSecureContext,errors:window.qaErrors},null,2);
  document.title="PASS Bellroot far-lands recovery";
 }catch(e){result.textContent="FAIL: "+e.message+"\n"+JSON.stringify({requests:window.requests,copies:window.copies,state:window.bellrootLaterPackState,errors:window.qaErrors});document.title="FAIL Bellroot far-lands recovery"}
});
</script>'''.replace("PACK_BYTES", str(manifest["bytes"]))
(folder / "later-recovery-qa.html").write_text(html.replace("</body>", test + "</body>"), encoding="utf8")
