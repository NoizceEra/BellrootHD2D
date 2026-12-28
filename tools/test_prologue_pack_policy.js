// Run the actual shell's request function with controlled fetch, crypto and FS.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const {webcrypto} = require('node:crypto');
const source = fs.readFileSync(require('node:path').join(__dirname,'../web/playtest.html'),'utf8');
const start = source.indexOf('  async function requestPrologue(engine) {');
const stop = source.indexOf('  async function fetchLaterPack(engine) {',start);
assert(start>0 && stop>start);
const bytes = Uint8Array.from([10,11,12,13]);
const sha = require('node:crypto').createHash('sha256').update(bytes).digest('hex');
let fetches=0,copies=0,mode='ok',events=[];
let window={bellrootPrologueState:'idle',bellrootMark:v=>events.push(v)};
const prologuePack={file:'prologue-'+sha+'.pck',bytes:4,sha256:sha};
const fakeFetch=async (url,opts)=>{fetches++; assert.equal(url,'packs/'+prologuePack.file);assert(opts.signal instanceof AbortSignal);
 return {ok:mode!=='http',status:mode==='http'?503:200,arrayBuffer:async()=>mode==='short'?new Uint8Array([1]).buffer:mode==='hash'?new Uint8Array([1,2,3,4]).buffer:bytes.buffer};};
const f=new Function('window','prologuePack','fetch','crypto','AbortController','setTimeout','clearTimeout',source.slice(start,stop)+'return requestPrologue;')(window,prologuePack,fakeFetch,webcrypto,AbortController,setTimeout,clearTimeout);
const engine={copyToFS:(path,buf)=>{assert.equal(path,'/tmp/bellroot-prologue.pck');assert.deepEqual(new Uint8Array(buf),bytes);copies++}};
(async()=>{
 assert.equal(fetches,0); // no eager fetch while idle
 for(const bad of ['http','short','hash']){mode=bad;await f(engine);assert.equal(window.bellrootPrologueState,'failed');assert.equal(copies,0);}
 mode='ok';await Promise.all([f(engine),f(engine),f(engine)]);assert.equal(window.bellrootPrologueState,'ready');assert.equal(copies,1);assert.equal(fetches,4);
 await f(engine);assert.equal(fetches,4);assert.equal(copies,1);
 assert.deepEqual(events,['prologue-pack:failed','prologue-pack:failed','prologue-pack:failed','prologue-pack:ready']);
 console.log('PROLOGUE_PACK_POLICY 5 cases passed; no auto request, HTTP/truncation/integrity reject, duplicate and manual retry correct');
})().catch(e=>{console.error(e);process.exit(1)});
