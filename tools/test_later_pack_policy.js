'use strict';
// Deterministic timing against the actual launcher functions: no browser or
// live data needed. Browser integration is separately covered by
// test_later_pack_browser.py. All numbers below are controlled scheduler times.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const crypto = require('node:crypto');
const vm = require('node:vm');
const path = require('node:path');
const root = path.join(__dirname, '..');
const candidate = fs.readFileSync(path.join(root, 'web/playtest.html'), 'utf8');
const baselinePath = process.argv[2];
const baseline = baselinePath ? fs.readFileSync(baselinePath, 'utf8') : null;
const fixtureBytes = new Uint8Array([10,20,30,40]);
const fixtureDigest = crypto.createHash('sha256').update(fixtureBytes).digest('hex');
function source(html) {
  // Windows checkouts retain CRLF; exercise identical launcher code.
  html = html.replace(/\r\n/g, "\n");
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
  const schedule=(fn, at)=>{const item={fn,at,order:next++};queue.push(item);return item};
  const cancel=item=>{const at=queue.indexOf(item);if(at>=0)queue.splice(at,1)};
  const context = vm.createContext({document:fakeDocument, performance:{now:()=>now}, laterPack:options.noPack?null:{file:'test.pck',bytes:4,sha256:fixtureDigest},
    laterPackDemanded:!!options.demand, laterPackEngine:null,laterPackInFlight:false,
    window:{bellrootLaterPackState:'idle',bellrootMark:s=>marks.push({s,at:now})},
    AbortController, crypto:{subtle:{digest:async (_algo,buffer)=>crypto.createHash('sha256').update(new Uint8Array(buffer)).digest()}},
    Uint8Array,
    requestAnimationFrame:fn=>schedule(()=>fn(now),now+(options.frameMs||16.67)),
    setTimeout:(fn,wait)=>schedule(fn,now+wait), clearTimeout:cancel,
    requestIdleCallback:options.noIdle?undefined:fn=>schedule(fn,now+53),
    fetch:async (url,init={})=>{
      const index=requests.length;
      requests.push({at:now,url,priority:init.priority||'default',hidden:fakeDocument.hidden});
      if(options.hideDuringFetch && index===0)visible(false);
      if (options.hang && index === 0)
        return new Promise((resolve,reject)=>init.signal.addEventListener('abort',()=>reject(new Error('timeout')),{once:true}));
      if(index < (options.httpFailures||0)) return {ok:false,status:503};
      return {ok:true,arrayBuffer:async()=>index<(options.failures||0)?new ArrayBuffer(3):
        index<(options.corrupt||0)?new Uint8Array([10,20,30,41]).buffer:fixtureBytes.buffer};
    },
    engine:{copyToFS:(name,buffer)=>copies.push({at:now,name,length:buffer.byteLength,data:[...new Uint8Array(buffer)],hidden:fakeDocument.hidden})},
  });
  if(options.demandAt!=null)schedule(()=>context.laterPackDemanded=true,options.demandAt);
  for(const [at,v] of (options.visibility||[]))schedule(()=>visible(v),at);
  vm.runInContext(source(html),context);
  vm.runInContext('fetchLaterPack(engine)',context).then(()=>complete=true,e=>{error=e;complete=true});
  if (options.duplicate) vm.runInContext('fetchLaterPack(engine)',context);
  let iterations=0;
  while(!complete && iterations++<2000) {
    for(let i=0;i<32;i++)await Promise.resolve();
    if(complete)break;
    assert.ok(queue.length,'no scheduled continuation');
    queue.sort((a,b)=>a.at-b.at||a.order-b.order);
    const e=queue.shift();now=e.at;e.fn();
  }
  if(error)throw error;
  assert.ok(complete,'policy finishes (no starvation)');
  const initialState=context.window.bellrootLaterPackState;
  if(options.manualRetry){
    assert.equal(initialState,'failed');assert.equal(copies.length,0);
    complete=false;
    vm.runInContext('fetchLaterPack(engine,true)',context).then(()=>complete=true,e=>{error=e;complete=true});
    let retryIterations=0;
    while(!complete && retryIterations++<2000){
      for(let i=0;i<32;i++)await Promise.resolve();
      if(complete)break;
      assert.ok(queue.length,'manual retry continuation');
      queue.sort((a,b)=>a.at-b.at||a.order-b.order);
      const e=queue.shift();now=e.at;e.fn();
    }
    if(error)throw error;
    assert.ok(complete,'manual retry completes');
  }
  assert.equal(listeners.size,0,'visibility listener disposed');
  for(const c of copies){assert.equal(c.name,'/tmp/bellroot-later.pck');assert.equal(c.length,4);assert.deepEqual(c.data,[10,20,30,40]);}
  return {requests,copies,marks,initialState,state:context.window.bellrootLaterPackState};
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
  r.corrupt=await run(candidate,{demand:true,corrupt:1});
  r.http=await run(candidate,{demand:true,httpFailures:1});
  r.hung=await run(candidate,{demand:true,hang:true});
  r.exhausted=await run(candidate,{demand:true,failures:5});
  r.manualRetry=await run(candidate,{demand:true,failures:2,manualRetry:true});
  r.duplicate=await run(candidate,{demand:true,duplicate:true});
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
  assert.equal(r.corrupt.requests.length,2);
  assert.equal(r.http.requests.length,2);
  assert.equal(r.hung.requests.length,2);
  assert.ok(r.hung.requests[1].at-r.hung.requests[0].at>=125000);
  assert.equal(r.exhausted.requests.length,2);assert.equal(r.exhausted.copies.length,0);assert.equal(r.exhausted.state,'failed');
  assert.equal(r.manualRetry.requests.length,3);assert.equal(r.manualRetry.initialState,'failed');
  assert.equal(r.duplicate.requests.length,1);
  for(const [key,x] of Object.entries(r)){
    if(['noPack','exhausted'].includes(key))continue;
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
  assert.match(hold,/pack == null or pack.mounted or continue_button.disabled or not game.saved_hero_requires_later_pack\(\):\s*return/);
  assert.match(hold,/pack.state_changed.connect/);
  assert.match(hold,/"failed":\s*button.text = "Retry journey download"\s*button.disabled = false/);
  assert.match(hold,/if pack.state != "failed":\s*pack.request\(\)/);
  const callback=hud.slice(hud.indexOf('func _continue_saved_hero()'),hud.indexOf('func _hold_continue_for_later_pack()'));
  assert.match(callback,/not pack.mounted and game.saved_hero_requires_later_pack\(\):[\s\S]*_hold_continue_for_later_pack\(\)\s*pack.request\(\)\s*return\s*game.load_game\(\)/);
  // The title only hints; direct Continue rechecks the same validated
  // snapshot before mutating player state, retaining the late-save fence.
  const game=fs.readFileSync(path.join(root,'scripts/game.gd'),'utf8');
  const load=game.slice(game.indexOf('func load_game()'), game.indexOf('func apply_options()'));
  assert.match(load,/var d: Dictionary = SaveStore.read\(save_path\)[\s\S]*not pack.mounted and not starter_resume_safe\(d, _resume_offline\(\)\):\s*if not require_later_pack\(\):\s*return false/);
  const report=Object.fromEntries(Object.entries(r).map(([k,v])=>[k,{requests:v.requests.map(x=>({ms:Math.round(x.at),priority:x.priority})),copies:v.copies.map(x=>Math.round(x.at)),events:v.marks.map(m=>m.s)}]));
  console.log(JSON.stringify(report,null,2));
  console.log('LATER_PACK_POLICY_CHECK_OK');
})().catch(e=>{console.error(e);process.exitCode=1});
