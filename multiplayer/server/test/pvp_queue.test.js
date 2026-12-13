 "use strict";
const test=require("node:test"),assert=require("node:assert/strict"),{createQueue}=require("../world_pvp_queue");
function fixture(){
 const inst={},out=[],matches=[];let now=0;
 const q=createQueue({valid:(_,p)=>p.ready,blocked:async(a,b)=>a.block===b.accountId||b.block===a.accountId,start:(m,s)=>{matches.push([m,s]);return true},send:(_,p)=>out.push(p),clock:()=>now});
 const p=(id,i=inst)=>({accountId:id,characterId:id,inst:i,ready:true});
 return {q,p,matches,out,advance:n=>{now+=n;q.tick()}};
}
test("four and six explicit entries form one match each",async()=>{
 for(const [mode,count] of [["team2",4],["team3",6]]){
  const f=fixture();await Promise.all(Array.from({length:count},(_,i)=>f.q.join(i,f.p(""+i),mode)));
  assert.equal(f.matches.length,1);assert.equal(f.matches[0][1].length,count);assert.equal(f.q.stats(),0);
 }
});
test("blocked, cross-instance, withdrawal and expiry",async()=>{
 const f=fixture(),a=f.p("a"),b=f.p("b"),c=f.p("c",{});a.block="b";
 await f.q.join("a",a,"ranked");await f.q.join("b",b,"ranked");await f.q.join("c",c,"ranked");assert.equal(f.matches.length,0);
 f.q.leave(a);f.advance(60001);assert.equal(f.q.stats(),0);
});

test("account change, duplicate account and leave during async block check cannot start",async()=>{
 const f=fixture(),a=f.p("a"),duplicate=f.p("a");
 assert.equal(await f.q.join("a",a,"team2"),true);
 assert.equal(await f.q.join("duplicate",duplicate,"team2"),false);
 a.accountId="changed";f.q.tick();assert.equal(f.q.stats(),0);
 let release,entered;const started=new Promise(r=>entered=r),gate=new Promise(r=>release=r);
 const inst={},x={accountId:"x",characterId:"cx",inst},y={accountId:"y",characterId:"cy",inst};
 let matches=0;const q=createQueue({valid:()=>true,blocked:async()=>{entered();await gate;return false},start:()=>{matches++;return true},send:()=>{}});
 await q.join("x",x,"ranked");const pending=q.join("y",y,"ranked");
 await started;q.leave(y);release();await pending;assert.equal(matches,0);assert.equal(q.stats(),1);
});
