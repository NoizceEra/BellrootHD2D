 "use strict";
const test=require("node:test"),assert=require("node:assert/strict"),B=require("../world_pvp_balance");
const callings=["bellstaff","bow","blades","hammer","windhook"];
const slot=id=>{const a={p:{classId:id},energy:100,guardUntil:0};B.init(a);return a};
test("25 ordered calling pair profiles are bounded and immutable",()=>{
 for(const a of callings)for(const b of callings){
  const x=slot(a),y=slot(b);assert(Object.isFrozen(x.profile));assert(x.profile.signature.damage>=26&&x.profile.signature.damage<=30);
  assert(x.profile.signature.range>=3.2&&x.profile.signature.range<=4.5);
  assert.equal(B.tactic(x,y,1000,2),null);assert(x.energy>=74&&x.energy<=80);
  assert.equal(B.tactic(x,y,1001,2),"tactic_cooldown");
  const d=B.damage(x,y,x.profile.signature.damage,1001);assert(d>=26&&d<=35);
 }
});
test("five tactics apply bounded effects, range and cooldown",()=>{
 const a=slot("bellstaff"),b=slot("bow");assert.equal(B.tactic(a,b,1000,2),null);
 assert.equal(B.damage(b,a,20,1001),13);assert.equal(B.damage(b,a,20,1002),20);
 assert.equal(B.tactic(b,a,1000,5),"out_of_range");assert.equal(B.tactic(b,a,1000,2),null);
 assert.equal(B.damage(b,a,20,1001),25);assert.equal(B.damage(b,a,20,1002),20);
 const c=slot("blades");B.tactic(c,a,1000,2);assert.equal(B.damage(c,a,20,1001),25);
 const h=slot("hammer");B.tactic(h,a,1000,2);assert.equal(a.delayedUntil,1900);
 const w=slot("windhook");B.tactic(w,a,1000,2);assert.equal(B.range(a,3,1001),2.4000000000000004);assert.equal(B.range(a,3,4000),3);
});
