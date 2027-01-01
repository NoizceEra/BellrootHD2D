"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createSocialController}=require("../world_social_controller");
function setup(){
 const A={id:"pa",accountId:"a",characterId:"ca",joined:true,socialEnabled:true,name:"A",showPresence:true,inst:{map:"chimecross"}};
 const B={id:"pb",accountId:"b",characterId:"cb",joined:true,socialEnabled:true,name:"B",showPresence:true,inst:{map:"chimecross"}};
 const everyone=new Map([["a",A],["b",B]]),sent=[];
 const state={friends:[{account_id:"b",handle:"B",status:"friend",share_presence:true,note:"private note"}]};
 const social={state:async()=>state,mailFiltered:async()=>false,showPresence:async()=>true};
 const ctl=createSocialController({repository:{social},everyone,send:(ws,m)=>sent.push(m)});
 return {A,B,everyone,sent,social,ctl};
}
function row(h){return h.sent.at(-1).friends[0]}
function offline(friend){
 assert.equal(friend.online,false);assert.equal(friend.region,null);assert.equal(friend.last_seen,null);
}
test("social pull uses current cached opt-out even while storage replies still say visible",async()=>{
 const h=setup();let start,finish;const entered=new Promise(r=>start=r);
 h.social.homeState=async()=>{start();await new Promise(r=>finish=r);return {available:false}};
 const pending=h.ctl.snapshot("a",h.A);await entered;h.B.showPresence=false;finish();await pending;
 offline(row(h));assert.equal(row(h).note,"private note");
});
test("social pull rechecks durable privacy of a friend who already disconnected",async()=>{
 const h=setup();h.everyone.delete("b");h.social.showPresence=async()=>false;
 await h.ctl.snapshot("a",h.A);offline(row(h));
});
test("social pull fails closed when reverse-shield query fails",async()=>{
 const h=setup();h.social.mailFiltered=async()=>{throw Error("transient storage")};
 await h.ctl.snapshot("a",h.A);offline(row(h));
});
test("social pull fails closed when fresh presence query fails, normal explicit show still works",async()=>{
 const h=setup();h.social.showPresence=async()=>{throw Error("transient storage")};
 await h.ctl.snapshot("a",h.A);offline(row(h));
 h.social.showPresence=async()=>true;await h.ctl.snapshot("a",h.A);
 assert.deepEqual(row(h),{handle:"B",status:"friend",online:true,region:"chimecross",last_seen:null,note:"private note"});
});
