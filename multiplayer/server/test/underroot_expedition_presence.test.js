"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {createExpeditionPresence}=require("../underroot_expedition_presence");
function fixture(id,instance="world",x=966,region="underroot_archive"){
 const peer={id,name:id,classId:"bow",characterId:id,selectionEpoch:1,underrootAuthExpiry:1000};
 const packets=[];let live=true;
 const snap={ok:true,characterId:id,instanceId:instance,revision:0,region,position:{x,z:400}};
 return {peer,packets,snap,current:()=>live,send:p=>packets.push(p),close:()=>{live=false},last:()=>packets.at(-1)};
}
function publish(p,f,s=f.snap){p.commit(f.peer,s,f.current,f.send)}
test("only nearby peers in the same committed region and instance are visible",()=>{
 const p=createExpeditionPresence({now:()=>1});
 const A=fixture("A"),B=fixture("B"),far=fixture("far","world",934),other=fixture("other","other"),region=fixture("region","world",1034,"underroot_annex");
 for(const f of [A,B,far,other,region])publish(p,f);
 a.deepEqual(A.last().players.map(x=>x.id),["B"]);
 a.deepEqual(B.last().players.map(x=>x.id),["A"]);
 a.deepEqual(far.last().players,[]);
 a.deepEqual(other.last().players,[]);
 a.deepEqual(region.last().players,[]);
 a.deepEqual(Object.keys(A.last().players[0]).sort(),["class_id","id","name","revision","x","z"]);
 const count=A.packets.length;
 for(let i=0;i<100;i++)p.tick();
 a.equal(A.packets.length,count,"idle ticks do not resend snapshots");
});
test("commit movement, deny stale or blocked position, clear on epoch, expiry and close",()=>{
 let time=1;
 const p=createExpeditionPresence({now:()=>time});
 const A=fixture("A"),B=fixture("B");
 publish(p,A);publish(p,B);
 publish(p,B,{...B.snap,revision:1,position:{x:965.5,z:400}});
 a.equal(A.last().players[0].x,965.5);
 publish(p,B,B.snap);
 a.equal(A.last().players[0].revision,1);
 publish(p,B,{...B.snap,revision:2,position:{x:970,z:400}});
 a.equal(A.last().players[0].revision,1);
 B.peer.selectionEpoch++;
 p.tick();a.deepEqual(A.last().players,[]);
 publish(p,B,{...B.snap,revision:1});
 a.equal(A.last().players.length,1);
 B.close();p.tick();a.deepEqual(A.last().players,[]);
 const C=fixture("C");C.peer.underrootAuthExpiry=2;publish(p,C);
 a.equal(A.last().players.length,1);time=2000;p.tick();a.deepEqual(A.last().players,[]);
 p.forget(A.peer);p.tick();
});
test("bounded nearest list and stable ordering at capacity",()=>{
 const p=createExpeditionPresence({now:()=>1});
 const A=fixture("A");publish(p,A);
 for(let i=0;i<35;i++)publish(p,fixture("p"+String(i).padStart(2,"0"),"world",966-i*.1));
 a.equal(A.last().players.length,29);
 a.equal(A.last().players[0].id,"p00");
 a.equal(A.last().players.at(-1).id,"p28");
});
