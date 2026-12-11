"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const {createFestivalTrail,CAPACITY}=require("../world_lw_festival_activity");
const {festivalAt}=require("../world_lw_festival");
const START=Date.UTC(2026,11,7),STOPS=[{id:"welcome",name:"Welcome",x:0,z:0},{id:"garden",name:"Garden",x:10,z:0},{id:"stories",name:"Stories",x:20,z:0}];
const actor=()=>({accountId:randomUUID(),characterId:randomUUID(),x:0,z:0});
const packet=(id,step)=>({type:"living_festival",festival_id:id,step});
test("LB10 default-off festival cannot read or record progress",async()=>{
 const x=createFestivalTrail({clock:()=>START,stops:STOPS});const p=actor();
 assert.equal(x.view(p),null);assert.deepEqual(await x.submit(p,packet(festivalAt(START).id,0)),{ok:false,code:"festival_disabled"});
});
test("LB10 server checks order, position, stale week, verified character and replay",async()=>{
 let now=START;const x=createFestivalTrail({clock:()=>now,stops:STOPS,enabled:true}),p=actor(),id=festivalAt(now).id;
 assert.equal(x.view(p).stage,0);assert.equal((await x.submit(p,packet(id,1))).code,"festival_order");
 assert.equal((await x.submit({...p,x:100},packet(id,0))).code,"festival_out_of_range");
 assert.equal((await x.submit(p,{...packet(id,0),coins:999})).code,"festival_request");
 assert.equal((await x.submit({...p,accountId:"not-an-account"},packet(id,0))).code,"festival_verified_character_required");
 assert.equal((await x.submit(p,packet(id,0))).stage,1);
 assert.equal((await x.submit(p,packet(id,0))).code,"festival_order");
 assert.equal((await x.submit({...p,characterId:randomUUID(),x:10},packet(id,1))).code,"festival_character_locked");
 p.x=10;assert.equal((await x.submit(p,packet(id,1))).stage,2);
 p.x=20;assert.deepEqual(await x.submit(p,packet(id,2)),{ok:true,festival_id:id,stage:3,completed:true,reward_available:false});
 assert.equal((await x.submit(p,packet(id,2))).code,"festival_completed");
 assert.equal(x.view(p).participants,1);assert.equal(x.view(actor()).stage,0);
 now+=7*86400000;
 assert.equal((await x.submit(p,packet(id,0))).code,"festival_request");
 p.x=0;assert.equal(x.view(p).participants,0);assert.equal((await x.submit(p,packet(festivalAt(now).id,0))).stage,1);
 assert.throws(()=>createFestivalTrail({stops:[STOPS[0],STOPS[0],STOPS[0]]}),/duplicate/);
 now--;assert.throws(()=>x.view(p),/clock_regression/);
});
test("LB10 account progress is bounded even under many verified players",async()=>{
 const x=createFestivalTrail({clock:()=>START,stops:STOPS,enabled:true}),id=festivalAt(START).id;
 for(let i=0;i<CAPACITY;i++)assert.equal((await x.submit(actor(),packet(id,0))).ok,true);
 assert.equal(x.view(actor()).participants,CAPACITY);
 assert.equal((await x.submit(actor(),packet(id,0))).code,"festival_capacity");
});
