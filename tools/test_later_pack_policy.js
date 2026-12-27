'use strict';
// Deterministic timing against the actual launcher functions: no browser or
// live data needed. Browser integration is separately covered by
// test_later_pack_browser.py. All numbers below are controlled scheduler times.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const root = path.join(__dirname, '..');
const candidate = fs.readFileSync(path.join(root, 'web/playtest.html'), 'utf8');
const baselinePath = process.argv[2];
const baseline = baselinePath ? fs.readFileSync(baselinePath, 'utf8') : null;
const fixtureBytes = new Uint8Array([10,20,30,40]);
function source(html) {
  const marker = html.includes('\n  function laterPackVisible()') ? '\n  function laterPackVisible()' : '\n  async function fetchLaterPack(engine)';
  const from = html.indexOf(marker), to = html.indexOf('\n});\n</script>',from);
  assert.ok(from >= 0 && to > from, 'launcher functions present');
  return html.slice(from,to);
}
async function run(html, options={}) {
  let now=0, next=0, complete=false, error=null;
  const queue=[], requests=[], copies=[], marks=[], listeners=new Set();
  const fakeDocument = {hidden: !!options.hidden,
    addEventListener:(name,fn)=>{assert.equal(name,'visibilitychange');listeners.add(fn)},
    removeEventListener:(name,fn)=>{assert.equal(name,'visibilitychange');listeners.delete(fn)}};
  const visible=(v)=>{fakeDocument.hidden=!v;for(const fn of [...listeners]) fn()};
  const schedule=(fn, at)=>{queue.push({fn,at,order:next++})};
  const context = vm.createContext({document:fakeDocument, performance:{now:()=>now}, laterPack:options.noPack?null:{file:'test.pck',bytes:4},
    laterPackDemanded:!!options.demand, window:{bellrootMark:s=>marks.push({s,at:now})},
    requestAnimationFrame:fn=>schedule(()=>fn(now),now+(options.frameMs||16.67)),
    setTimeout:(fn,wait)=>schedule(fn,now+wait),
    requestIdleCallback:options.noIdle?undefined:fn=>schedule(fn,now+53),
    fetch:async (url,init={})=>{
      const index=requests.length;
      requests.push({at:now,url,priority:init.priority||'default',hidden:fakeDocument.hidden});
      if(options.hideDuringFetch && index===0)visible(false);
      return {ok:true,arrayBuffer:async()=>index<(options.failures||0)?new ArrayBuffer(3):fixtureBytes.buffer};
    },
    engine:{copyToFS:(name,buffer)=>copies.push({at:now,name,length:buffer.byteLength,data:[...new Uint8Array(buffer)],hidden:fakeDocument.hidden})},
  });
  if(options.demandAt!=null)schedule(()=>context.laterPackDemanded=true,options.demandAt);
  for(const [at,v] of (options.visibility||[]))schedule(()=>visible(v),at);
  vm.runInContext(source(html),context);
  vm.runInContext('fetchLaterPack(engine)',context).then(()=>complete=true,e=>{error=e;complete=true});
  let iterations=0;
  while(!complete && iterations++<2000) {
    for(let i=0;i<12;i++)await Promise.resolve();
    if(complete)break;
    assert.ok(queue.length,'no scheduled continuation');
    queue.sort((a,b)=>a.at-b.at||a.order-b.order);
    const e=queue.shift();now=e.at;e.fn();
  }
  if(error)throw error;
  assert.ok(complete,'policy finishes (no starvation)');
  assert.equal(listeners.size,0,'visibility listener disposed');
  for(const c of copies){assert.equal(c.name,'/tmp/bellroot-later.pck');assert.equal(c.length,4);assert.deepEqual(c.data,[10,20,30,40]);}
  return {requests,copies,marks};
}
(async()=>{
  const r={};
  if(baseline) r.baseline=await run(baseline);
  r.fresh=await run(candidate);
  r.returning=await run(candidate,{demand:true});
  r.lateDemand=await run(candidate,{demandAt:1200});
  r.slowFrames=await run(candidate,{frameMs:80});
  r.safari=await run(candidate,{noIdle:true});
  r.hiddenAtBoot=await run(candidate,{hidden:true,visibility:[[6000,true]]});
  r.hiddenRetry=await run(candidate,{demand:true,failures:1,visibility:[[700,false],[7000,true]]});
  r.hiddenCopy=await run(candidate,{demand:true,hideDuringFetch:true,visibility:[[2000,true]]});
  r.noPack=await run(candidate,{noPack:true});
  const n=(x)=>x.requests[0].at;
  assert.ok(n(r.fresh)>=4000&&n(r.fresh)<4100);
  assert.equal(r.fresh.requests[0].priority,'low');
  assert.ok(r.fresh.copies[0].at>=n(r.fresh)+50);
  assert.ok(n(r.returning)>=500&&n(r.returning)<520);
  assert.equal(r.returning.requests[0].priority,'auto');
  assert.ok(n(r.lateDemand)>=1200&&n(r.lateDemand)<1230);
  assert.ok(n(r.slowFrames)>=8000&&n(r.slowFrames)<=8080);
  assert.ok(n(r.safari)>=4000);assert.equal(r.safari.copies.length,1);
  assert.ok(n(r.hiddenAtBoot)>=6000);assert.equal(r.hiddenAtBoot.requests[0].hidden,false);
  assert.equal(r.hiddenRetry.requests.length,2);assert.ok(r.hiddenRetry.requests[1].at>=7000);
  assert.ok(r.hiddenRetry.marks.some(x=>x.s==='later-pack:retry'));
  assert.ok(r.hiddenCopy.copies[0].at>=2000 && !r.hiddenCopy.copies[0].hidden);
  assert.equal(r.noPack.requests.length,0);assert.equal(r.noPack.copies.length,0);
  for(const [key,x] of Object.entries(r)){
    if(key==='noPack')continue;
    assert.equal(x.copies.length,1,key+' one FS copy');
    assert.equal(x.marks.filter(m=>m.s==='later-pack:ready').length,1,key+' ready once');
  }
  if(r.baseline){
    assert.ok(n(r.baseline)>=500&&n(r.baseline)<520);
    assert.ok(n(r.fresh)-n(r.baseline)>3400);
    assert.equal(n(r.returning),n(r.baseline),'saved-hero transfer not delayed');
  }
  const hud=fs.readFileSync(path.join(root,'scripts/hud.gd'),'utf8');
  const hold=hud.slice(hud.indexOf('func _hold_continue_for_later_pack()'),hud.indexOf('func _build_select()'));
  assert.match(hold,/pack == null or pack.mounted or continue_button.disabled:\s*return/);
  assert.match(hold,/OS.has_feature\("web"\):\s*JavaScriptBridge.eval\("window.bellrootRequestLaterPack\?\.\(\)"\)/);
  assert.ok(hold.indexOf('bellrootRequestLaterPack')<hold.indexOf('button.disabled = true'));
  assert.match(hold,/pack.arrived.connect\(/);
  const report=Object.fromEntries(Object.entries(r).map(([k,v])=>[k,{requests:v.requests.map(x=>({ms:Math.round(x.at),priority:x.priority})),copies:v.copies.map(x=>Math.round(x.at)),events:v.marks.map(m=>m.s)}]));
  console.log(JSON.stringify(report,null,2));
  console.log('LATER_PACK_POLICY_CHECK_OK');
})().catch(e=>{console.error(e);process.exitCode=1});
