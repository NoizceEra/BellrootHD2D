"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),{randomUUID}=require("node:crypto");
const {newDb}=require("pg-mem"),{createBossClaimRepository}=require("../world_lw_boss_claim_repository");
const {createBossBridge}=require("../world_lw_boss_bridge"),B=require("../world_colossus_schedule");
function setup(){
 const db=newDb({autoCreateForeignKeyIndices:true});
 db.public.none("CREATE TABLE player_accounts(account_id UUID PRIMARY KEY,status TEXT NOT NULL DEFAULT 'active'); CREATE TABLE player_characters(character_id UUID PRIMARY KEY,account_id UUID NOT NULL REFERENCES player_accounts(account_id));");
 const sql=fs.readFileSync(path.join(__dirname,"../schema/011_boss_reward_claims.sql"),"utf8").split("DO $$")[0].replace("BEGIN;","").replace(/CHECK\(length\(event_id\) BETWEEN \d+ AND \d+\)/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg(),pool=new Pool();
 const tx=async work=>{const c=await pool.connect();try{await c.query("BEGIN");const v=await work(c);await c.query("COMMIT");return v}catch(e){await c.query("ROLLBACK");throw e}finally{c.release()}};
 return {pool,repo:createBossClaimRepository(pool,tx)};
}
test("LB12 pending boss receipt is durable, unique, owner-scoped and safely markable",async()=>{
 const {pool,repo}=setup(),accountId=randomUUID(),characterId=randomUUID(),other=randomUUID(),eventId=B.windowAt(1000).event_id;
 await pool.query("INSERT INTO player_accounts(account_id) VALUES($1)",[accountId]);
 await pool.query("INSERT INTO player_characters(character_id,account_id) VALUES($1,$2)",[characterId,accountId]);
 assert.equal(await repo.record(eventId,[{accountId,characterId}]),1);
 assert.equal(await repo.record(eventId,[{accountId,characterId}]),1);
 assert.deepEqual(await repo.pending({accountId,characterId}),[{eventId}]);
 assert.deepEqual(await repo.pending({accountId,characterId:other}),[]);
 assert.equal(await repo.markPaid({accountId,characterId:other,eventId}),false);
 assert.equal(await repo.markPaid({accountId,characterId,eventId}),true);
 assert.equal(await repo.markPaid({accountId,characterId,eventId}),false);
 assert.deepEqual(await repo.pending({accountId,characterId}),[]);
 await assert.rejects(repo.record("forged:event",[ {accountId,characterId} ]),/boss_claim_event/);
 await assert.rejects(repo.record(eventId,[{accountId,characterId:other}]),/boss_claim_identity/);
 await pool.end();
});
test("LB12 survives failed payout and redeems old pending claim after server restart",async()=>{
 let now=1000,grants=0;
 const characterId=randomUUID(),accountId=randomUUID(),p={id:"hero",name:"Hero",joined:true,accountId,characterId,progressionCharacterId:characterId,progressionEpoch:0,selectionEpoch:0,
 classId:"hammer",mode:"input_v1",regionalCombat:true,livingWorld:true,x:B.HOME.x,z:B.HOME.z};
 const peers=new Map([[1,p]]),rows=new Map(),claims={async record(id,targets){for(const x of targets)rows.set(id+":"+x.characterId,{accountId:x.accountId,characterId:x.characterId,eventId:id,paid:false})},
 async pending({accountId,characterId}){return [...rows.values()].filter(x=>!x.paid&&x.accountId===accountId&&x.characterId===characterId).map(x=>({eventId:x.eventId}))},
 async markPaid({accountId,characterId,eventId}){const x=rows.get(eventId+":"+characterId);if(!x||x.accountId!==accountId||x.paid)return false;x.paid=true;return true}};
 const create=(onReward)=>createBossBridge({clock:()=>now,peers,send:()=>{},onReward,enabled:true,claimRepository:claims});
 let bridge=create(async()=>{throw Error("database down")});bridge.onJoin(1,p);
 for(let i=0;i<70&&!bridge.info().defeated;i++){bridge.handle(1,p,{type:"living_strike",target_id:B.ID});now+=1500;bridge.update()}
 await new Promise(r=>setImmediate(r));
 assert.equal(bridge.info().defeated,true);assert.equal(rows.size,1);assert.equal([...rows.values()][0].paid,false);
 // New server instance, same authoritative selected character and persisted claim.
 bridge=create(async()=>{grants++});bridge.onJoin(1,p);
 await new Promise(r=>setImmediate(r));
 assert.equal(grants,1);assert.equal([...rows.values()][0].paid,true);
 bridge.update();await new Promise(r=>setImmediate(r));assert.equal(grants,1);
});
test("LB12 schema denies browser access and requires restricted role",()=>{
 const sql=fs.readFileSync(path.join(__dirname,"../schema/011_boss_reward_claims.sql"),"utf8");
 assert.match(sql,/ENABLE ROW LEVEL SECURITY/);assert.match(sql,/rolbypassrls/);
 assert.match(sql,/REVOKE ALL/);assert.match(sql,/CREATE POLICY server_all/);
});

test("LB12 crash between payout commit and paid mark replays only the same idempotent mutation key",async()=>{
 let now=1000,attempts=0,paid=false,first=true;
 const characterId=randomUUID(),accountId=randomUUID(),eventId=B.windowAt(now).event_id;
 const p={id:"recovery",joined:true,name:"Recovery",accountId,characterId,progressionCharacterId:characterId,progressionEpoch:0,selectionEpoch:0,
 classId:"hammer",mode:"input_v1",regionalCombat:true,livingWorld:true,x:B.HOME.x,z:B.HOME.z};
 const mutations=new Set();
 const claims={async pending(){return paid?[]:[{eventId}]},
 async markPaid(){if(first){first=false;throw Error("lost connection after receipt commit")}paid=true;return true}};
 const bridge=createBossBridge({clock:()=>now,peers:new Map([[1,p]]),send:()=>{},claimRepository:claims,enabled:true,
 onReward:async(ws,actor,reward)=>{attempts++;mutations.add(reward.key+":"+actor.characterId)}});
 bridge.onJoin(1,p);await new Promise(r=>setImmediate(r));
 assert.equal(attempts,1);assert.equal(paid,false);
 now+=6000;bridge.update();await new Promise(r=>setImmediate(r));
 assert.equal(attempts,2);assert.equal(paid,true);assert.equal(mutations.size,1);
});
