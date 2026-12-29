"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {createMuteFence}=require("../world_mute_fence");
const flush=()=>new Promise(resolve=>setImmediate(resolve));
test("settlement waits for acknowledged mute, not unrelated account",async()=>{
 let release;const fence=createMuteFence(()=>new Promise(resolve=>release=resolve));
 fence.queue("a","b",true);
 let selected=false;const ready=fence.settle("a").then(ok=>{selected=ok});
 await flush();assert.equal(selected,false);assert.equal(await fence.settle("other"),true);
 release(true);await ready;assert.equal(selected,true);
});
test("same-pair opposite toggles preserve arrival order",async()=>{
 const calls=[],releases=[];
 const fence=createMuteFence((a,b,want)=>{calls.push(want);return new Promise(resolve=>releases.push(resolve))});
 fence.queue("a","b",true);fence.queue("a","b",false);
 const ready=fence.settle("a");
 await flush();assert.deepEqual(calls,[true]);
 releases[0](true);await flush();assert.deepEqual(calls,[true,false]);
 releases[1](true);assert.equal(await ready,true);
});
test("failed write fences selection and a later attempt safely retries latest intent",async()=>{
 let first=true,attempts=0;
 const fence=createMuteFence(async()=>{attempts++;if(first){first=false;throw Error("synthetic failure")}return true});
 fence.queue("a","b",true);
 assert.equal(await fence.settle("a"),false);
 assert.equal(await fence.settle("a"),true);
 assert.equal(attempts,2);
});
