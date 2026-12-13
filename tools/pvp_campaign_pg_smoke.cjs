"use strict";
// Run only against a disposable local database seeded by an administrator fixture.
const assert=require("node:assert/strict"),path=require("node:path"),{Pool}=require("pg");
const root=process.argv[2],host=process.env.BELLROOT_PVP_QA_PG_HOST,port=Number(process.env.BELLROOT_PVP_QA_PG_PORT),password=process.env.BELLROOT_PVP_QA_PG_PASSWORD;
if(!/^192\.168\.\d{1,3}\.\d{1,3}$/.test(host||"")||!Number.isInteger(port)||port<1024||!password)throw Error("isolated QA connection required");
const {createCampaignRepository}=require(path.join(root,"exterior_campaign_repository_candidate"));
const {commit,grant,SITES}=require(path.join(root,"exterior_campaign_progress_candidate"));
const pool=new Pool({host,port,user:"bellroot_server",password,database:"bellroot_pvp_qa",connectionTimeoutMillis:3500,max:6});
const i={accountId:"00000000-0000-4000-8000-000000000001",characterId:"00000000-0000-4000-8000-000000000011",instanceId:"qa-expedition"};
let checks=0;function check(v,name){assert(v,name);checks++;console.log("PASS",name)}
(async()=>{try{
 const meta=(await pool.query("SELECT current_user AS role,current_database() AS db")).rows[0];check(meta.role==="bellroot_server"&&meta.db==="bellroot_pvp_qa","restricted isolated role");
 const repo=createCampaignRepository(pool),s=await repo.read(i);
 if(process.argv[3]==="revoked"){
  check(s===null,"revoked predecessor denies durable read");
  check((await commit(repo,i,{revision:11,site:"raven_keeper"})).code==="unauthorized","revoked predecessor denies new records");
  return;
 }
 if(process.argv[3]==="step"){
  const index=Number(process.argv[4]);
  const sites=[...SITES,["briarwood_commons","squirrel_steward"],["briarwood_commons","trail_marker"],["briarwood_commons","fox_cartographer"],["briarwood_commons","squirrel_crafter"]];
  check(!!s&&s.revision===index&&index>=1&&index<sites.length,"durable revision from previous process");
  const next=await commit(repo,i,{revision:index,site:sites[index][1]});check(next.ok,"ordered report committed "+sites[index][1]);
  const g=grant(await repo.read(i));
  check(g.campaignComplete===(index>=6)&&g.briarwoodSurveyComplete===(index===10),"canonical grant derives from durable records");
  return;
 }
 check(!!s&&s.story.length===0,"empty canonical records");
 check(await repo.read({...i,accountId:"00000000-0000-4000-8000-000000000002"})===null,"foreign owner denied");
 check(await repo.read({...i,instanceId:"wrong"})===null,"foreign instance denied");
 check((await commit(repo,i,{revision:0,site:SITES[1][1]})).code==="out_of_order","ordered story enforced");
 const req={revision:0,site:SITES[0][1]};const out=await Promise.all(Array.from({length:6},()=>commit(repo,i,req)));
 check(out.filter(x=>x.ok).length===1,"concurrent report exactly once");
 const after=await repo.read(i);check(after.revision===1&&after.story.length===1,"committed report persisted");
 check(grant(after).campaignComplete===false,"partial story never grants completion");
 check((await commit(repo,i,{revision:0,site:SITES[0][1]})).code==="stale_revision","replay denied");
 check((await commit(repo,i,{revision:1,site:SITES[1][1]})).code==="out_of_range","trusted position enforced");
 await assert.rejects(pool.query("UPDATE exterior_qa.predecessor SET revoked=false"),e=>e.code==="42501");checks++;
 await assert.rejects(pool.query("UPDATE exterior_qa.progress SET x=0"),e=>e.code==="42501");checks++;
 console.log("PVP_CAMPAIGN_PG",checks,"checks, 0 failures");
}finally{await pool.end()}})().catch(e=>{console.error(e.message);process.exitCode=1});
