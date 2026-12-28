// Exercise actual shell request function, not a rewritten mock implementation.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {webcrypto,createHash}=require('node:crypto');
const source = fs.readFileSync(require('node:path').join(__dirname,'../web/playtest.html'),'utf8');
const start=source.indexOf('  async function requestChapter1(engine) {');
const stop=source.indexOf('  async function requestPrologue(engine) {',start);
assert(start>0&&stop>start);
const bytes=Uint8Array.from([71,68,80,67]);
const sha=createHash('sha256').update(bytes).digest('hex');
const chapter1Pack={file:'chapter1-'+sha+'.pck', bytes:4,sha256:sha};
let fetches=0,copies=0,events=[], mode='ok',timeouts=0,clears=0;
const window={bellrootChapter1State:'idle',bellrootMark:v=>events.push(v)};
const fetch=async (url,opts)=>{
  fetches++;assert.equal(url,'packs/'+chapter1Pack.file);assert(opts.signal instanceof AbortSignal);
  if(mode==='abort')throw new DOMException('timeout','AbortError');
  return {ok:mode!=='http',status:mode==='http'?503:200,
    arrayBuffer:async()=>mode==='short'?Uint8Array.from([1]).buffer:mode==='hash'?Uint8Array.from([1,2,3,4]).buffer:bytes.buffer};
};
const timer=(fn,ms)=>{assert.equal(ms,120000);timeouts++;return timeouts};
const clearTimer=()=>clears++;
const request=new Function('window','chapter1Pack','fetch','crypto','AbortController','setTimeout','clearTimeout',source.slice(start,stop)+'return requestChapter1;')(window,chapter1Pack,fetch,webcrypto,AbortController,timer,clearTimer);
const engine={copyToFS:(path,buf)=>{assert.equal(path,'/tmp/bellroot-chapter1.pck'); assert.deepEqual(new Uint8Array(buf),bytes);if(mode==='copy')throw Error('FS copy failed');copies++}};
(async()=>{
  assert.equal(fetches,0);
  for(const bad of ['http','short','hash','abort','copy']){
    mode=bad;await request(engine);assert.equal(window.bellrootChapter1State,'failed');assert.equal(copies,0);
  }
  mode='ok';await Promise.all([request(engine),request(engine),request(engine)]);
  assert.equal(window.bellrootChapter1State,'ready');assert.equal(fetches,6);assert.equal(copies,1);
  await request(engine);assert.equal(fetches,6);
  // Godot may signal mount failure; explicit retry is allowed.
  window.bellrootChapter1State='failed';await request(engine);
  assert.equal(fetches,7);assert.equal(copies,2);assert.equal(clears,timeouts);
  assert.deepEqual(events,[...Array(5).fill('chapter1-pack:failed'),'chapter1-pack:ready','chapter1-pack:ready']);
  console.log('CHAPTER1_PACK_POLICY PASS: no eager fetch, HTTP/length/hash/abort/FS-copy rejection, single in-flight, retry after failed mount, no repeat after ready');
})().catch(e=>{console.error(e);process.exit(1)});
