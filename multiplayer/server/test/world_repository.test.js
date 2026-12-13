"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const fs=require("node:fs");
const path=require("node:path");
const {newDb,DataType}=require("pg-mem");
const {createWorldRepository}=require("../world_repository");
function setup(){
 const db=newDb({autoCreateForeignKeyIndices:true});
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 let schema=["001_world_foundation.sql","002_character_saves.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join(String.fromCharCode(10));
 schema=schema.replace(/CHECK\(length\(data\) <= 200000\)/g,"");
 // pg-mem lacks the PostgreSQL regex CHECK operator; production SQL retains it.
 schema=schema.replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"");
 db.public.none(schema);
 const {Pool}=db.adapters.createPg();
 const pool=new Pool();
 return {pool,repository:createWorldRepository(pool)};
}
test("verified OIDC identity creates one account and only server creates characters",async()=>{
 const {repository}=setup();
 const account=await repository.ensureAccount("https://id.test","oidc-user1");
 assert.match(account,/^[a-f0-9-]{36}$/);
 assert.equal(await repository.ensureAccount("https://id.test","oidc-user1"),account);
 const other=await repository.ensureAccount("https://id.test","oidc-user2");
 assert.notEqual(other,account);
 assert.deepEqual(await repository.listCharacters(account),[]);
 const char=await repository.createCharacter(account,"LilyFrog","bow");
 assert.equal(char.calling,"bow");
 assert.equal((await repository.listCharacters(account)).length,1);
 assert.equal(await repository.characterForAccount(other,char.character_id),null);
 assert.equal((await repository.characterForAccount(account,char.character_id)).handle,"LilyFrog");
 await assert.rejects(repository.createCharacter(account,"<script>","bow"),/invalid_character/);
 await assert.rejects(repository.createCharacter(account,"Frog","forged"),/invalid_character/);
 await repository.close();
});
test("character ownership and server-validated position updates",async()=>{
 const {repository}=setup();
 const owner=await repository.ensureAccount("https://id.test","a");
 const stranger=await repository.ensureAccount("https://id.test","b");
 const char=await repository.createCharacter(owner,"TreeMoss","sage");
 assert.equal(await repository.persistPosition(stranger,char.character_id,{x:3,z:4,regionId:"chimecross"}),false);
 assert.equal(await repository.persistPosition(owner,char.character_id,{x:3,z:4,regionId:"chimecross"}),true);
 assert.equal((await repository.characterForAccount(owner,char.character_id)).pos_x,3);
 await assert.rejects(repository.persistPosition(owner,char.character_id,{x:Infinity,z:0,regionId:"chimecross"}),/invalid_position/);
 await repository.close();
});
test("server-only reward receipts are idempotent and bounded",async()=>{
 const {repository}=setup();
 const owner=await repository.ensureAccount("https://id.test","reward-user");
 const char=await repository.createCharacter(owner,"LuckyFrog","bow");
 const mutation="4d9d87e8-dc63-43d8-b45c-0b908574b26c";
 const first=await repository.applyEarnedReward({accountId:owner,characterId:char.character_id,mutationId:mutation,coins:7,xp:12});
 assert.equal(first.coins,"7");assert.equal(first.xp,"12");
 const retry=await repository.applyEarnedReward({accountId:owner,characterId:char.character_id,mutationId:mutation,coins:7,xp:12});
 assert.equal(retry.duplicate,true);
 const reloaded=await repository.characterForAccount(owner,char.character_id);
 assert.equal(Number(reloaded.coins),7);assert.equal(Number(reloaded.xp),12);
 await assert.rejects(repository.applyEarnedReward({accountId:owner,characterId:char.character_id,
   mutationId:"8d5e1774-4214-43d2-9072-dc15baa399a0",coins:999999999}),/invalid_reward/);
 await repository.close();
});
test("verified character handles reserve system and staff names",async()=>{
 const {repository}=setup();
 const account=await repository.ensureAccount("https://id.test","reserved-user");
 await assert.rejects(repository.createCharacter(account,"Admin","bow"),/invalid_character/);
 await assert.rejects(repository.createCharacter(account,"System","sage"),/invalid_character/);
 await repository.close();
});

test("defeat progression, inventory and level-ups commit atomically with replay receipts",async()=>{
 const {repository}=setup();
 const account=await repository.ensureAccount("https://id.test","progression-owner");
 const char=await repository.createCharacter(account,"LeafFrog","hammer");
 const mutation="0f5b96e0-d824-4145-a914-e54ed48f092a";
 const first=await repository.applyEarnedReward({accountId:account,
  characterId:char.character_id,mutationId:mutation,xp:125,coins:6,items:{sentinel_leaf:1},quests:{grove_vigil:1}});
 assert.equal(Number(first.level),2);
 assert.equal(Number(first.xp),5);
 assert.equal(first.inventory.sentinel_leaf,1);
 assert.equal(first.quests.grove_vigil,1);
 const again=await repository.applyEarnedReward({accountId:account,
  characterId:char.character_id,mutationId:mutation,xp:125,coins:6,items:{sentinel_leaf:1},quests:{grove_vigil:1}});
 assert.equal(again.duplicate,true);
 const state=await repository.progressionForAccount(account,char.character_id);
 assert.deepEqual(state,{level:2,xp:5,coins:6,revision:"1",inventory:{sentinel_leaf:1},quests:{grove_vigil:1}});
 await assert.rejects(repository.applyEarnedReward({accountId:account,characterId:char.character_id,
  mutationId:"93b08b32-9871-4a63-93b6-accb920b9686",items:{staff_of_power:1}}),/invalid_reward/);
 await repository.close();
});

test("parseDatabaseUrl tolerates raw special characters in the password and never needs URL-safe encoding",()=>{
 const {parseDatabaseUrl}=require("../world_repository");
 const a=parseDatabaseUrl("postgresql://postgres.abcd:p@ss:w/rd#1?x%@aws-1-us-west-1.pooler.supabase.com:5432/postgres");
 assert.deepEqual(a,{user:"postgres.abcd",password:"p@ss:w/rd#1?x%",host:"aws-1-us-west-1.pooler.supabase.com",port:5432,database:"postgres"});
 const b=parseDatabaseUrl("postgres://u:pa%40ss%23@host.example:6543/db?sslmode=require");
 assert.equal(b.password,"pa@ss#");assert.equal(b.port,6543);assert.equal(b.database,"db");
 assert.throws(()=>parseDatabaseUrl("mysql://u:p@h/db"));
 assert.throws(()=>parseDatabaseUrl(undefined));
});

test("cloud save is owner-only, validated and revision-controlled",async()=>{
 const {repository}=setup();
 const owner=await repository.ensureAccount("https://id.test","save-owner");
 const stranger=await repository.ensureAccount("https://id.test","save-stranger");
 const char=await repository.createCharacter(owner,"SaveFrog","bow");
 const id=char.character_id;
 const blob=JSON.stringify({class:"bow",level:4,xp:30,flags:{coins:9},pos:[1,2]});
 assert.equal(await repository.getSave(owner,id),null);
 assert.deepEqual(await repository.putSave(owner,id,blob,0),{revision:1});
 assert.deepEqual(await repository.putSave(owner,id,blob,0),{conflict:true,revision:1});
 const next=JSON.stringify({class:"bow",level:5,xp:0,flags:{coins:20},pos:[1,2]});
 assert.deepEqual(await repository.putSave(owner,id,next,1),{revision:2});
 const got=await repository.getSave(owner,id);
 assert.equal(got.revision,2);assert.equal(JSON.parse(got.data).level,5);
 assert.equal(await repository.getSave(stranger,id),null);
 assert.equal(await repository.putSave(stranger,id,blob,2),null);
 for(const bad of ["",'"x"',"[]","{","x".repeat(200001),JSON.stringify({class:"bow",level:101,xp:0,flags:{}}),JSON.stringify({class:"bow",level:1,xp:-1,flags:{}}),JSON.stringify({level:1,xp:0,flags:{}}),JSON.stringify({class:"bow",level:1,xp:0,flags:[]}),JSON.stringify({class:"bow",level:1,xp:0.5,flags:{}}),JSON.stringify({class:"bow",level:1,xp:0,flags:{},pos:[1,"bad"]})])
  await assert.rejects(repository.putSave(owner,id,bad,2),/invalid_save/);
 await assert.rejects(repository.putSave(owner,id,blob,-1),/invalid_save/);
 assert.equal((await repository.getSave(owner,id)).revision,2);
 const high=JSON.stringify({class:"bow",level:100,xp:0,flags:{coins:20},pos:[1,2]});
 assert.deepEqual(await repository.putSave(owner,id,high,2),{revision:3});
 assert.equal(JSON.parse((await repository.getSave(owner,id)).data).level,100);
 await repository.close();
});
