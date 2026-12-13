"use strict";
const test=require("node:test"),assert=require("node:assert/strict");
const {createDuels,RULES}=require("../world_duels");
const callings=["bellstaff","bow","blades","hammer","windhook"];
async function run(c1,c2,first,distance,policy){
 let now=10000;const inst={map:"chimecross"},out=[],peers=new Map();
 const a={id:"a",name:"a",accountId:"a",characterId:"a",classId:c1,joined:true,mode:"input_v1",inst,x:-30,z:19},b={...a,id:"b",name:"b",accountId:"b",characterId:"b",classId:c2,x:-30+distance};
 for(const p of [a,b])peers.set(p.id,p);
 const d=createDuels({enabled:true,everyone:peers,ready:()=>true,send:(ws,m)=>out.push({ws,...m}),clock:()=>now});
 const send=(p,type,extra={})=>d.handle(p.id,p,{type,...extra});
 const last=(p,type)=>out.findLast(m=>m.ws===p.id&&m.type===type);
 await send(a,"duel_challenge",{target_id:b.id});
 await send(b,"duel_accept",{invite_id:last(b,"duel_invite").invite_id});
 const id=last(a,"duel_start").duel_id;now+=RULES.countdown;
 const order=first?[b,a]:[a,b];let actions=0,packets=0;
 for(let step=0;step<100&&d.active(a);step++){
  for(const p of order){
   if(!d.active(p))break;
   await send(p,"duel_status",{duel_id:id});
   const state=last(p,"duel_state");
   const action=policy==="tactical"&&state.tactic_ready_ms===0&&state.energy>=state.tactic_cost&&step%3===0?"duel_tactic":state.signature_ready_ms===0&&state.energy>=30?"duel_signature":"duel_strike";
   await send(p,action,{duel_id:id});actions++;
   for(const m of out.slice(packets)){if(m.type==="duel_state"||m.type==="duel_end"){assert(m.hp>=0&&m.hp<=100);assert(m.energy>=0&&m.energy<=100)}}
   packets=out.length;
  }
  now+=RULES.cooldown;d.tick();
 }
 assert(!d.active(a)&&!d.active(b));const result=last(a,"duel_end");assert(result&&["knockout","time_limit"].includes(result.reason));
 assert.equal(last(b,"duel_end").winner_id,result.winner_id);
 return {winner:result.winner_id==="a"?c1:result.winner_id==="b"?c2:"draw",actions};
}
test("all 25 ordered calling pairs, both initiative orders, two ranges and policies",async()=>{
 const wins=Object.fromEntries(callings.map(c=>[c,0]));let draws=0,total=0;
 for(const a of callings)for(const b of callings)for(const first of [false,true])for(const distance of [2,2.9])for(const policy of ["basic","tactical"]){
  const r=await run(a,b,first,distance,policy);total++;if(r.winner==="draw")draws++;else wins[r.winner]++;
 }
 assert.equal(total,200);assert.equal(Object.values(wins).reduce((a,b)=>a+b,0)+draws,total);
 console.log("PVP_MATCHUP_MATRIX",JSON.stringify({total,wins,draws,scope:"stationary deterministic policies; not human balance"}));
});
