"use strict";
const test=require("node:test");
const assert=require("node:assert/strict");
const {advanceXp,nextLevelXp,MAX_LEVEL}=require("../world_repository");
test("legacy curve exact and cap raised",()=>{
 assert.equal(MAX_LEVEL,100);
 for(let l=1;l<=50;l++)assert.equal(nextLevelXp(l),60+l*60);
 assert.equal(nextLevelXp(51),3180);
 assert.equal(nextLevelXp(99),8940);
 assert.equal(nextLevelXp(100),0);
});
test("authoritative boundary advancement and capped overflow",()=>{
 assert.deepEqual(advanceXp(49,2999,1),{level:50,xp:0});
 assert.deepEqual(advanceXp(50,3059,1),{level:51,xp:0});
 assert.deepEqual(advanceXp(51,0,3181),{level:52,xp:1});
 assert.deepEqual(advanceXp(99,8939,1000),{level:100,xp:0});
 assert.deepEqual(advanceXp(100,0,10000000),{level:100,xp:0});
 assert.deepEqual(advanceXp(1,0,10000000),{level:100,xp:0});
});
