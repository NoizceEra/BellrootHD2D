"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {WebSocket}=require("ws"),{createApp}=require("../index");
function connect(url){return new Promise((resolve,reject)=>{const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject)})}
function listen(ws){const msgs=[];ws.on("message",raw=>{try{msgs.push(JSON.parse(String(raw)))}catch{}});return async fn=>{
 const end=Date.now()+3500;
 while(Date.now()<end){const found=msgs.find(fn);if(found)return found;await new Promise(r=>setTimeout(r,15))}
 throw Error("Missing expected party packet "+JSON.stringify(msgs.slice(-5)));
}}
test("real WebSocket players form party with consenting invitee, and leave updates roster",async()=>{
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app,a,b,c;
 try{
  app=createApp({host:"127.0.0.1",port:0});const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  a=await connect(base);b=await connect(base);const wa=listen(a),wb=listen(b);
  a.send(JSON.stringify({type:"join",name:"PartyA",class_id:"bow"}));
  b.send(JSON.stringify({type:"join",name:"PartyB",class_id:"sage"}));
  const aa=await wa(m=>m.type==="welcome");
  const bb=await wb(m=>m.type==="welcome");
  assert(aa.features.includes("parties_v1"));
  a.send(JSON.stringify({type:"party_invite",target_id:bb.id}));
  const invite=await wb(m=>m.type==="party_invite");
  b.send(JSON.stringify({type:"party_accept",invite_id:invite.invite_id}));
  const state=await wa(m=>m.type==="party_state"&&m.members.length===2);
  assert(state.members.some(p=>p.id===aa.id)&&state.members.some(p=>p.id===bb.id));
  c=await connect(base);
  const outsider=[];
  c.on("message",raw=>{try{outsider.push(JSON.parse(String(raw)))}catch{}});
  c.send(JSON.stringify({type:"join",name:"PartyOutsider",class_id:"hammer"}));
  await new Promise(r=>setTimeout(r,100));
  a.send(JSON.stringify({type:"chat",channel:"party",text:"Private rally at Cloudgrove"}));
  const partyChat=await wb(m=>m.type==="chat"&&m.channel==="party");
  assert.equal(partyChat.text,"Private rally at Cloudgrove");
  await new Promise(r=>setTimeout(r,100));
  assert(!outsider.some(m=>m.type==="chat"&&m.channel==="party"));
  b.send(JSON.stringify({type:"party_leave"}));
  assert.equal((await wb(m=>m.type==="party_left")).type,"party_left");
  assert.equal((await wa(m=>m.type==="party_state"&&m.members.length===1)).leader,aa.id);
 }finally{
  for(const ws of [a,b,c])if(ws)ws.terminate();
  if(app)await app.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});
test("abnormal drop holds party seat; guest reconnect restores it, clean close does not",async()=>{
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app,a,b,a2,b2;
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey:"party-grace-test-signing-key-0123456789"});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  a=await connect(base);b=await connect(base);const wa=listen(a),wb=listen(b);
  a.send(JSON.stringify({type:"join",name:"GraceA",class_id:"bow"}));
  b.send(JSON.stringify({type:"join",name:"GraceB",class_id:"sage"}));
  const aa=await wa(m=>m.type==="welcome"),bb=await wb(m=>m.type==="welcome");
  assert.equal(typeof aa.guest_session,"string");
  a.send(JSON.stringify({type:"party_invite",target_id:bb.id}));
  const invite=await wb(m=>m.type==="party_invite");
  b.send(JSON.stringify({type:"party_accept",invite_id:invite.invite_id}));
  await wa(m=>m.type==="party_state"&&m.members.length===2);
  // Network drop: survivor sees the seat held as away, not removed.
  a.terminate();
  const away=await wb(m=>m.type==="party_state"&&m.members.some(p=>p.id===aa.id&&p.online===false));
  assert.equal(away.members.length,2);
  // Party chat during the outage is not backlogged to the returner.
  b.send(JSON.stringify({type:"chat",channel:"party",text:"while you were gone"}));
  await new Promise(r=>setTimeout(r,100));
  a2=await connect(base);const wa2=listen(a2);
  a2.send(JSON.stringify({type:"join",session:aa.guest_session,name:"Impostor",class_id:"hammer"}));
  const restored=await wa2(m=>m.type==="party_state"&&m.members.length===2&&m.members.every(p=>p.online));
  assert(restored.members.some(p=>p.id===aa.id)&&restored.members.some(p=>p.id===bb.id));
  await new Promise(r=>setTimeout(r,150));
  // Clean close: no seat held, roster shrinks immediately.
  a2.close(1000);
  const shrunk=await wb(m=>m.type==="party_state"&&m.members.length===1);
  assert.equal(shrunk.members[0].id,bb.id);
 }finally{
  for(const ws of [a,b,a2,b2])if(ws)ws.terminate();
  if(app)await app.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});
test("real WebSocket decline notifies inviter; leader kick removes member",async()=>{
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app,a,b,c;
 try{
  app=createApp({host:"127.0.0.1",port:0});const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  a=await connect(base);b=await connect(base);const wa=listen(a),wb=listen(b);
  a.send(JSON.stringify({type:"join",name:"KickA",class_id:"bow"}));
  b.send(JSON.stringify({type:"join",name:"KickB",class_id:"sage"}));
  const aa=await wa(m=>m.type==="welcome"),bb=await wb(m=>m.type==="welcome");
  // Decline over the wire: inviter is notified, no party forms.
  a.send(JSON.stringify({type:"party_invite",target_id:bb.id}));
  const invite=await wb(m=>m.type==="party_invite");
  b.send(JSON.stringify({type:"party_decline",invite_id:invite.invite_id}));
  const declined=await wa(m=>m.type==="party_invite_declined");
  assert.equal(declined.by,bb.id);
  // Decline rests the pair: re-invite past the 3s cooldown still refuses.
  await new Promise(r=>setTimeout(r,3100));
  a.send(JSON.stringify({type:"party_invite",target_id:bb.id}));
  assert.equal((await wa(m=>m.type==="error"&&m.code==="party_invite_cooldown")).code,"party_invite_cooldown");
  // A different target accepts, then the leader kicks them.
  c=await connect(base);const wc=listen(c);
  c.send(JSON.stringify({type:"join",name:"KickC",class_id:"sage"}));
  const cc=await wc(m=>m.type==="welcome");
  a.send(JSON.stringify({type:"party_invite",target_id:cc.id}));
  const invite2=await wc(m=>m.type==="party_invite");
  c.send(JSON.stringify({type:"party_accept",invite_id:invite2.invite_id}));
  await wa(m=>m.type==="party_state"&&m.members.length===2);
  // Non-leader kick is refused over the wire too.
  c.send(JSON.stringify({type:"party_kick",target_id:aa.id}));
  assert.equal((await wc(m=>m.type==="error"&&m.code==="party_kick_unavailable")).code,"party_kick_unavailable");
  a.send(JSON.stringify({type:"party_kick",target_id:cc.id}));
  const kicked=await wc(m=>m.type==="party_kicked");
  assert.equal(kicked.by,aa.id);
  const shrunk=await wa(m=>m.type==="party_state"&&m.members.length===1);
  assert.equal(shrunk.members[0].id,aa.id);
  assert.equal((await wa(m=>m.type==="party_kick_sent")).target,cc.id);
 }finally{
  for(const ws of [a,b,c])if(ws)ws.terminate();
  if(app)await app.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});
