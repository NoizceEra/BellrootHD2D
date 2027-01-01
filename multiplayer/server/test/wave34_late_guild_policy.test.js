"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createSocialController}=require("../world_social_controller");
const deferred=()=>{let resolve;const promise=new Promise(r=>resolve=r);return {promise,resolve}};
const tick=()=>new Promise(r=>setImmediate(r));
function setup({friends=false}={}){
 const mk=id=>({id,accountId:id,characterId:id,joined:true,socialEnabled:true,name:id,showPresence:true,inst:{map:"chimecross"},blockedAccounts:new Set()});
 const a=mk("a"),b=mk("b"),c=mk("c"),ppl=[a,b,c],everyone=new Map(ppl.map(x=>[x.id,x])),sent=[],prefs=new Map(ppl.map(x=>[x.id,true])),blocks=new Set();
 let now=100000,hold=false,claimed=false,bRead=false;
 const entered=deferred(),release=deferred();
 const social={
  mailTarget:async()=>null,
  mailFiltered:async(actor,viewer)=>blocks.has(actor+":"+viewer),
  guildRoster:async()=>({name:"Guild",members:ppl.map(x=>({account_id:x.id,handle:x.name,role:"member",show_presence:prefs.get(x.id)}))}),
  state:async(account)=>({friends:friends&&account==="a"?[b,c].map(x=>({account_id:x.id,handle:x.id,status:"friend",share_presence:true})):[],guild:{name:"Guild"}}),
  // Sample B before C releases: the old result is intentionally stale
  // even if another policy mutation commits while C is suspended.
  showPresence:async(id)=>{const read=prefs.get(id);if(hold&&id==="b")bRead=true;
   if(hold&&id==="c"&&!claimed){claimed=true;entered.resolve();await release.promise;}return read;},
  mutate:async(id,action,msg)=>{
   if(action==="privacy"){prefs.set(id,msg.enabled);return {policy:{showPresence:msg.enabled}}}
   if(action==="block"){blocks.add(id+":"+msg.handle);return {policy:{blockedAccount:msg.handle}}}
   if(action==="unblock"){blocks.delete(id+":"+msg.handle);return {}}
   throw Error("unexpected action");
  }
 };
 const ctl=createSocialController({repository:{social},everyone,send:(ws,msg)=>sent.push({ws,msg}),clock:()=>now,
  onMutate:(peer,action,result)=>{
   if(action==="privacy")peer.showPresence=result.policy.showPresence;
   if(action==="block")peer.blockedAccounts.add(result.policy.blockedAccount);
  }});
 async function join(){everyone.set("b",b);ctl.presenceJoin("b",b);await tick()}
 function begin(type){hold=true;return ctl.handle("a",a,{type})}
 function step(){now+=1000}
 async function leave(){ctl.presenceLeave(b);everyone.delete("b");await tick()}
 function last(type,handle="b",friend=false){const msg=sent.filter(x=>x.ws==="a"&&x.msg.type===(type==="social_get"?"social_state":type)).at(-1).msg;
  return (type==="social_get"?(friend?msg.friends:msg.guild.members):msg.members).find(x=>x.handle===handle)}
 return {a,b,c,ctl,social,sent,prefs,blocks,entered,release,join,begin,step,leave,last,read:()=>bRead};
}
const hidden=row=>assert.deepEqual([row.online,row.last_seen],[false,null]);
for(const type of ["guild_presence","social_get"]){
 for(const action of ["privacy","block"]){
  test(type+" must hide an already sampled member after late "+action+" and disconnect",async()=>{
   const h=setup();await h.join();h.step();const pending=h.begin(type);await h.entered.promise;assert(h.read());
   await h.ctl.handle("b",h.b,{type:"social_action",action,...(action==="privacy"?{enabled:false}:{handle:"a"})});
   h.step();await h.leave();h.release.resolve();await pending;
   hidden(h.last(type));assert.equal(h.last(type,"c").online,true);
   // A new pull must remain protected, even if the disconnected peer no
   // longer has cached shields in everyone.
   h.step();await h.ctl.handle("a",h.a,{type});hidden(h.last(type));
   if(action==="privacy"){
    h.step();await h.join();await h.ctl.handle("b",h.b,{type:"social_action",action:"privacy",enabled:true});
    h.step();await h.ctl.handle("a",h.a,{type});assert.equal(h.last(type).online,true);
    h.step();await h.leave();h.step();await h.ctl.handle("a",h.a,{type});assert.equal(typeof h.last(type).last_seen,"number");
   }
  });
 }
}
test("friend pull suppresses a logout timestamp newer than its policy read",async()=>{
 const h=setup({friends:true});await h.join();h.step();const pending=h.begin("social_get");await h.entered.promise;assert(h.read());
 await h.ctl.handle("b",h.b,{type:"social_action",action:"block",handle:"a"});h.step();await h.leave();h.release.resolve();await pending;
 hidden(h.last("social_get","b",true));assert.equal(h.last("social_get","c",true).online,true);
});
test("ordinary visible logout retains its timestamp for a fresh policy read",async()=>{
 const h=setup();await h.join();h.step();const pending=h.begin("guild_presence");await h.entered.promise;assert(h.read());
 h.step();await h.leave();h.release.resolve();await pending;
 // Conservative in-flight snapshot cannot disclose a departure it did
 // not freshly authorize, but ordinary next refresh recovers visibility.
 hidden(h.last("guild_presence"));h.step();await h.ctl.handle("a",h.a,{type:"guild_presence"});
 assert.deepEqual([h.last("guild_presence").online,h.last("guild_presence").last_seen],[false,102000]);
});

test("block committing after disconnect invalidates an older offline stamp",async()=>{
 const h=setup();await h.join();h.step();
 const enter=deferred(),commit=deferred(),original=h.social.mutate;
 h.social.mutate=async(...args)=>{enter.resolve();await commit.promise;return original(...args)};
 const action=h.ctl.handle("b",h.b,{type:"social_action",action:"block",handle:"a"});await enter.promise;
 h.step();await h.leave();h.step();
 const pull=h.begin("guild_presence");await h.entered.promise;assert(h.read());
 commit.resolve();await action;h.release.resolve();await pull;
 hidden(h.last("guild_presence"));assert.equal(h.last("guild_presence","c").online,true);
});
