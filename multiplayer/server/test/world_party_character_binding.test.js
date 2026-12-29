"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties}=require("../world_parties");
function setup(){
 let now=100000;
 const peers=new Map(),events=[];
 const canReceive=p=>p.joined&&(!p.accountId||Boolean(p.characterId));
 const parties=createWorldParties({peers,canReceive,near:()=>true,
  send:(ws,msg)=>events.push({ws,msg}),clock:()=>now});
 function member(id,characterId){const ws={},p={id,name:characterId||"Lobby",joined:true,accountId:"acct-"+id,characterId};peers.set(ws,p);return {ws,p}}
 function action(m,msg){parties.handle(m.ws,m.p,msg)}
 function received(m,type){return events.filter(e=>e.ws===m.ws&&e.msg.type===type).map(e=>e.msg)}
 function invite(a,b){action(a,{type:"party_invite",target_id:b.p.id});return received(b,"party_invite").at(-1)?.invite_id}
 function accept(b,id){action(b,{type:"party_accept",invite_id:id})}
 const a=member("a","A"),b=member("b","B");
 return {peers,events,parties,member,action,received,invite,accept,a,b,advance:ms=>now+=ms};
}
test("selected character gate refuses lobby invite without spending cooldown",()=>{
 const s=setup(),lobby=s.member("lobby",null);
 assert.equal(s.invite(s.a,lobby),undefined);
 assert.equal(s.received(s.a,"error").at(-1).code,"party_target_unavailable");
 assert.equal(s.a.p.lastPartyInvite,undefined);
 assert.equal(s.received(lobby,"party_state").length,0);
 assert(s.invite(s.a,s.b));
});
test("held seat cannot be reclaimed until owned character matches; alternate removes it",()=>{
 for(const chosen of ["B","Alternate"]){
  const s=setup(),id=s.invite(s.a,s.b);s.accept(s.b,id);
  s.parties.onDisconnect(s.b.ws,s.b.p);s.peers.delete(s.b.ws);
  const lobby=s.member("b",null);
  assert.equal(s.parties.restore(lobby.ws,lobby.p),null);
  assert.equal(s.parties.heldSeatFor("b").characterId,"B");
  assert.equal(s.received(lobby,"party_state").length,0);
  assert.equal(s.parties.memberPeers(s.a.p).length,1);
  lobby.p.characterId=chosen;lobby.p.name=chosen;
  const restored=s.parties.restore(lobby.ws,lobby.p);
  assert.equal(s.parties.heldSeatFor("b"),null);
  if(chosen==="B"){assert(restored);assert.equal(s.parties.memberPeers(s.a.p).length,2);assert.equal(s.received(lobby,"party_state").at(-1).members.length,2)}
  else{assert.equal(restored,null);assert.equal(s.received(lobby,"party_state").length,0);assert.equal(s.parties.memberPeers(s.a.p).length,1)}
 }
});
test("changing either character invalidates pending consent even outside a party",()=>{
 for(const who of ["a","b"]){
  const s=setup(),id=s.invite(s.a,s.b);
  assert(id);s.parties.onCharacterSwitch(s[who].ws,s[who].p);
  s[who].p.characterId="Alternate";
  s.accept(s.b,id);
  assert.equal(s.received(s.b,"error").at(-1).code,"invalid_party_invite");
  assert.equal(s.parties.partyCount(),0);
  s.advance(3000);const fresh=s.invite(s.a,s.b);assert(fresh&&fresh!==id);
  s.accept(s.b,fresh);assert.equal(s.parties.partyCount(),1);
 }
});
