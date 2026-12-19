"use strict";
// Ephemeral invitation-only groups (max 4). Authored for shared-world social
// play; membership alone grants nothing — rewards additionally require
// server-validated proximity + recent contribution (world_progression.js).
const {randomUUID}=require("node:crypto");
const MAX_MEMBERS=4, INVITE_TTL_MS=30000;
function createWorldParties({peers,send,near,clock=Date.now}){
 const parties=new Map(),invites=new Map();
 function peerById(id){for(const [ws,p]of peers)if(p.joined&&p.id===id)return {ws,p};return null}
 function members(party){return [...party.members].map(id=>peerById(id)?.p).filter(Boolean).map(p=>({id:p.id,name:p.name}))}
 function broadcastParty(party){for(const id of party.members){const entry=peerById(id);if(entry)send(entry.ws,{type:"party_state",id:party.id,leader:party.leader,members:members(party)})}}
 // Dead invites must not hold anti-spam slots: purge every pending invite
 // touching a peer who disconnects/switches character or who just joined a
 // party (their other invites can no longer be accepted).
 function purgeInvitesFor(id){for(const [inviteId,pending]of invites)if(pending.source===id||pending.target===id)invites.delete(inviteId)}
 // A partyId naming no live party (defensive: partial teardown) must not
 // wedge the peer out of inviting/accepting forever.
 function normalize(p){if(p.partyId&&!parties.has(p.partyId))p.partyId=null}
 function invite(ws,p,msg,blockedAccounts){
  normalize(p);
  const target=peerById(msg.target_id);
  if(target)normalize(target.p);
  if(typeof msg.target_id!=="string"||!target||target.p.id===p.id||target.p.partyId||
     blockedAccounts.has(target.p.accountId)||!near(p,target.p,20)||p.partyId&&parties.get(p.partyId)?.leader!==p.id){
   send(ws,{type:"error",code:"party_target_unavailable"});return;
  }
  const party=p.partyId?parties.get(p.partyId):null;
  if(party&&party.members.size>=MAX_MEMBERS){send(ws,{type:"error",code:"party_full"});return}
  // Anti-spam: prune first so rejections below never consume the cooldown.
  // One pending invite per source+target (the original stays acceptable),
  // and a source may hold at most its party's open slots in pending invites,
  // so a few inviters cannot fill the instance-wide cap for everyone.
  for(const [id,pending] of invites)if(pending.expires<clock())invites.delete(id);
  let pendingFromSource=0;
  for(const pending of invites.values()){
   if(pending.source!==p.id)continue;
   if(pending.target===target.p.id){send(ws,{type:"error",code:"party_invite_cooldown"});return}
   pendingFromSource++;
  }
  if(pendingFromSource>=MAX_MEMBERS-(party?party.members.size:1)||invites.size>=100){
   send(ws,{type:"error",code:"party_invites_busy"});return;
  }
  if(clock()-(p.lastPartyInvite||0)<3000){send(ws,{type:"error",code:"party_invite_cooldown"});return}
  p.lastPartyInvite=clock();
  const inviteId=randomUUID();invites.set(inviteId,{source:p.id,target:target.p.id,expires:clock()+INVITE_TTL_MS});
  send(target.ws,{type:"party_invite",invite_id:inviteId,from:p.id,name:p.name,expires_at:clock()+INVITE_TTL_MS});
  send(ws,{type:"party_invite_sent",target:target.p.id});
 }
 function accept(ws,p,msg,blockedAccounts){
  if(typeof msg.invite_id!=="string")return send(ws,{type:"error",code:"invalid_party_invite"});
  const inv=invites.get(msg.invite_id);
  if(!inv || inv.target!==p.id){send(ws,{type:"error",code:"invalid_party_invite"});return}
  invites.delete(msg.invite_id);
  normalize(p);
  const sender=peerById(inv.source);
  if(sender)normalize(sender.p);
  if(inv.expires<clock()||!sender||blockedAccounts.has(sender.p.accountId)||p.partyId||!near(sender.p,p,20)){
   send(ws,{type:"error",code:"invalid_party_invite"});return;
  }
  let party=sender.p.partyId?parties.get(sender.p.partyId):null;
  if(party && (party.leader!==sender.p.id||party.members.size>=MAX_MEMBERS)){
   send(ws,{type:"error",code:"party_full"});return;
  }
  if(!party){party={id:randomUUID(),leader:sender.p.id,members:new Set([sender.p.id])};
   sender.p.partyId=party.id;parties.set(party.id,party);}
  party.members.add(p.id);p.partyId=party.id;purgeInvitesFor(p.id);broadcastParty(party);
 }
 function leave(ws,p){
  if(!p.partyId)return;
  if(!parties.has(p.partyId)){p.partyId=null;send(ws,{type:"party_left"});return}
  const party=parties.get(p.partyId);party.members.delete(p.id);p.partyId=null;
  send(ws,{type:"party_left"});
  if(party.members.size===0){parties.delete(party.id);return;}
  if(party.leader===p.id)party.leader=party.members.values().next().value;
  broadcastParty(party);
 }
 function onDisconnect(ws,p){purgeInvitesFor(p.id);leave(ws,p)}
 function handle(ws,p,msg,blockedAccounts=new Set()){
  if(!["party_invite","party_accept","party_leave"].includes(msg.type))return false;
  if(!p.joined)return true;
  if(msg.type==="party_invite")invite(ws,p,msg,blockedAccounts);
  else if(msg.type==="party_accept")accept(ws,p,msg,blockedAccounts);
  else leave(ws,p);
  return true;
 }
 function memberPeers(peer){const party=peer?.partyId?parties.get(peer.partyId):null;
  return party?[...party.members].map(id=>peerById(id)?.p).filter(Boolean):[]}
 return {handle,onDisconnect,partyCount:()=>parties.size,memberPeers};
}
module.exports={createWorldParties,MAX_MEMBERS};
