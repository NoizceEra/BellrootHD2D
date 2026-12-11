"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const {newDb}=require("pg-mem");
const {items,active}=require("../world_economy_catalog");
const {recordAcquisitions,renderHistory}=require("../world_lw_discovery_repository");
const {collectionSnapshot}=require("../world_lw_collections");
const gear=Object.entries(items).find(([,i])=>active(i)&&i.kind==="weapon")[0];
test("LB13 append-only ledger records only newly acquired real gear, never materials or historical guessed possessions",async()=>{
 const db=newDb(),char=randomUUID();
 db.public.none("CREATE TABLE character_discoveries(character_id UUID NOT NULL,item_id TEXT NOT NULL,PRIMARY KEY(character_id,item_id))");
 const {Pool}=db.adapters.createPg(),pool=new Pool(),c=await pool.connect();
 assert.equal(await recordAcquisitions(c,char,{},{"root_fibre":2,[gear]:1}),1);
 assert.equal(await recordAcquisitions(c,char,{[gear]:1},{[gear]:3}),0);
 assert.equal(await recordAcquisitions(c,char,{[gear]:3},{}),0);
 assert.equal(await recordAcquisitions(c,char,{}, {[gear]:1}),1);
 const result=await c.query("SELECT item_id FROM character_discoveries WHERE character_id=$1",[char]);
 assert.deepEqual(result.rows.map(x=>x.item_id),[gear]);
 assert.equal(renderHistory([gear],{})[0].held,false);
 assert.equal(renderHistory([gear],{[gear]:2})[0].held,true);
 assert.deepEqual(renderHistory(["fake_item",gear,gear],{}).map(x=>x.id),[gear]);
 c.release();await pool.end();
});
test("LB13 snapshot never retroactively treats owned gear as historical discovery",()=>{
 const p={accountId:randomUUID(),characterId:randomUUID(),mode:"input_v1",selectionCommitted:true,selectionEpoch:0,progressionEpoch:0,progressionCharacterId:null,
 trialProgress:{inventory:{[gear]:1},discoveredGear:[]}};
 p.progressionCharacterId=p.characterId;
 const result=collectionSnapshot(p);
 assert(result.ready);assert(result.gear.some(x=>x.id===gear));
 assert.deepEqual(result.history,[]);
 p.trialProgress.discoveredGear=[gear];
 const historical=collectionSnapshot(p);
 assert.equal(historical.history.length,1);
 assert.equal(historical.history[0].held,true);
 p.trialProgress.inventory={};
 assert.equal(collectionSnapshot(p).history[0].held,false);
});
