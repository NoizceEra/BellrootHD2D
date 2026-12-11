"use strict";
// Staged LW09 transaction repository. Deliberately not registered with the server.
// All writers lock character rows before inventory. Purchase locks both in UUID order,
// then the listing; cancel/claim lock seller then listing. No live routes or jobs.
const {listingTerms,purchasePreflight}=require("./world_lw_market_contract");
const {CAP,STACK,MAX_COINS}=require("./world_economy_catalog");
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const uuid=v=>typeof v==="string"&&UUID.test(v);
const fail=code=>{throw Error(code)};
const allowed=id=>["root_fibre","iron_bloom"].includes(id);
const signature=(...v)=>JSON.stringify(v);
function createMarketplaceRepository(tx,{clock=Date.now}={}){
 const one=async(c,q,a=[]) => (await c.query(q,a)).rows[0]||null;
 const rows=async(c,q,a=[]) => (await c.query(q,a)).rows;
 function identity(actor){if(!uuid(actor?.accountId)||!uuid(actor?.characterId))fail("market_identity")}
 function nonce(id){if(!uuid(id))fail("market_request")}
 function now(){const t=clock();if(!Number.isSafeInteger(t)||t<0||t>Number.MAX_SAFE_INTEGER-86400000)fail("market_clock");return t}
 async function lock(c,id,account=null){
  const row=await one(c,"SELECT character_id,account_id,coins FROM player_characters WHERE character_id=$1 FOR UPDATE",[id]);
  if(!row||account&&row.account_id!==account)fail("market_identity");
  const a=await one(c,"SELECT status FROM player_accounts WHERE account_id=$1",[row.account_id]);
  if(a?.status!=="active")fail("market_identity");
  row.coins=Number(row.coins);if(!Number.isSafeInteger(row.coins)||row.coins<0||row.coins>MAX_COINS)fail("market_balance");
  return row;
 }
 async function prior(c,actor,request,action,sig){
  const r=await one(c,"SELECT character_id,kind,result FROM mutation_receipts WHERE mutation_id=$1",[request]);
  if(!r)return null;
  if(r.character_id!==actor.character_id||r.kind!=="market_"+action||r.result.signature!==sig)fail("market_receipt_conflict");
  return {...r.result,duplicate:true};
 }
 async function receipt(c,actor,request,action,sig,result,coins=actor.coins){
  const r=await one(c,"UPDATE player_characters SET coins=$2,revision=revision+1,updated_at=now() WHERE character_id=$1 RETURNING revision",[actor.character_id,coins]);
  await c.query("INSERT INTO mutation_receipts(mutation_id,character_id,kind,committed_revision,result) VALUES($1,$2,$3,$4,$5)",[request,actor.character_id,"market_"+action,r.revision,JSON.stringify({...result,signature:sig})]);
  return {...result,signature:sig,duplicate:false};
 }
 async function bag(c,id){
  const result=Object.create(null);
  for(const row of await rows(c,"SELECT item_id,quantity FROM character_inventory WHERE character_id=$1",[id]))result[row.item_id]=Number(row.quantity);
  return result;
 }
 function fits(b,id,n){return Number.isSafeInteger(b[id]||0)&&(b[id]||0)+n<=STACK&&(Object.hasOwn(b,id)||Object.keys(b).length<CAP)}
 async function setQty(c,id,item,quantity){
  if(!Number.isSafeInteger(quantity)||quantity<0||quantity>1000000000)fail("market_quantity");
  if(quantity===0)await c.query("DELETE FROM character_inventory WHERE character_id=$1 AND item_id=$2",[id,item]);
  else await c.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,$2,$3) ON CONFLICT(character_id,item_id) DO UPDATE SET quantity=EXCLUDED.quantity",[id,item,quantity]);
 }
 async function listing(c,id,locked=false){
  return one(c,"SELECT * FROM market_escrow WHERE listing_id=$1"+(locked?" FOR UPDATE":""),[id]);
 }
 const run=fn=>tx(fn).catch(e=>{if(e.code==="23505")fail("market_receipt_conflict");throw e});
 async function create(actor,request,input){
  identity(actor);nonce(request);
  if(!allowed(input?.item_id))fail("market_listing_invalid");
  const sig=signature(input.item_id,input.quantity,input.unit_price);
  return run(async c=>{
   const seller=await lock(c,actor.characterId,actor.accountId);
   const old=await prior(c,seller,request,"create",sig);if(old)return old;
   const t=now(),terms=listingTerms(input,t);
   const count=Number((await one(c,"SELECT COUNT(*) AS n FROM market_escrow WHERE seller_id=$1 AND status IN ('open','return_pending')",[seller.character_id])).n);
   if(count>=8)fail("market_listing_limit");
   const b=await bag(c,seller.character_id),have=b[terms.item_id]||0;
   if(!Number.isSafeInteger(have)||have<terms.quantity)fail("market_missing_material");
   await setQty(c,seller.character_id,terms.item_id,have-terms.quantity);
   await c.query("INSERT INTO market_escrow(listing_id,seller_id,item_id,quantity,unit_price,created_ms,expires_ms) VALUES($1,$2,$3,$4,$5,$6,$7)",[request,seller.character_id,terms.item_id,terms.quantity,terms.unit_price,t,terms.expires_at]);
   return receipt(c,seller,request,"create",sig,{listing_id:request,status:"open",item_id:terms.item_id,quantity:terms.quantity,unit_price:terms.unit_price,expires_at:terms.expires_at});
  });
 }
 async function buy(actor,request,id,expectedPrice){
  identity(actor);nonce(request);nonce(id);
  if(!Number.isSafeInteger(expectedPrice)||expectedPrice<1||expectedPrice>10000)fail("market_purchase_invalid");
  const sig=signature(id,expectedPrice);
  return run(async c=>{
   const initial=await listing(c,id);if(!initial)fail("market_listing_missing");
   if(initial.seller_id===actor.characterId)fail("market_self_trade");
   const locked={};
   for(const char of [actor.characterId,initial.seller_id].sort())locked[char]=await lock(c,char,char===actor.characterId?actor.accountId:null);
   const buyer=locked[actor.characterId],seller=locked[initial.seller_id];
   if(buyer.account_id===seller.account_id)fail("market_self_trade");
   const old=await prior(c,buyer,request,"buy",sig);if(old)return old;
   const l=await listing(c,id,true);
   if(!l||l.seller_id!==seller.character_id||l.status!=="open"||l.unit_price!==expectedPrice)fail("market_listing_stale");
   const t=now(),terms=listingTerms({item_id:l.item_id,quantity:l.quantity,unit_price:l.unit_price},Number(l.created_ms));
   if(terms.expires_at!==Number(l.expires_ms))fail("market_listing_invalid");
   const money=purchasePreflight(terms,{buyerBalance:buyer.coins,sellerBalance:seller.coins,now:t});
   // Direct-trade block semantics apply to the marketplace too.
   await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
   if(await one(c,"SELECT blocker FROM social_blocks WHERE (blocker=$1 AND blocked=$2) OR (blocker=$2 AND blocked=$1)",[buyer.account_id,seller.account_id]))fail("market_trade_blocked");
   const b=await bag(c,buyer.character_id);
   if(!fits(b,l.item_id,l.quantity))fail("market_inventory_full");
   await setQty(c,buyer.character_id,l.item_id,(b[l.item_id]||0)+l.quantity);
   await c.query("UPDATE market_escrow SET status='sold',buyer_id=$2 WHERE listing_id=$1",[id,buyer.character_id]);
   await c.query("UPDATE player_characters SET coins=$2,revision=revision+1,updated_at=now() WHERE character_id=$1",[seller.character_id,seller.coins+money.seller_credit]);
   return receipt(c,buyer,request,"buy",sig,{listing_id:id,status:"sold",item_id:l.item_id,quantity:l.quantity,...money},buyer.coins-money.buyer_debit);
  });
 }
 async function close(actor,request,id,action){
  identity(actor);nonce(request);nonce(id);
  if(!["cancel","claim","expire"].includes(action))fail("market_request");
  const sig=signature(id,action);
  return run(async c=>{
   const seller=await lock(c,actor.characterId,actor.accountId);
   const old=await prior(c,seller,request,action,sig);if(old)return old;
   const l=await listing(c,id,true);
   if(!l||l.seller_id!==seller.character_id)fail("market_identity");
   if(action==="claim"?l.status!=="return_pending":l.status!=="open")fail("market_listing_stale");
   if(action==="expire"&&now()<Number(l.expires_ms))fail("market_not_expired");
   const b=await bag(c,seller.character_id),canReturn=fits(b,l.item_id,l.quantity);
   if(action==="claim"&&!canReturn)fail("market_inventory_full");
   const status=canReturn?"returned":"return_pending";
   if(canReturn)await setQty(c,seller.character_id,l.item_id,(b[l.item_id]||0)+l.quantity);
   await c.query("UPDATE market_escrow SET status=$2 WHERE listing_id=$1",[id,status]);
   return receipt(c,seller,request,action,sig,{listing_id:id,status,item_id:l.item_id,quantity:l.quantity});
  });
 }
 // These projections deliberately omit account IDs and buyer/seller character IDs.
 const view=row=>({listing_id:row.listing_id,item_id:row.item_id,quantity:row.quantity,unit_price:row.unit_price,expires_at:Number(row.expires_ms),status:row.status});
 function pageLimit(limit){if(!Number.isSafeInteger(limit)||limit<1||limit>20)fail("market_page_invalid")}
 async function browse({cursor=null,limit=20}={}){
  pageLimit(limit);
  if(cursor!==null&&(!cursor||!uuid(cursor.listing_id)||!Number.isSafeInteger(cursor.expires_at)||cursor.expires_at<0))fail("market_page_invalid");
  return tx(async c=>{
   const t=now();
   const result=cursor?
    await rows(c,"SELECT * FROM market_escrow WHERE status='open' AND expires_ms>$1 AND (expires_ms>$2 OR (expires_ms=$2 AND listing_id>$3)) ORDER BY expires_ms,listing_id LIMIT $4",[t,cursor.expires_at,cursor.listing_id,limit+1]):
    await rows(c,"SELECT * FROM market_escrow WHERE status='open' AND expires_ms>$1 ORDER BY expires_ms,listing_id LIMIT $2",[t,limit+1]);
   const entries=result.slice(0,limit).map(view),last=entries.at(-1);
   return {entries,next:result.length>limit?{listing_id:last.listing_id,expires_at:last.expires_at}:null};
  });
 }
 async function history(actor,limit=20){
  identity(actor);pageLimit(limit);
  return tx(async c=>{
   const seller=await lock(c,actor.characterId,actor.accountId);
   return (await rows(c,"SELECT * FROM market_escrow WHERE seller_id=$1 ORDER BY CASE WHEN status='return_pending' THEN 0 WHEN status='open' THEN 1 ELSE 2 END,created_ms DESC,listing_id LIMIT $2",[seller.character_id,limit])).map(view);
  });
 }
 // Explicit bounded maintenance entry point; never starts a timer on import.
 // Snapshot candidates without holding listing locks; close uses the normal lock order.
 // Inactive owners remain in escrow for operator/account-lifecycle review.
 async function expireBatch(limit=20){
  pageLimit(limit);
  const candidates=await tx(c=>rows(c,"SELECT m.listing_id,m.seller_id,p.account_id FROM market_escrow m JOIN player_characters p ON p.character_id=m.seller_id JOIN player_accounts a ON a.account_id=p.account_id WHERE m.status='open' AND m.expires_ms<=$1 AND a.status='active' ORDER BY m.expires_ms,m.listing_id LIMIT $2",[now(),limit]));
  const {randomUUID}=require("node:crypto");
  const result={examined:candidates.length,returned:0,pending:0,skipped:0,failed:0};
  for(const row of candidates){
   try{
    const out=await close({accountId:row.account_id,characterId:row.seller_id},randomUUID(),row.listing_id,"expire");
    if(out.status==="returned")result.returned++;else result.pending++;
   }catch(e){
    if(["market_listing_stale","market_identity","market_not_expired"].includes(e.message))result.skipped++;
    else result.failed++;
   }
  }
  return result;
 }
 let readyUntil=0,readyResult=false,checking=null;
 async function ready(){
  if(Date.now()<readyUntil)return readyResult;
  if(checking)return checking;
  checking=tx(async c=>{await c.query("SELECT listing_id FROM market_escrow LIMIT 0");return true})
   .then(()=>true,()=>false).then(ok=>{readyResult=ok;readyUntil=Date.now()+15000;return ok}).finally(()=>{checking=null});
  return checking;
 }
 return {ready,create,buy,close,browse,history,expireBatch};
}
module.exports={createMarketplaceRepository};
