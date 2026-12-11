"use strict";
// Only runs against the temporary cluster created by lw03_market_rehearsal.sh.
const assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),{randomUUID}=require("node:crypto");
const {Pool}=require("../multiplayer/server/node_modules/pg");
const {createMarketplaceRepository}=require("../multiplayer/server/world_lw_market_repository");
const cfg={host:"127.0.0.1",port:55517,database:"postgres",user:process.env.LW03_QA_USER,password:process.env.LW03_QA_PASSWORD,max:8,connectionTimeoutMillis:5000};
if(!cfg.user||!cfg.password)throw Error("Disposable credentials required");
const sql=f=>fs.readFileSync(path.join(__dirname,"../multiplayer/server/schema",f),"utf8");
(async()=>{
 const admin=new Pool(cfg);let pool=new Pool(cfg),clock=Date.now(),checks=0;
 const pass=s=>{checks++;console.log("PASS "+s)};
 try{
  const loc=(await admin.query("SHOW data_directory")).rows[0].data_directory;
  assert(loc.startsWith("/tmp/bellroot-lw03-qa."),"Wrong database cluster");
  for(const file of ["001_world_foundation.sql","003_social_guilds.sql","009_market_escrow.sql"])await admin.query(sql(file));
  // The temporary fixture lacks the hosted base-role configuration; grant only the
  // four base tables this repository uses. 009's own RLS/grants are never bypassed.
  await admin.query("GRANT SELECT ON player_accounts,social_blocks TO bellroot_server; GRANT SELECT,UPDATE ON player_characters TO bellroot_server; GRANT SELECT,INSERT,UPDATE,DELETE ON character_inventory TO bellroot_server; GRANT SELECT,INSERT ON mutation_receipts TO bellroot_server; CREATE POLICY qa_social_select ON social_blocks FOR SELECT TO bellroot_server USING (true)");
  const tx=async fn=>{const c=await pool.connect();try{await c.query("BEGIN");await c.query("SET LOCAL ROLE bellroot_server");const x=await fn(c);await c.query("COMMIT");return x}catch(e){await c.query("ROLLBACK");throw e}finally{c.release()}};
  let m=createMarketplaceRepository(tx,{clock:()=>clock});
  const create=async(name,accountId=randomUUID())=>{
   await admin.query("INSERT INTO player_accounts(account_id) VALUES($1) ON CONFLICT DO NOTHING",[accountId]);
   const characterId=randomUUID();
   await admin.query("INSERT INTO player_characters(character_id,account_id,handle,calling,coins) VALUES($1,$2,$3,'hammer',1000)",[characterId,accountId,name]);
   return {accountId,characterId};
  };
  const a=await create("Seller"),b=await create("BuyerOne"),c=await create("BuyerTwo"),alt=await create("SellerAlt",a.accountId);
  const quantity=async(actor)=>Number((await admin.query("SELECT quantity FROM character_inventory WHERE character_id=$1 AND item_id='root_fibre'",[actor.characterId])).rows[0]?.quantity||0);
  const coins=async(actor)=>Number((await admin.query("SELECT coins FROM player_characters WHERE character_id=$1",[actor.characterId])).rows[0].coins);
  const seed=async(actor,n)=>admin.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,'root_fibre',$2) ON CONFLICT(character_id,item_id) DO UPDATE SET quantity=EXCLUDED.quantity",[actor.characterId,n]);
  const terms={item_id:"root_fibre",quantity:10,unit_price:7};
  await seed(a,100);
  const id=randomUUID(),same=await Promise.all([m.create(a,id,terms),m.create(a,id,terms)]);
  assert.equal(same.filter(x=>x.duplicate).length,1);assert.equal(await quantity(a),90);
  await assert.rejects(m.create(a,id,{...terms,quantity:9}),/market_receipt_conflict/);
  pass("Concurrent listing replay debits once; changed payload rejected");
  await assert.rejects(m.buy(alt,randomUUID(),id,7),/market_self_trade/);
  await assert.rejects(m.buy(b,randomUUID(),id,6),/market_listing_stale/);
  pass("Same-account trade and stale quote rejected");
  const ids=[randomUUID(),randomUUID()],r=await Promise.allSettled([m.buy(b,ids[0],id,7),m.buy(c,ids[1],id,7)]);
  assert.equal(r.filter(x=>x.status==="fulfilled").length,1);
  const win=r[0].status==="fulfilled"?b:c,lose=win===b?c:b,k=win===b?0:1;
  assert.equal(await quantity(win),10);assert.equal(await quantity(lose),0);
  assert.equal(await coins(a),1066);assert.equal(await coins(win),930);assert.equal(await coins(lose),1000);
  assert((await m.buy(win,ids[k],id,7)).duplicate);
  assert.equal(await coins(a)+await coins(b)+await coins(c),2996);
  assert.equal(await quantity(a)+await quantity(b)+await quantity(c),100);
  pass("Two-buyer race: one winner, exact item/coin conservation, fee and replay");
  const id2=randomUUID();await m.create(a,id2,terms);
  const race=await Promise.allSettled([m.buy(b,randomUUID(),id2,7),m.close(a,randomUUID(),id2,"cancel")]);
  assert.equal(race.filter(x=>x.status==="fulfilled").length,1);
  assert.equal(await quantity(a)+await quantity(b)+await quantity(c),100);
  pass("Concurrent buy/cancel cannot double transfer");
  const id3=randomUUID();await m.create(a,id3,terms);
  await assert.rejects(m.close(a,randomUUID(),id3,"expire"),/market_not_expired/);
  clock+=86400000;
  await assert.rejects(m.buy(b,randomUUID(),id3,7),/market_purchase_invalid/);
  await seed(a,999);
  const cancelNonce=randomUUID(),pending=await m.close(a,cancelNonce,id3,"expire");
  assert.equal(pending.status,"return_pending");
  assert((await m.close(a,cancelNonce,id3,"expire")).duplicate);
  await assert.rejects(m.close(a,randomUUID(),id3,"claim"),/market_inventory_full/);
  assert.equal(await quantity(a),999);
  pass("Expired listing cannot sell; full bag retains escrow without loss");
  await pool.end();pool=new Pool(cfg);m=createMarketplaceRepository(tx,{clock:()=>clock});
  await seed(a,980);
  const claim=randomUUID();
  assert.equal((await m.close(a,claim,id3,"claim")).status,"returned");
  assert((await m.close(a,claim,id3,"claim")).duplicate);
  assert.equal(await quantity(a),990);
  await assert.rejects(m.close(a,randomUUID(),id3,"claim"),/market_listing_stale/);
  pass("Escrow survives reconnect and claim returns once");
  const id4=randomUUID(),id5=randomUUID();
  await m.create(a,id4,terms);await m.create(a,id5,terms);
  const page1=await m.browse({limit:1}),page2=await m.browse({limit:1,cursor:page1.next});
  assert.equal(page1.entries.length,1);assert.equal(page2.entries.length,1);
  assert.deepEqual(new Set([page1.entries[0].listing_id,page2.entries[0].listing_id]),new Set([id4,id5]));
  assert.equal(page2.next,null);
  for(const item of [...page1.entries,...page2.entries]){
   assert(!Object.hasOwn(item,"seller_id")&&!Object.hasOwn(item,"buyer_id")&&!Object.hasOwn(item,"accountId"));
  }
  assert((await m.history(a)).some(row=>row.listing_id===id4));
  assert.deepEqual(await m.history(b),[]);
  await assert.rejects(m.history({...a,accountId:b.accountId}),/market_identity/);
  await assert.rejects(m.browse({limit:21}),/market_page_invalid/);
  pass("Bounded active listing pages and private seller history");
  await admin.query("INSERT INTO social_blocks(blocker,blocked) VALUES($1,$2)",[a.accountId,b.accountId]);
  await assert.rejects(m.buy(b,randomUUID(),id4,7),/market_trade_blocked/);
  await seed(c,999);
  await assert.rejects(m.buy(c,randomUUID(),id4,7),/market_inventory_full/);
  assert((await m.browse()).entries.some(x=>x.listing_id===id4));
  pass("Blocked buyer and full inventory cannot consume escrow");
  clock+=86400000;
  assert.deepEqual((await m.browse()).entries,[]);
  assert.equal((await m.close(a,randomUUID(),id4,"expire")).status,"returned");
  assert.equal((await m.close(a,randomUUID(),id5,"expire")).status,"returned");
  pass("Expired listings hidden; owner returns escrow");
  for(const role of ["anon","authenticated"]){
   const r=await admin.query("SELECT has_table_privilege($1,'public.market_escrow','SELECT') AS readable,has_table_privilege($1,'public.market_escrow','INSERT') AS writable",[role]);
   assert.equal(r.rows[0].readable,false);assert.equal(r.rows[0].writable,false);
  }
  const access=(await admin.query("SELECT relrowsecurity FROM pg_class WHERE oid='public.market_escrow'::regclass")).rows[0];
  assert.equal(access.relrowsecurity,true);
  pass("New table RLS enabled; browser roles have no direct access");
  console.log("LW03_MARKET_REAL_POSTGRES_PASS checks="+checks);
 }finally{await pool.end();await admin.end()}
})().catch(e=>{console.error(e);process.exitCode=1});
