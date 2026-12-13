"use strict";
const test=require("node:test"),assert=require("node:assert/strict"),{pvpFeatures,permits}=require("../world_pvp_readiness");
const flags={enabled:true,competitive:true,durableRanked:true,guild:true,tournaments:true};
test("missing or failing social schema never advertises PvP",async()=>{
 for(const repository of [{},{social:{ready:async()=>false}},{social:{ready:async()=>{throw Error("offline")}}}]){
  const f=await pvpFeatures({...flags,repository});assert.deepEqual(f,[]);assert(!permits(f,{type:"duel_challenge"}))
 }
});
test("missing durable ranked schema allows practice but never session fallback",async()=>{
 const repository={social:{ready:async()=>true,pvpGuildFor:async()=>null},pvp:{ready:async()=>false}};
 const f=await pvpFeatures({...flags,repository});assert.deepEqual(f,["practice_duels_v1"]);assert(permits(f,{type:"duel_challenge"}));assert(!permits(f,{type:"duel_queue_join",mode:"ranked"}))
});
test("complete schema advertises only enabled modes",async()=>{
 const repository={social:{ready:async()=>true,pvpGuildFor:async()=>null},pvp:{ready:async()=>true}};
 const f=await pvpFeatures({...flags,repository});assert.equal(f.length,5);
 assert(permits(f,{type:"duel_queue_join",mode:"guild2"}));assert(permits(f,{type:"duel_queue_join",mode:"tournament4"}));
 const g=await pvpFeatures({...flags,guild:false,tournaments:false,repository});
 assert(!permits(g,{type:"duel_queue_join",mode:"guild2"}));assert(!permits(g,{type:"duel_queue_join",mode:"tournament4"}));
});
