const test=require("node:test");
const assert=require("node:assert/strict");
const {validRecords,eligible,record,gate}=require("../exterior_route_candidate");
const c=require("../../../content/regions/exterior_expansion.json");
const first=c.regions[0],second=c.regions[1];
const a={authenticated:true,active:true,baseComplete:true,revision:0,records:{},region:first.id,position:{x:1574,z:408}};
test("ordered bounded records, prerequisite and identity",()=>{
 assert(validRecords({}));assert(!validRecords({forged:[]}));
 for(const bad of [{[first.id]:[]},{[first.id]:["trail_marker"]},{[second.id]:["raven_keeper"]},{[first.id]:["squirrel_steward","squirrel_steward"]}])assert(!validRecords(bad));
 assert(eligible(first.id,{},true));assert(!eligible(second.id,{},true));assert(!eligible(first.id,{},false));
 for(const state of [{...a,authenticated:false},{...a,active:false},{...a,records:null}])assert.equal(record(state,{revision:0,site:"squirrel_steward"}).code,"unauthorized");
});
test("strict requests cannot forge location, progress or rewards",()=>{
 for(const extra of ["position","records","reward","account","baseComplete","region"])assert.equal(record(a,{revision:0,site:"squirrel_steward",[extra]:true}).code,"invalid_request");
 assert.equal(record(a,{revision:1,site:"squirrel_steward"}).code,"stale_revision");
 assert.equal(record(a,{revision:0,site:"trail_marker"}).code,"out_of_order");
 assert.equal(record({...a,position:{x:0,z:0}},{revision:0,site:"squirrel_steward"}).code,"out_of_range");
 const out=record(a,{revision:0,site:"squirrel_steward"});assert(out.ok);assert.deepEqual(a.records,{});assert.equal(out.revision,1);
 assert.equal(record({...a,revision:out.revision,records:out.records},{revision:0,site:"squirrel_steward"}).code,"stale_revision");
});
test("walked positions and sequential region eligibility use canonical data",()=>{
 let state=structuredClone(a);
 for(const r of c.regions){
  state.region=r.id;
  for(const s of r.sites){
   state.position={x:r.center[0]+s.at[0],z:r.center[1]+s.at[1]};
   const out=record(state,{revision:state.revision,site:s.id});assert(out.ok);
   state={...state,...out};
  }
 }
 assert.equal(state.revision,8);assert(validRecords(state.records));
 assert.equal(record(state,{revision:8,site:"owl_envoy"}).code,"out_of_order");
});
test("reciprocal gates and final horizon never grant arbitrary travel",()=>{
 assert.deepEqual(gate({...a,region:"great_plains_windgrass",position:{x:1495,z:400}}),{region:first.id,x:1555,z:400});
 assert.equal(gate({...a,position:{x:1645,z:400}}),null);
 const records={[first.id]:first.sites.map(s=>s.id)};
 assert.deepEqual(gate({...a,records,position:{x:1645,z:400}}),{region:second.id,x:1705,z:400});
 assert.deepEqual(gate({...a,records,region:second.id,position:{x:1705,z:400}}),{region:first.id,x:1645,z:400});
 assert.deepEqual(gate({...a,position:{x:1555,z:400}}),{region:"great_plains_windgrass",x:1495,z:400});
 assert.equal(gate({...a,records,region:second.id,position:{x:1795,z:400}}),null);
 assert.equal(gate({...a,authenticated:false,position:{x:1555,z:400}}),null);
});
