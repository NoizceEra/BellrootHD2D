 "use strict";
// Four individually consenting entrants; session bracket, no rewards or ratings.
const {randomUUID}=require("node:crypto");
function createTournament({valid,start,cancel,send}){
 const brackets=new Map(),byPeer=new Map(),rounds=new Map();
 const held=p=>byPeer.has(p);
 function tell(b,type,extra={}){
  for(const e of b.entries)if(valid(e))send(e.ws,{type,tournament_id:b.id,...extra});
 }
 function abort(b,reason){
  if(!brackets.delete(b.id))return;
  for(const e of b.entries)byPeer.delete(e.p);
  for(const [id,v] of rounds)if(v.b===b){rounds.delete(id);cancel(id)}
  tell(b,"duel_tournament_end",{reason});
 }
 function beginRound(b,entries,round){
  if(!entries.every(valid))return false;
  const id=start(entries);if(typeof id!=="string"||!id)return false;
  rounds.set(id,{b,entries,round});return true;
 }
 function begin(entries){
  if(entries.length!==4||new Set(entries.map(e=>e.p.accountId)).size!==4||entries.some(e=>held(e.p)||!valid(e)))return false;
  const b={id:randomUUID(),entries:entries.slice(),winners:[]};
  brackets.set(b.id,b);for(const e of entries)byPeer.set(e.p,b);
  tell(b,"duel_tournament_state",{round:"semifinals"});
  if(!beginRound(b,entries.slice(0,2),"semi")||!beginRound(b,entries.slice(2,4),"semi")){abort(b,"unavailable");return false}
  return true;
 }
 function result(id,winner,reason){
  const v=rounds.get(id);if(!v)return;rounds.delete(id);
  const b=v.b,e=v.entries.find(e=>e.p===winner);
  if(!e||!["knockout","surrender"].includes(reason)||!b.entries.every(valid)){abort(b,"unavailable");return}
  if(v.round==="final"){
   brackets.delete(b.id);for(const p of b.entries)byPeer.delete(p.p);
   tell(b,"duel_tournament_end",{reason:"complete",champion:e.p.name});return;
  }
  b.winners.push(e);
  if(b.winners.length===2){
   tell(b,"duel_tournament_state",{round:"final"});
   if(!beginRound(b,b.winners,"final"))abort(b,"unavailable");
  }else tell(b,"duel_tournament_state",{round:"awaiting_final"});
 }
 function forget(p){const b=byPeer.get(p);if(b)abort(b,"unavailable")}
 function tick(){for(const b of brackets.values())if(!b.entries.every(valid))abort(b,"unavailable")}
 return {begin,result,forget,tick,held,stats:()=>brackets.size};
}
module.exports={createTournament};
