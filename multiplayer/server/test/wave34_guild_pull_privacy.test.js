"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createSocialController}=require("../world_social_controller");
function setup(){
 const A={id:"pa",accountId:"a",characterId:"ca",joined:true,socialEnabled:true,name:"Viewer",showPresence:true,inst:{map:"chimecross"}};
 const B={id:"pb",accountId:"b",characterId:"cb",joined:true,socialEnabled:true,name:"Subject",showPresence:true,inst:{map:"chimecross"}};
 const C={id:"pc",accountId:"c",characterId:"cc",joined:true,socialEnabled:true,name:"Clean",showPresence:true,inst:{map:"chimecross"}};
 const everyone=new Map([["a",A],["b",B],["c",C]]),sent=[];
 const roster={name:"QA Guild",members:[A,B,C].map(p=>({account_id:p.accountId,handle:p.name,role:"member",show_presence:true}))};
 const social={state:async()=>({friends:[{account_id:"c",handle:"Clean",status:"friend",share_presence:true}],guild:{name:roster.name}}),
  guildRoster:async()=>roster,mailTarget:async()=>null,mailFiltered:async()=>false,showPresence:async()=>true};
 let now=100000;
 const ctl=createSocialController({repository:{social},everyone,send:(ws,msg)=>sent.push({ws,msg}),clock:()=>now});
 return {A,B,C,everyone,roster,social,ctl,sent,advance:()=>now+=1000};
}
const deferred=()=>{let resolve;const promise=new Promise(r=>resolve=r);return {promise,resolve}};
function row(h,type,handle="Subject"){
 const msg=h.sent.filter(x=>x.ws==="a"&&x.msg.type===type).at(-1).msg;
 return (type==="social_state"?msg.guild.members:msg.members).find(x=>x.handle===handle);
}
function hidden(h,type){assert.deepEqual([row(h,type).online,row(h,type).last_seen],[false,null]);assert.equal(row(h,type,"Clean").online,true)}
test("guild_presence late Hide overrides stale roster after reverse lookup",async()=>{
 const h=setup(),enter=deferred(),release=deferred();
 h.social.mailFiltered=async(a,b)=>{if(a==="b"){enter.resolve();await release.promise}return false};
 const pending=h.ctl.handle("a",h.A,{type:"guild_presence"});await enter.promise;h.B.showPresence=false;release.resolve();await pending;
 hidden(h,"guild_presence");
 h.B.showPresence=true;h.advance();await h.ctl.handle("a",h.A,{type:"guild_presence"});assert.equal(row(h,"guild_presence").online,true);
});
test("social_get guild rows render only after outstanding friend queries",async()=>{
 const h=setup(),enter=deferred(),release=deferred();
 h.social.mailFiltered=async(a,b)=>{if(a==="c"&&++h.cleanReads===2){enter.resolve();await release.promise}return false};h.cleanReads=0;
 // The old implementation renders guild first, then begins friend queries.
 // Hold the last friend policy read, independently of roster queries.
 const pending=h.ctl.handle("a",h.A,{type:"social_get"});await enter.promise;h.B.showPresence=false;release.resolve();await pending;
 hidden(h,"social_state");
});
test("guild pull fails closed for a reverse shield read error",async()=>{
 const h=setup();h.social.mailFiltered=async(a,b)=>{if(a==="b")throw Error("unavailable");return false};
 await h.ctl.handle("a",h.A,{type:"guild_presence"});hidden(h,"guild_presence");
});
test("guild pull rechecks durable Hide when the target already left",async()=>{
 const h=setup();
 // Record a last-seen marker through the regular presence hook.
 await h.ctl.presenceJoin("b",h.B);await h.ctl.presenceLeave(h.B);h.everyone.delete("b");
 h.social.showPresence=async(a)=>a!=="b";
 await h.ctl.handle("a",h.A,{type:"guild_presence"});hidden(h,"guild_presence");
});
test("guild pull fails closed if fresh durable presence cannot be read",async()=>{
 const h=setup();h.social.showPresence=async(a)=>{if(a==="b")throw Error("unavailable");return true};
 await h.ctl.handle("a",h.A,{type:"guild_presence"});hidden(h,"guild_presence");
});
