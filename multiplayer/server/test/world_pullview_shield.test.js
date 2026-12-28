"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createMailPresence}=require("../world_mail");
const {createSocialController}=require("../world_social_controller");
const {createWorldParties}=require("../world_parties");
// Pull-view shield parity (after #858 async shields): push surfaces
// (guild presence broadcast, who, LFG) honour mute/block/ignore in
// both directions, but the pull views did not — guild rosterView
// and the friends snapshot exposed online/region/last-seen past the
// viewer's own shields and past the subject's live shields, and
// party marker rows stopped filtering once the setter went offline.
const shields=()=>({muted:new Set(),blockedIds:new Set(),
 blockedAccounts:new Set(),mutedAccounts:new Set()});
test("guild roster pull view honours viewer and subject shields",async()=>{
 const everyone=new Map(),seen=[];
 const roster={name:"Grove Keepers",members:[
  {account_id:"acct-a",handle:"Alice",role:"leader",show_presence:true},
  {account_id:"acct-b",handle:"Bob",role:"member",show_presence:true},
  {account_id:"acct-c",handle:"Cara",role:"member",show_presence:true},
  {account_id:"acct-d",handle:"Dana",role:"member",show_presence:true},
  {account_id:"acct-e",handle:"Eve",role:"member",show_presence:true}]};
 const directory={async guildRoster(){return roster},
  async mailTarget(){return null},
  // Eve durably blocked Alice; directional recipient->sender.
  async mailFiltered(recipient,sender){return recipient==="acct-e"&&sender==="acct-a"}};
 const mail=createMailPresence({send:(ws,msg)=>seen.push({ws,msg}),
  everyone,clock:()=>1000000,directory});
 const mk=(id,handle,acct,extra={})=>{const ws={};
  const peer={id,name:handle,joined:true,characterId:"char-"+id,
   accountId:acct,socialEnabled:true,...shields(),...extra};
  everyone.set(ws,peer);return{ws,peer}};
 const a=mk("id-a","Alice","acct-a"),b=mk("id-b","Bob","acct-b"),
  c=mk("id-c","Cara","acct-c"),d=mk("id-d","Dana","acct-d"),
  e=mk("id-e","Eve","acct-e");
 // Alice durably muted Bob; Cara session-muted Alice; Dana clean.
 a.peer.mutedAccounts.add("acct-b");
 c.peer.muted.add("id-a");
 await mail.onJoin(b.ws,b.peer);await mail.onLeave(b.peer); // last-seen stamp
 everyone.set(b.ws,b.peer); // Bob back online for the pull
 await mail.onJoin(e.ws,e.peer);await mail.onLeave(e.peer);
 everyone.delete(e.ws); // Eve offline with a last-seen stamp
 await mail.handle(a.ws,a.peer,{type:"guild_presence"});
 const view=seen.filter(e=>e.ws===a.ws&&e.msg.type==="guild_presence").at(-1).msg;
 const by=Object.fromEntries(view.members.map(m=>[m.handle,m]));
 assert.equal(by.Alice.online,true,"self always visible");
 assert.deepEqual([by.Bob.online,by.Bob.last_seen],[false,null],
  "viewer-muted member reads offline, no last-seen");
 assert.deepEqual([by.Cara.online,by.Cara.last_seen],[false,null],
  "member who shielded the viewer is not exposed to them");
 assert.equal(by.Dana.online,true,"unshielded member still online");
 assert.deepEqual([by.Eve.online,by.Eve.last_seen],[false,null],
  "offline member who durably blocked viewer: no last-seen leak");
 // Alice ignoring Dana by handle hides Dana from Alice; a clean
 // pair (Dana viewing Bob) is unaffected.
 a.peer.ignoreHandles=new Map([["acct-d","Dana"]]);
 await mail.handle(a.ws,a.peer,{type:"guild_presence"});
 const view2=seen.filter(e=>e.ws===a.ws&&e.msg.type==="guild_presence").at(-1).msg;
 assert.equal(view2.members.find(m=>m.handle==="Dana").online,false,
  "handle-ignored member reads offline");
 await mail.handle(b.ws,b.peer,{type:"guild_presence"});
 const bobs=seen.filter(e=>e.ws===b.ws&&e.msg.type==="guild_presence").at(-1).msg;
 assert.equal(bobs.members.find(m=>m.handle==="Alice").online,false,
  "Alice muted Bob, so Bob does not see Alice either");
 await mail.handle(d.ws,d.peer,{type:"guild_presence"});
 const danas=seen.filter(e=>e.ws===d.ws&&e.msg.type==="guild_presence").at(-1).msg;
 assert.equal(danas.members.find(m=>m.handle==="Bob").online,true,
  "clean pair unaffected");
 assert(!JSON.stringify(view).includes("acct-"),"account ids never sent");
});
test("friends snapshot presence honours shields both directions",async()=>{
 const everyone=new Map(),seen=[];
 const friends=[
  {account_id:"acct-b",handle:"Bob",status:"friend",share_presence:true,note:"hi"},
  {account_id:"acct-c",handle:"Cara",status:"friend",share_presence:true,note:"yo"},
  {account_id:"acct-d",handle:"Dana",status:"friend",share_presence:true,note:"hey"},
  {account_id:"acct-e",handle:"Eve",status:"friend",share_presence:true,note:"hm"}];
 const social={async state(){return{show_presence:true,friends,
  blocks:[],mutes:[],guild:null,invites:[]}},
  async mailFiltered(recipient,sender){return recipient==="acct-e"&&sender==="acct-a"}};
 const ctl=createSocialController({repository:{social},everyone,
  send:(ws,msg)=>seen.push({ws,msg}),clock:()=>1000000});
 const mk=(id,handle,acct,extra={})=>{const ws={};
  const peer={id,name:handle,joined:true,characterId:"char-"+id,
   accountId:acct,socialEnabled:true,inst:{map:"chimecross"},
   ...shields(),...extra};
  everyone.set(ws,peer);return{ws,peer}};
 const a=mk("id-a","Alice","acct-a"),b=mk("id-b","Bob","acct-b"),
  c=mk("id-c","Cara","acct-c"),d=mk("id-d","Dana","acct-d"),
  e=mk("id-e","Eve","acct-e");
 a.peer.ignoreHandles=new Map([["acct-b","Bob"]]); // viewer ignored Bob
 c.peer.blockedAccounts.add("acct-a"); // Cara blocked Alice
 await ctl.handle(a.ws,a.peer,{type:"social_get"});
 const state=seen.filter(e=>e.ws===a.ws&&e.msg.type==="social_state").at(-1).msg;
 const by=Object.fromEntries(state.friends.map(f=>[f.handle,f]));
 assert.deepEqual([by.Bob.online,by.Bob.region,by.Bob.last_seen,by.Bob.note],
  [false,null,null,""],"ignored friend: no presence, region, last-seen, note");
 assert.deepEqual([by.Cara.online,by.Cara.region],[false,null],
  "friend who blocked the viewer is not exposed to them");
 assert.deepEqual([by.Dana.online,by.Dana.region,by.Dana.note],
  [true,"chimecross","hey"],"unshielded friend unchanged");
 assert.deepEqual([by.Eve.online,by.Eve.region],[false,null],
  "friend with only a durable shield against viewer is hidden");
});
test("party marker rows keep filtering when the setter is offline",()=>{
 let now=100000;const events=[],peers=new Map();
 const mk=(id,name)=>{const ws={};
  const p={id,name,joined:true,accountId:"acct-"+id,...shields()};
  peers.set(ws,p);return{ws,p}};
 const a=mk("a","Alice"),b=mk("b","Bob"),c=mk("c","Cara");
 const parties=createWorldParties({peers,
  send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const join=(leader,member)=>{now+=3000;
  parties.handle(leader.ws,leader.p,{type:"party_invite",target_id:member.p.id});
  const inv=events.filter(e=>e.ws===member.ws&&e.msg.type==="party_invite").at(-1).msg;
  parties.handle(member.ws,member.p,{type:"party_accept",invite_id:inv.invite_id})};
 join(a,b);join(a,c);
 c.p.mutedAccounts.add("acct-a"); // Cara durably muted the leader
 parties.handle(a.ws,a.p,{type:"party_marker",action:"set",target_id:"b",marker:"bell"});
 const rows=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="party_markers").at(-1).msg.markers;
 assert.deepEqual(rows(c.ws),[],"online setter: shielded viewer sees no row");
 assert.equal(rows(b.ws).length,1,"unshielded member sees the row");
 // Setter disconnects (away seat): row must stay hidden for Cara.
 peers.delete(a.ws);
 parties.handle(c.ws,c.p,{type:"party_marker",action:"list"});
 assert.deepEqual(rows(c.ws),[],"offline setter: durable shield still hides row");
 parties.handle(b.ws,b.p,{type:"party_marker",action:"list"});
 assert.deepEqual(rows(b.ws),[{id:"b",name:"Bob",marker:"bell"}],
  "offline setter: unshielded member still sees the row");
});
