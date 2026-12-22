"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,HIDDEN_BROADCAST_WARN_MS}=require("../world_social");
const {createSocialController}=require("../world_social_controller");
function setup(){
 let now=100000;const seen=[];
 const a={},b={};
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,accountId:"acct-a",characterId:"char-a",socialEnabled:true,inst:{map:"chimecross"}};
 const bob={id:"b",name:"Bob",joined:true,x:5,z:0,accountId:"acct-b",characterId:"char-b",socialEnabled:true,inst:{map:"chimecross"}};
 const peers=new Map([[a,alice],[b,bob]]);
 const near=(p,o,r)=>Math.hypot(p.x-o.x,p.z-o.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,near,clock:()=>now});
 return {a,b,alice,bob,peers,social,seen,advance:ms=>{now+=ms},
  notices:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="social_notice").map(e=>e.msg.notice),
  chats:(ws,ch)=>seen.filter(e=>e.ws===ws&&e.msg.type==="chat"&&e.msg.channel===ch)};
}
test("hidden sender speaking in world chat is warned once per window; line still delivers",()=>{
 const s=setup();s.alice.showPresence=false;
 s.social.handle(s.a,s.alice,{type:"chat",channel:"world",text:"hello world"});
 assert.equal(s.chats(s.b,"world").length,1,"voluntary speech still delivers");
 assert.equal(s.notices(s.a).length,1,"sender warned");
 assert.match(s.notices(s.a)[0],/presence is hidden.*world chat shows your name.*recent history/);
 assert.equal(s.notices(s.b).length,0,"warning is sender-only");
 s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"world",text:"again"});
 assert.equal(s.notices(s.a).length,1,"throttled inside the window");
 s.advance(HIDDEN_BROADCAST_WARN_MS);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"world",text:"later"});
 assert.equal(s.notices(s.a).length,2,"warns again after the window");
});
test("visible sender and local channels never warn",()=>{
 const s=setup();
 s.social.handle(s.a,s.alice,{type:"chat",channel:"world",text:"hi"});
 assert.equal(s.notices(s.a).length,0,"visible sender");
 s.alice.showPresence=false;s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"nearby",text:"hi nearby"});
 assert.equal(s.chats(s.b,"nearby").length,1);
 assert.equal(s.notices(s.a).length,0,"nearby stays local");
 s.alice.partyId="p1";s.bob.partyId="p1";s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"party",text:"hi party"});
 assert.equal(s.chats(s.b,"party").length,1);
 assert.equal(s.notices(s.a).length,0,"party already shares presence");
});
test("hidden sender speaking in guild chat is warned; throttle shared with world",async()=>{
 const s=setup();s.alice.showPresence=false;
 const repository={social:{guildRecipients:async()=>["acct-a","acct-b"]}};
 const ctl=createSocialController({repository,everyone:s.peers,send:(ws,msg)=>s.seen.push({ws,msg}),clock:()=>100000});
 await ctl.handle(s.a,s.alice,{type:"social_guild_chat",text:"guild hello"});
 assert.equal(s.chats(s.b,"guild").length,1,"guild line still delivers");
 assert.equal(s.notices(s.a).length,1,"sender warned");
 assert.match(s.notices(s.a)[0],/guild chat shows your name/);
 assert.equal(s.notices(s.b).length,0,"warning is sender-only");
 // Same peer, world channel, inside the window: no second warning.
 s.social.handle(s.a,s.alice,{type:"chat",channel:"world",text:"world hello"});
 assert.equal(s.notices(s.a).length,1,"one throttle across world+guild");
});
