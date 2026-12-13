 "use strict";
const test=require("node:test"),assert=require("node:assert/strict"),{createTournament}=require("../world_pvp_tournament");
function fixture(){
 let next=0;const matches=[],cancelled=[],out=[];
 const entries=Array.from({length:4},(_,i)=>({ws:i,p:{accountId:"a"+i,name:"P"+i},ready:true}));
 const t=createTournament({valid:e=>e.ready,start:es=>{const id="m"+(++next);matches.push({id,es});return id},cancel:id=>cancelled.push(id),send:(ws,p)=>out.push({ws,...p})});
 return {entries,t,matches,cancelled,out};
}
test("four entrants, two semifinals, one final, one champion, replay ignored",()=>{
 const f=fixture(),[a,b,c,d]=f.entries;assert(f.t.begin(f.entries));assert.equal(f.matches.length,2);
 f.t.result("m1",a.p,"knockout");f.t.result("m1",b.p,"knockout");assert.equal(f.matches.length,2);
 f.t.result("m2",d.p,"surrender");assert.equal(f.matches.length,3);assert.deepEqual(f.matches[2].es,[a,d]);
 f.t.result("m3",d.p,"knockout");assert.equal(f.t.stats(),0);assert(!f.t.held(a.p));
 assert.equal(f.out.filter(x=>x.type==="duel_tournament_end"&&x.champion==="P3").length,4);
});
test("disconnect and invalid results abort remaining rounds",()=>{
 const f=fixture();assert(f.t.begin(f.entries));f.entries[1].ready=false;f.t.tick();assert.equal(f.t.stats(),0);assert.deepEqual(f.cancelled,["m1","m2"]);
 const g=fixture();assert(g.t.begin(g.entries));g.t.result("m1",null,"time_limit");assert.equal(g.t.stats(),0);assert.deepEqual(g.cancelled,["m2"]);
});
