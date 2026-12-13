"use strict";
const test=require("node:test"),assert=require("node:assert/strict"),{createGuildQueue}=require("../world_pvp_guild_queue");
function fixture(){
 const inst={},out=[],matches=[];
 const p=(id,guild)=>({accountId:id,characterId:id,inst,guild});
 const q=createGuildQueue({valid:()=>true,guildFor:async p=>p.guild,blocked:async(a,b)=>a.block===b.accountId||b.block===a.accountId,start:(m,s)=>{matches.push([m,s]);return true},send:(_,v)=>out.push(v)});
 return {p,q,matches,out};
}
test("guild teams use verified memberships and four separate consents",async()=>{
 const f=fixture(),a=f.p("a","oak"),b=f.p("b","oak"),c=f.p("c","moss"),d=f.p("d","moss");
 for(const p of [a,b,c])await f.q.join(p.accountId,p);
 assert.equal(f.matches.length,0);await f.q.join("d",d);
 assert.equal(f.matches.length,1);assert.deepEqual(f.matches[0][1].map(e=>e.guild),["oak","moss","oak","moss"]);
 assert(!JSON.stringify(f.out).includes("oak"));assert.equal(f.q.stats(),0);
});
test("membership revoked and blocked opponents fail closed",async()=>{
 const f=fixture(),a=f.p("a","oak"),b=f.p("b","oak"),c=f.p("c","moss"),d=f.p("d","moss");
 for(const p of [a,b,c])await f.q.join(p.accountId,p);
 a.guild=null;await f.q.join("d",d);assert.equal(f.matches.length,0);assert(!f.q.has(a));
 const g=fixture(),ps=[g.p("a","oak"),g.p("b","oak"),g.p("c","moss"),g.p("d","moss")];ps[0].block="c";
 for(const p of ps)await g.q.join(p.accountId,p);assert.equal(g.matches.length,0);
});

test("withdrawal during membership resolution cannot resurrect stale consent",async()=>{
 let release,entered;const ready=new Promise(r=>entered=r),gate=new Promise(r=>release=r);
 const p={accountId:"a",characterId:"c",inst:{}};
 let calls=0;const q=createGuildQueue({valid:()=>true,guildFor:async()=>{if(++calls===1){entered();await gate}return "oak"},blocked:async()=>false,start:()=>true,send:()=>{}});
 const old=q.join("a",p);await ready;q.leave(p);assert(await q.join("a",p));release();assert.equal(await old,false);assert.equal(q.stats(),1);
});
