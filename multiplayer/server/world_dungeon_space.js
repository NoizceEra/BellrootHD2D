"use strict";
const WALLS=Object.freeze([[1,3],[2,3],[3,3],[5,3],[6,3],[7,3],[2,5],[6,5]]);
const RUNES=Object.freeze([{id:"anchor",x:2,z:6},{id:"resonance",x:6,z:6}]);
const CHECKPOINT={x:4,z:3},ENEMIES=[{x:4,z:4},{x:4,z:1}];
const distance=(a,b)=>Math.hypot(a.x-b.x,a.z-b.z);
function createSpace(ids){
 const positions=new Map(ids.map((id,i)=>[id,{x:3+i%2*2,z:8-Math.floor(i/2)}]));
 const last=new Map();
 function move(id,direction,wave,phase,now){
  const directions={north:[0,-1],south:[0,1],west:[-1,0],east:[1,0]};
  const delta=typeof direction==="string"&&Object.hasOwn(directions,direction)?directions[direction]:null;
  const p=positions.get(id);if(!delta||!p)return "dungeon_invalid_move";
  if(now-(last.get(id)||0)<300)return "dungeon_move_cooldown";
  last.set(id,now);const x=p.x+delta[0],z=p.z+delta[1];
  if(x<1||x>7||z<1||z>8||WALLS.some(w=>w[0]===x&&w[1]===z)||z<3&&wave===0)return "dungeon_wall";
  positions.set(id,{x,z});return null;
 }
 function near(id,spot,radius=1.1){const p=positions.get(id);return !!p&&distance(p,spot)<=radius}
 return {move,near,positions,rune:id=>RUNES.find(r=>near(id,r)),enemy:wave=>ENEMIES[wave],
  packet:(id,wave)=>({width:9,height:10,walls:WALLS,runes:RUNES,checkpoint:CHECKPOINT,enemy:ENEMIES[wave],self:id,players:[...positions].map(([id,p])=>({id,...p}))})};
}
module.exports={createSpace,WALLS,RUNES,CHECKPOINT,ENEMIES};
