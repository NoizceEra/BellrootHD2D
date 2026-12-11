"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const C=require("../world_lw_caravan"),F=require("../world_lw_festival"),B=require("../world_lw_boss_lifecycle"),S=require("../world_colossus_schedule"),Season=require("../world_season_calendar");
const {createLivingWorld}=require("../world_living");
test("LW11 caravan timetable uses existing reciprocal routes, exact boundaries and no rewards",()=>{
 const start=0,half=C.PERIOD/2;
 assert.equal(C.board("chimecross",start).boarding,true);
 assert.equal(C.board("chimecross",C.DWELL-1).boarding,true);
 assert.equal(C.board("chimecross",C.DWELL).boarding,false);
 assert.equal(C.board("reedmarsh",half-1).next_visit_ms,half);
 assert.equal(C.board("reedmarsh",half).boarding,true);
 assert.equal(C.board("chimecross",C.PERIOD).boarding,true);
 assert.equal(C.board("cloudgrove",0),null);
 assert.equal(C.board("chimecross",C.DWELL).reward_available,false);
 for(const n of [-1,0.5,NaN,Number.MAX_SAFE_INTEGER])assert.throws(()=>C.caravanAt(n),/invalid/);
});
test("LW12 festivals rotate with UTC guild week and cannot mint rewards",()=>{
 for(let i=0;i<4;i++){
  const t=Season.EPOCH+i*Season.WEEK,x=F.festivalAt(t),next=F.festivalAt(t+Season.WEEK);
  assert.equal(x.next_name,next.name);assert.equal(x.end_ms,t+Season.WEEK);
  assert.equal(x.guild_week_id,Season.seasonWindow(t).guild_week_id);
  assert.equal(x.optional,true);assert.equal(x.reward_available,false);
  assert.equal(F.festivalAt(x.end_ms-1).id,x.id);
 }
});
test("LW11/12 living world field notes include calendar only on opted in peer",()=>{
 const now=60000,p={id:"p",joined:true,livingWorld:true,regionalCombat:true,mode:"input_v1",classId:"hammer",x:0.6,z:1.8,fieldGuideEnabled:true},q={...p,id:"q",fieldGuideEnabled:false};
 const out=[],w=createLivingWorld({map:"chimecross",clock:()=>now,peers:new Map([[1,p],[2,q]]),send:(ws,m)=>out.push({ws,m})});
 w.onJoin(1,p);w.onJoin(2,q);
 const a=out.find(x=>x.ws===1&&x.m.type==="living_state").m;
 const b=out.find(x=>x.ws===2&&x.m.type==="living_state").m;
 assert.equal(a.field_guide.calendar.server_ms,now);assert(a.field_guide.calendar.caravan.boarding);
 assert.equal(a.field_guide.calendar.festival.optional,true);assert(!Object.hasOwn(b,"field_guide"));
});
test("LW13 boss lifecycle: per-instance phases, contribution threshold, no reward before victory, no restart of defeated epoch",()=>{
 let now=1000;const x=B.createLifecycle({clock:()=>now,instance:"one"}),y=B.createLifecycle({clock:()=>now,instance:"two"});
 const a={accountId:randomUUID(),characterId:randomUUID()},b={accountId:randomUUID(),characterId:randomUUID()},c={accountId:randomUUID(),characterId:randomUUID()};
 assert.equal(x.snapshot().telegraph.kind,"lane");
 assert.equal(x.creditDamage({},100),false);assert.equal(x.creditDamage(a,101),false);
 assert(x.creditDamage(a,100));assert(x.creditDamage(a,100));assert.equal(x.snapshot().phase,"armor_open");
 now+=3300;assert.equal(x.snapshot().telegraph.kind,"ring");
 assert(x.creditSupport(b,30));assert(x.creditDamage(c,1));
 assert(x.creditDamage(a,100));assert(x.creditDamage(a,100));assert.equal(x.snapshot().phase,"resonance");
 now+=3300;assert.equal(x.snapshot().telegraph.kind,"pulse");
 assert.deepEqual(x.eligible(),[]);
 assert(x.creditDamage(a,100));assert(x.creditDamage(a,100));assert.equal(x.snapshot().status,"defeated");
 assert.equal(x.eligible().length,2);assert(x.eligible().some(e=>e.characterId===b.characterId));
 assert.equal(x.creditDamage(a,1),false);assert.equal(y.snapshot().hp,600);
 now=S.DURATION;assert.equal(x.snapshot().status,"defeated");assert.equal(y.snapshot().status,"expired");assert.deepEqual(y.eligible(),[]);
 now=S.PERIOD;assert.equal(x.snapshot().status,"active");assert.equal(x.snapshot().hp,600);assert.deepEqual(x.eligible(),[]);
 now--;assert.throws(()=>x.snapshot(),/regression/);
});
test("LW13 interrupted encounter forfeits credit and participant tracking is bounded",()=>{
 let now=0;const x=B.createLifecycle({clock:()=>now});
 for(let i=0;i<32;i++)assert(x.creditSupport({accountId:randomUUID(),characterId:randomUUID()},1));
 assert.equal(x.creditSupport({accountId:randomUUID(),characterId:randomUUID()},1),false);
 now=S.DURATION;assert.equal(x.snapshot().status,"expired");assert.equal(x.snapshot().participant_count,0);assert.deepEqual(x.eligible(),[]);
});

test("LW09 default-off marketplace protocol validates actor, scope and exact fields",async()=>{
 const {createMarketplaceController}=require("../world_lw_market_controller"),out=[],calls=[];
 let now=1000;
 const p={joined:true,marketplaceEnabled:true,economyEnabled:true,mode:"input_v1",accountId:randomUUID(),characterId:randomUUID(),selectionEpoch:0,progressionEpoch:0,inst:{dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>calls.push("refresh")}}};
 p.progressionCharacterId=p.characterId;
 const everyone=new Map([[1,p]]),marketplace={ready:async()=>true,browse:async()=>({entries:[],next:null}),create:async(actor,request,input)=>{calls.push({actor,request,input});return {listing_id:request,status:"open"}}};
 const options={repository:{marketplace},everyone,send:(_,m)=>out.push(m),clock:()=>now};
 const off=createMarketplaceController(options);
 assert.equal(await off.ready(),false);
 await off.handle(1,p,{type:"market_browse"});assert.equal(out.at(-1).code,"market_unavailable");
 const on=createMarketplaceController({...options,enabled:true});assert(await on.ready());
 const req={type:"market_create",request_id:randomUUID(),item_id:"root_fibre",quantity:2,unit_price:10};
 await on.handle(1,p,{...req,accountId:randomUUID()});assert.equal(out.at(-1).code,"market_request");
 p.selectionEpoch=1;await on.handle(1,p,req);assert.equal(out.at(-1).code,"market_unavailable");p.selectionEpoch=0;
 await on.handle(1,p,req);assert.equal(out.at(-1).type,"market_result");assert.equal(calls[0].actor.characterId,p.characterId);assert.equal(calls[1],"refresh");assert.equal(p.economyBusy,false);
 await on.handle(1,p,req);assert.equal(out.at(-1).code,"market_cooldown");
 now+=800;p.pendingCharacter=true;await on.handle(1,p,{type:"market_browse"});assert.equal(out.at(-1).code,"market_unavailable");p.pendingCharacter=false;
 // A response must not leak private results to a replaced selection.
 marketplace.browse=async()=>{p.selectionEpoch++;return {entries:[]}};
 const count=out.length;await on.handle(1,p,{type:"market_browse"});assert.equal(out.length,count);
 assert.equal(p.marketBusy,false);
});

test("LW15 expiry maintenance is explicitly enabled, bounded, non-overlapping and drains on shutdown",async()=>{
 const {createMarketMaintenance}=require("../world_lw_market_maintenance");
 let now=1000,calls=0,finish;
 const market={ready:async()=>true,expireBatch:async n=>{assert.equal(n,20);calls++;return new Promise(r=>{finish=r})}};
 const off=createMarketMaintenance({market,clock:()=>now});assert.equal(off.tick(),false);assert.equal(calls,0);
 const on=createMarketMaintenance({market,enabled:true,clock:()=>now,intervalMs:1000});
 assert(on.tick());await new Promise(r=>setImmediate(r));assert.equal(calls,1);assert(on.stats().busy);
 now=3000;assert.equal(on.tick(),false);
 let stopped=false;const stop=on.stop().then(()=>{stopped=true});
 await new Promise(r=>setImmediate(r));assert(!stopped);
 finish({examined:3,returned:2,pending:1,skipped:0,failed:0});await stop;
 assert(stopped);assert.equal(on.stats().returned,2);assert.equal(on.stats().pending_returns,1);assert.equal(on.tick(),false);
});
test("LW15 maintenance handles schema unavailable and storage errors without leaking details",async()=>{
 const {createMarketMaintenance}=require("../world_lw_market_maintenance");
 let now=1000,ready=false,attempts=0;
 const m=createMarketMaintenance({market:{ready:async()=>ready,expireBatch:async()=>{attempts++;throw Error("sensitive internal DB error")}},enabled:true,clock:()=>now,intervalMs:1000});
 assert(m.tick());await new Promise(r=>setImmediate(r));assert.equal(m.stats().not_ready,1);assert.equal(attempts,0);
 now+=999;assert(!m.tick());now+=1;ready=true;assert(m.tick());await new Promise(r=>setImmediate(r));assert.equal(m.stats().failures,1);assert.equal(attempts,1);await m.stop();
});
