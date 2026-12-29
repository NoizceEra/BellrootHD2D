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
test("explicit party departure cancels outstanding outgoing invitations, not survivor membership",()=>{
 const s=setup(),c=s.member("c","C");
 s.accept(s.b,s.invite(s.a,s.b));
 const original=s.a.p.partyId;s.advance(3000);
 const old=s.invite(s.a,c);assert(old);
 const epoch=s.a.p.partyConsentEpoch||0;
 s.action(s.a,{type:"party_leave"});assert.equal(s.a.p.partyId,null);
 assert.equal(s.a.p.partyConsentEpoch,epoch+1);
 assert.equal(s.b.p.partyId,original);assert.equal(s.parties.memberPeers(s.b.p).length,1);
 s.accept(c,old);assert.equal(s.received(c,"error").at(-1).code,"invalid_party_invite");
 assert.equal(s.a.p.partyId,null);assert(!c.p.partyId);
 s.advance(3000);const fresh=s.invite(s.a,c);assert(fresh&&fresh!==old);s.accept(c,fresh);
 assert(s.a.p.partyId&&s.a.p.partyId!==original);assert.equal(s.a.p.partyId,c.p.partyId);
});
test("departing without current membership also withdraws outstanding outgoing or incoming consent",()=>{
 for(const who of ["a","b"]){
  const s=setup(),old=s.invite(s.a,s.b);assert(old);
  s.action(s[who],{type:"party_leave"});
  s.accept(s.b,old);assert.equal(s.received(s.b,"error").at(-1).code,"invalid_party_invite");
  assert.equal(s.parties.partyCount(),0);
  s.advance(3000);const fresh=s.invite(s.a,s.b);assert(fresh);s.accept(s.b,fresh);
  assert.equal(s.parties.partyCount(),1);
 }
});
