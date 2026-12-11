"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto"),fs=require("node:fs"),path=require("node:path");
const {createCapitalCivic,STOPS}=require("../world_capital_civic"),{festivalAt}=require("../world_lw_festival");
const {mapConfig,standable}=require("../world_movement");
const NOW=Date.UTC(2026,11,7);
function actor(){const characterId=randomUUID();return {joined:true,id:"frog",mode:"input_v1",fieldGuideEnabled:true,accountId:randomUUID(),
 characterId,progressionCharacterId:characterId,progressionEpoch:0,selectionEpoch:0,selectionCommitted:true,x:STOPS[0].x,z:STOPS[0].z}}
function repo(){
 const rows=new Map();return {rows,async progress({accountId,festivalId}){return rows.get(festivalId+accountId)||null},
 async advanceFestival({accountId,characterId,festivalId,step}){const k=festivalId+accountId,r=rows.get(k);if(r&&r.characterId!==characterId)return {ok:false,code:"festival_character_locked"};
 if((r?.stage||0)!==step)return {ok:false,code:"festival_order",stage:r.stage};
 rows.set(k,{characterId,stage:step+1});return {ok:true,stage:step+1}}};
}
test("LB10 physical capital stations match native artwork and authoritative collision",()=>{
 const native=fs.readFileSync(path.join(__dirname,"../../../scripts/capital_festival.gd"),"utf8");
 for(const s of STOPS){assert.match(native,new RegExp("Vector3\\("+s.x+",0,"+s.z+"\\)"));assert(standable(mapConfig("lebellia"),s.x,s.z,.5))}
});
test("LB10 capital season uses durable selected-character journal, never economy or combat",async()=>{
 let time=NOW,out=[],p=actor(),peers=new Map([[1,p]]),storage=repo(),options={clock:()=>time,peers,send:(ws,m)=>out.push(m),repository:storage,enabled:true};
 let world=createCapitalCivic(options);
 world.onJoin(1,p);await new Promise(r=>setImmediate(r));
 let state=out.filter(m=>m.type==="living_state").at(-1),id=festivalAt(time).id;
 assert.equal(state.region,"lebellia");assert.equal(state.field_guide.calendar.activity.festival_id,id);
 assert.equal(state.field_guide.calendar.activity.persistence,"server_durable");
 assert.equal(state.sites.length,0);assert.equal(state.route,null);
 const packet=(step)=>({type:"living_festival",festival_id:id,step});
 assert.equal(await world.handle(1,p,{...packet(0),coins:500}),true);assert.equal(out.at(-1).code,"festival_request");
 assert.equal(await world.handle(1,p,packet(0)),true);
 assert(out.some(m=>m.type==="living_festival_result"&&m.stage===1));
 time+=1000;p.x=STOPS[1].x+10;
 await world.handle(1,p,packet(1));assert.equal(out.at(-1).code,"festival_out_of_range");
 time+=1000;p.x=STOPS[1].x;p.z=STOPS[1].z;
 await world.handle(1,p,packet(1));assert(out.some(m=>m.type==="living_festival_result"&&m.stage===2));
 world=createCapitalCivic(options);world.onJoin(1,p);await new Promise(r=>setImmediate(r));
 assert.equal(out.filter(m=>m.type==="living_state").at(-1).field_guide.calendar.activity.stage,2);
 time+=1000;p.x=STOPS[2].x;p.z=STOPS[2].z;
 await world.handle(1,p,packet(2));
 assert(out.some(m=>m.type==="living_festival_result"&&m.completed===true));
 time+=1000;await world.handle(1,p,packet(2));assert.equal(out.at(-1).code,"festival_completed");
 assert.deepEqual([...storage.rows.values()].map(x=>x.stage),[3]);
 assert(!out.some(x=>x.type==="progression_reward"||x.type==="encounter_hit"||x.type==="living_gather"));
});
test("LB10 capital disabled route and guest actions fail closed",async()=>{
 const p=actor(),peers=new Map([[1,p]]),out=[],storage=repo();
 const off=createCapitalCivic({clock:()=>NOW,peers,send:(ws,m)=>out.push(m),repository:storage});
 off.onJoin(1,p);assert.equal(out.length,0);
 await off.handle(1,p,{type:"living_festival",festival_id:festivalAt(NOW).id,step:0});
 assert.equal(out.at(-1).code,"festival_unavailable");
 const on=createCapitalCivic({clock:()=>NOW,peers,send:(ws,m)=>out.push(m),repository:storage,enabled:true});
 p.accountId=null;await on.handle(1,p,{type:"living_festival",festival_id:festivalAt(NOW).id,step:0});
 assert.equal(out.at(-1).code,"festival_unavailable");
});
