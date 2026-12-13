 "use strict";
const test=require("node:test"),assert=require("node:assert/strict"),{createLadder}=require("../world_pvp_ladder");
test("deduplication and symmetric Elo",()=>{
 const l=createLadder(),a={accountId:"a",characterId:"1",name:"Moss"},b={accountId:"b",characterId:"2",name:"Fern"};
 assert.equal(l.rating(a),1000);assert.ok(l.record("m",a,b,a));assert.equal(l.rating(a),1012);assert.equal(l.rating(b),988);
 assert.equal(l.record("m",a,b,b),false);assert.equal(l.personal(a).wins,1);assert.equal(l.top()[0].name,"Moss");assert.ok(!("accountId" in l.top()[0]));
 assert.equal(l.record("m2",a,{...b,accountId:"a"},a),false);assert.equal(l.record("m3",a,b,{}),false);
});
test("bounded receipts fail closed",()=>{
 const l=createLadder({limit:2,receiptLimit:1}),a={accountId:"a",characterId:"1",name:"A"},b={accountId:"b",characterId:"2",name:"B"};
 assert.ok(l.record("first",a,b,b));assert.equal(l.record("next",a,b,a),false);assert.equal(l.rating(a),988);
});
