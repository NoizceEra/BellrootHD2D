"use strict";

const {test}=require("node:test");
const assert=require("node:assert/strict");
const {ROSTER,createEncounters}=require("../underroot_encounters_candidate");
const {centers}=require("../content/underroot_routes_candidate.json");

const CALLINGS=Object.freeze({
 bellstaff:{damage:12},
 bow:{damage:10},
 blades:{damage:15},
 hammer:{damage:19},
 windhook:{damage:13}
});

const authoredSpawn=(region,row)=>({
 x:centers[region][0]+row[1],
 z:centers[region][1]+row[2]
});

test("all base callings defeat all authored foes with guarded direct attacks",()=>{
 let pairs=0;
 for(const [region,rows] of Object.entries(ROSTER)){
  for(const row of rows){
   const [foeId]=row;
   for(const [kit,{damage}] of Object.entries(CALLINGS)){
    const sim=createEncounters(region,`matrix:${kit}:${foeId}`);
    const spawn=authoredSpawn(region,row);
    const initial=sim.snapshot().find(foe=>foe.id===foeId);
    let expected=initial.hp;
    let result;
    do{
     result=sim.attack(spawn,foeId,kit);
     expected=Math.max(0,expected-damage);
     assert.deepEqual(result,{
      ok:true,target:foeId,hp:expected,max_hp:initial.max_hp,
      defeated:expected===0
     },`${kit} versus ${foeId}`);
    }while(expected>0);
    assert.equal(sim.snapshot().find(foe=>foe.id===foeId).hp,0);
    assert.deepEqual(sim.attack(spawn,foeId,kit),{ok:false,code:"invalid_target"},`${kit} cannot replay a dead target`);
    pairs++;
   }
  }
 }
 assert.equal(pairs,30);

 const lumenRows=ROSTER.underroot_lumenwater;
 const bonewatch=lumenRows.find(row=>row[0]==="bonewatch");
 const moth=lumenRows.find(row=>row[0]==="lantern_moth");
 const spawn=authoredSpawn("underroot_lumenwater",bonewatch);
 const guard=createEncounters("underroot_lumenwater","guards");
 for(const kit of [undefined,null,"","kit:0","Bellstaff","unknown"])
  assert.deepEqual(guard.attack(spawn,"bonewatch",kit),{ok:false,code:"invalid_target"});
 assert.deepEqual(
  guard.attack(authoredSpawn("underroot_lumenwater",moth),"bonewatch","bellstaff"),
  {ok:false,code:"out_of_range"}
 );

 const first=createEncounters("underroot_lumenwater","independent:first");
 const second=createEncounters("underroot_lumenwater","independent:second");
 assert.equal(first.attack(spawn,"bonewatch","hammer").hp,29);
 assert.equal(first.snapshot().find(foe=>foe.id==="bonewatch").hp,29);
 assert.equal(second.snapshot().find(foe=>foe.id==="bonewatch").hp,48);
});
