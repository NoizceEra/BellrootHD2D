"use strict";
const DEFAULT_CATALOG=require("./world_economy_catalog");
const regional=require("./world_regional_market");
const {recordAcquisitions}=require("./world_lw_discovery_repository");
const {MAX_COINS}=DEFAULT_CATALOG;
const {KEY:PROVISION_KEY,bonusFor,validBonus}=require("./world_provisions");
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const fail=code=>{throw Error(code)};
const qty=n=>Number.isSafeInteger(n)&&n>=1&&n<=99;
const safeCoins=n=>Number.isSafeInteger(n)&&n>=0&&n<=MAX_COINS;
function createEconomyRepository(pool,tx,social,catalog=DEFAULT_CATALOG){
 const {items,recipes,compatible,defaults,active,discoverable,known,salvageYield,CAP,STACK}=catalog;
 const discoveryEnabled=process.env.BELLROOT_DISCOVERY_HISTORY_ENABLED==="1";
 const rows=async(c,q,a=[])=> (await c.query(q,a)).rows;
 const one=async(c,q,a=[])=> (await rows(c,q,a))[0]||null;
 let enabled=false,checked=0,checking=null;
 async function ready(){
  if(enabled)return true;if(checking)return checking;if(Date.now()-checked<15000)return false;checked=Date.now();
  checking=(async()=>{try{if(social&&!await social.ready())return false;await pool.query("SELECT 1 FROM economy_equipment LIMIT 0");await pool.query("SELECT 1 FROM economy_stock LIMIT 0");enabled=true;return true}catch{return false}finally{checking=null}})();return checking;
 }
 async function lock(c,identity){
  if(!UUID.test(identity.accountId||"")||!UUID.test(identity.characterId||""))fail("economy_invalid_identity");
  const row=await one(c,"SELECT character_id,calling,coins,revision FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[identity.accountId,identity.characterId]);
  if(!row)fail("economy_character_not_found");return {...row,coins:Number(row.coins)};
 }
 async function inventory(c,id){return Object.fromEntries((await rows(c,"SELECT item_id,quantity FROM character_inventory WHERE character_id=$1",[id])).map(r=>[r.item_id,Number(r.quantity)]))}
 async function equipment(c,id){return Object.fromEntries((await rows(c,"SELECT slot,item_id FROM economy_equipment WHERE character_id=$1",[id])).map(r=>[r.slot,r.item_id]))}
 async function init(c,row){
  const id=row.character_id,gear=await equipment(c,id);
  if(Object.keys(gear).length)return gear;
  const owned=await inventory(c,id),starter=defaults(row.calling),leaves=owned.sentinel_leaf||0;
  // One-time conversion of the old server-earned tiers; retain starter kit.
  for(const [slot,base]of Object.entries(starter)){
   const tier=leaves>=5?2:leaves>=(slot==="weapon"?1:3)?1:0,chosen=base.slice(0,-1)+tier;
   for(const item of new Set([base,chosen]))if(!owned[item])await c.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,$2,1)",[id,item]);
   await c.query("INSERT INTO economy_equipment(character_id,slot,item_id) VALUES($1,$2,$3)",[id,slot,chosen]);gear[slot]=chosen;
  }
  return gear;
 }
 const disciplines=["smithing","tailoring","gathering","cooking"];
 const masteryKey=discipline=>"_server_profession_"+discipline;
 const rank=n=>n>=100?"Master":n>=40?"Expert":n>=15?"Journeyman":n>=5?"Apprentice":"Novice";
 async function professions(c,id){
  const ledger=await rows(c,"SELECT quest_id,stage FROM character_quests WHERE character_id=$1",[id]);
  return Object.fromEntries(disciplines.map(d=>{
   const xp=Math.max(0,Math.min(1000,Number(ledger.find(r=>r.quest_id===masteryKey(d))?.stage)||0));
   return [d,{xp,rank:rank(xp),next:[5,15,40,100].find(n=>n>xp)??null}];
  }));
 }
 async function train(c,id,discipline,tier){
  const key=masteryKey(discipline),prior=await one(c,"SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[id,key]);
  const xp=Math.min(1000,Number(prior?.stage||0)+Math.max(1,tier));
  await c.query("INSERT INTO character_quests(character_id,quest_id,stage) VALUES($1,$2,$3) ON CONFLICT(character_id,quest_id) DO UPDATE SET stage=EXCLUDED.stage",[id,key,xp]);
 }
 const recipeKey=id=>"_server_recipe_"+id;
 async function learnedRecipes(c,id){
  const ledger=await rows(c,"SELECT quest_id FROM character_quests WHERE character_id=$1",[id]);
  return new Set(ledger.filter(r=>r.quest_id.startsWith("_server_recipe_")).map(r=>r.quest_id.slice("_server_recipe_".length)).filter(id=>Object.hasOwn(recipes,id)));
 }
 // Persist knowledge derived from what the character holds (signature
 // material or finished piece) so selling the last one never un-learns it.
 // bags: before+after of a mutation, so a same-transaction sale still counts.
 async function learnDerived(c,id,bags){
  const learned=await learnedRecipes(c,id),union={},fresh=[];
  for(const bag of bags)for(const [item,n]of Object.entries(bag))union[item]=Math.max(union[item]||0,n);
  for(const r of Object.values(recipes))if(discoverable(r)&&!learned.has(r.id)&&known(r,learned,union)){
   // RETURNING proves this call persisted the learning, so the client
   // toast fires exactly once (at-most-once if that packet is lost).
   const inserted=await c.query("INSERT INTO character_quests(character_id,quest_id,stage) VALUES($1,$2,1) ON CONFLICT(character_id,quest_id) DO NOTHING RETURNING quest_id",[id,recipeKey(r.id)]);
   learned.add(r.id);if(inserted.rows.length)fresh.push(r.id);
  }
  return {known:Object.values(recipes).filter(r=>known(r,learned,union)).map(r=>r.id).sort(),learned:fresh.sort()};
 }
 async function provisionBonus(c,id){
  const row=await one(c,"SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[id,PROVISION_KEY]);
  return validBonus(Number(row?.stage||0));
 }
 async function snapshot(identity){
  return tx(async c=>{const row=await lock(c,identity),gear=await init(c,row),bag=await inventory(c,row.character_id),derived=await learnDerived(c,row.character_id,[bag]);return {coins:row.coins,inventory:bag,equipment:gear,calling:row.calling,capacity:CAP,stack_limit:STACK,professions:await professions(c,row.character_id),provision_bonus:await provisionBonus(c,row.character_id),known_recipes:derived.known,learned_recipes:derived.learned}});
 }
 async function currentEquipment(id){return enabled?equipment(pool,id):null}
 function delta(bag,id,n){
  const next=(bag[id]||0)+n;
  if(!items[id]||next<0)fail("economy_missing_item");
  if(n>0&&next>STACK)fail("economy_stack_limit");
  if(next===0)delete bag[id];else bag[id]=next;
 }
 function validateBag(before,after,gear){
  if(Object.keys(after).length>Math.max(CAP,Object.keys(before).length))fail("economy_inventory_full");
  for(const id of Object.values(gear))if(id&&!after[id])fail("economy_item_equipped");
 }
 async function saveBag(c,id,before,after){
  for(const item of new Set([...Object.keys(before),...Object.keys(after)])){
   if(before[item]===after[item])continue;
   if(!after[item])await c.query("DELETE FROM character_inventory WHERE character_id=$1 AND item_id=$2",[id,item]);
   else await c.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,$2,$3) ON CONFLICT(character_id,item_id) DO UPDATE SET quantity=EXCLUDED.quantity",[id,item,after[item]]);
  }
 }
 async function receipt(c,id,mutation,kind,signature){
  if(!UUID.test(mutation||""))fail("economy_invalid_receipt");
  const old=await one(c,"SELECT character_id,kind,result FROM mutation_receipts WHERE mutation_id=$1",[mutation]);
  if(!old)return null;
  if(old.character_id!==id||old.kind!==kind||old.result.signature!==signature)fail("economy_receipt_conflict");
  return {...old.result,duplicate:true};
 }
 async function writeReceipt(c,id,mutation,kind,result,coins){
  const updated=await one(c,"UPDATE player_characters SET coins=$2,revision=revision+1,updated_at=now() WHERE character_id=$1 RETURNING revision",[id,coins]);
  await c.query("INSERT INTO mutation_receipts(mutation_id,character_id,kind,committed_revision,result) VALUES($1,$2,$3,$4,$5)",[mutation,id,kind,updated.revision,JSON.stringify(result)]);
 }
 async function stockInfo(c,i){
  let row=await one(c,"SELECT remaining,restock_at FROM economy_stock WHERE item_id=$1 FOR UPDATE",[i.id]);
  const now=Date.now();
  if(!row){await c.query("INSERT INTO economy_stock(item_id,remaining,restock_at) VALUES($1,$2,$3) ON CONFLICT DO NOTHING",[i.id,i.stock,new Date(now+3600000)]);row=await one(c,"SELECT remaining,restock_at FROM economy_stock WHERE item_id=$1 FOR UPDATE",[i.id])}
  let remaining=Number(row.remaining),restock=new Date(row.restock_at);
  if(restock.getTime()<=now){remaining=i.stock;restock=new Date(now+3600000)}
  if(Number(row.remaining)!==remaining||new Date(row.restock_at).getTime()!==restock.getTime())await c.query("UPDATE economy_stock SET remaining=$2,restock_at=$3 WHERE item_id=$1",[i.id,remaining,restock]);
  return {remaining,restock,now};
 }
 async function stock(c,i,amount){
  const {remaining,restock}=await stockInfo(c,i);
  if(remaining<amount)fail("economy_out_of_stock");
  await c.query("UPDATE economy_stock SET remaining=$2,restock_at=$3 WHERE item_id=$1",[i.id,remaining-amount,restock]);
 }
 async function regionalQuotes(profile){
  if(!Object.hasOwn(regional.PROFILES,profile))fail("economy_regional_profile");
  return tx(async c=>{const out=[];for(const item of [...regional.PROFILES[profile].materials].sort()){const info=await stockInfo(c,items[item]);out.push(regional.quote(profile,item,info.remaining,info.restock.getTime(),info.now,0))}return out});
 }
 async function mutate(identity,action,data,mutation){
  if(!["buy","sell","craft","salvage","equip","unequip","eat","regional_buy"].includes(action))fail("economy_invalid_action");
  const signature=JSON.stringify([action,data.item_id||null,data.quantity??null,data.slot||null,...(action==="regional_buy"?[data.profile,data.quote]:[])]);
  return tx(async c=>{
   const row=await lock(c,identity),id=row.character_id,old=await receipt(c,id,mutation,"economy",signature);if(old)return old;
   const gear=await init(c,row),before=await inventory(c,id),bag={...before};let coins=row.coins;
   const i=items[data.item_id];let purchase=null,gearSlot=null,training=null,crafted=null,salvaged=null;
   if(action==="regional_buy"){
    const profile=Object.hasOwn(regional.PROFILES,data.profile)?regional.PROFILES[data.profile]:null;
    if(!profile||!profile.materials.includes(data.item_id)||!qty(data.quantity)||data.quantity>10||typeof data.quote!=="string"||data.quote.length!==64)fail("economy_regional_quote_stale");
    const info=await stockInfo(c,i),current=regional.quote(data.profile,i.id,info.remaining,info.restock.getTime(),info.now,0);
    let cost;try{cost=regional.validateQuote(current,data)}catch{fail("economy_regional_quote_stale")}
    if(coins<cost)fail("economy_insufficient_coins");
    delta(bag,i.id,data.quantity);coins-=cost;
    await c.query("UPDATE economy_stock SET remaining=$2,restock_at=$3 WHERE item_id=$1",[i.id,info.remaining-data.quantity,info.restock]);
   }else if(action==="eat"){
    const bonus=bonusFor(data.item_id);
    if(!bonus||!active(i)||i.provision!==true||data.quantity!==undefined&&data.quantity!==1)fail("economy_invalid_provision");
    if(await provisionBonus(c,id))fail("economy_provision_active");
    delta(bag,i.id,-1);
    await c.query("INSERT INTO character_quests(character_id,quest_id,stage) VALUES($1,$2,$3) ON CONFLICT(character_id,quest_id) DO UPDATE SET stage=EXCLUDED.stage",[id,PROVISION_KEY,bonus]);
   }else if(action==="equip"){
    if(!i||!compatible(row.calling,i.id,i.kind)||!bag[i.id])fail("economy_incompatible_item");
    gear[i.kind]=i.id;gearSlot=i.kind;
   }else if(action==="unequip"){
    if(!["weapon","armour"].includes(data.slot))fail("economy_invalid_action");
    gear[data.slot]="";gearSlot=data.slot;
   }else if(action==="craft"){
    const r=recipes[data.item_id];if(!r)fail("economy_invalid_recipe");
    // Bounded batch crafting (owner mandate 2026-12-18: crafting better gear
    // without ten sequential clicks). Quantity was previously ignored while
    // still entering the receipt signature; now it is validated fail-closed
    // (1-10, regional_buy precedent) and every cost scales exactly as N
    // sequential crafts would, atomically in this one transaction/receipt.
    const amount=data.quantity??1;
    if(!Number.isSafeInteger(amount)||amount<1||amount>10)fail("economy_invalid_quantity");
    if(r.profession==="cooking"){
     if((await professions(c,id)).cooking.xp<r.mastery)fail("economy_profession_locked");
    }else if(!compatible(row.calling,r.output,items[r.output].kind))fail("economy_incompatible_item");
    if(discoverable(r)&&!known(r,await learnedRecipes(c,id),bag))fail("economy_recipe_unknown");
    if(coins<r.coins*amount)fail("economy_insufficient_coins");
    for(const [mat,n]of Object.entries(r.materials))if((bag[mat]||0)<n*amount)fail("economy_missing_item");
    for(const [mat,n]of Object.entries(r.materials))delta(bag,mat,-n*amount);
    delta(bag,r.output,amount);coins-=r.coins*amount;crafted={item_id:r.output,quantity:amount};
    training=r.profession==="cooking"?{discipline:"cooking",tier:r.experience*amount}:{discipline:items[r.output].kind==="weapon"?"smithing":"tailoring",tier:items[r.output].tier*amount};
   }else if(action==="salvage"){
    // Server-authoritative salvage: yield comes only from the catalog
    // recipe (client-sent yields/prices ignored). No calling or
    // recipe-known requirement — dismantling traded other-calling gear
    // is the point. Quantity 1-10 fail-closed, yield is per unit times
    // quantity (never floor(total/2), which would mint materials by
    // batching). The equipped copy is never consumed.
    const amount=data.quantity??1;
    if(!Number.isSafeInteger(amount)||amount<1||amount>10)fail("economy_invalid_quantity");
    const back=salvageYield(data.item_id);
    if(!Object.keys(back).length)fail("economy_invalid_item");
    if((bag[data.item_id]||0)<amount)fail("economy_missing_item");
    if(Object.values(gear).includes(data.item_id)&&(bag[data.item_id]||0)-1<amount)fail("economy_item_equipped");
    delta(bag,data.item_id,-amount);
    const returned={};for(const [mat,n]of Object.entries(back)){delta(bag,mat,n*amount);returned[mat]=n*amount}
    salvaged={item_id:data.item_id,quantity:amount,returned};
   }else{
    const amount=data.quantity;if(!qty(amount)||!i||!(i[action]>0))fail("economy_invalid_item");
    if(action==="buy"){
     if(coins<i.buy*amount)fail("economy_insufficient_coins");
     delta(bag,i.id,amount);coins-=i.buy*amount;purchase=[i,amount];
    }else{delta(bag,i.id,-amount);coins+=i.sell*amount}
   }
   if(!safeCoins(coins))fail("economy_coin_limit");
   validateBag(before,bag,gear);if(purchase)await stock(c,...purchase);
   if(gearSlot)await c.query("UPDATE economy_equipment SET item_id=$3 WHERE character_id=$1 AND slot=$2",[id,gearSlot,gear[gearSlot]]);
   await saveBag(c,id,before,bag);
   if(discoveryEnabled)await recordAcquisitions(c,id,before,bag);
   const derived=await learnDerived(c,id,[before,bag]);
   if(training)await train(c,id,training.discipline,training.tier);
   const result={signature,action,coins,inventory:bag,equipment:gear,provision_bonus:await provisionBonus(c,id),known_recipes:derived.known,learned_recipes:derived.learned,...(crafted?{crafted}:{}),...(salvaged?{salvaged}:{}),...(training?{professions:await professions(c,id)}:{})};
   await writeReceipt(c,id,mutation,"economy",result,coins);return result;
  });
 }
 function validateOffer(value){
  if(!value||typeof value!=="object"||Array.isArray(value)||!safeCoins(value.coins)||value.coins>100000||!value.items||typeof value.items!=="object"||Array.isArray(value.items))fail("economy_invalid_offer");
  const entries=Object.entries(value.items);if(entries.length>8||entries.some(([id,n])=>!active(items[id])||items[id].tier===0||!qty(n)))fail("economy_invalid_offer");
  return {coins:value.coins,items:Object.fromEntries(entries.sort(([a],[b])=>a.localeCompare(b)))};
 }
 async function settle(a,b,offerA,offerB,mutation){
  if(a.accountId===b.accountId||a.characterId===b.characterId)fail("economy_invalid_trade");
  const oa=validateOffer(offerA),ob=validateOffer(offerB);
  const signature=JSON.stringify([a.characterId,b.characterId,oa,ob]);
  const socialReady=social&&await social.ready();
  if(social&&!socialReady)fail("economy_social_unavailable");
  if(!oa.coins&&!ob.coins&&!Object.keys(oa.items).length&&!Object.keys(ob.items).length)fail("economy_empty_trade");
  return tx(async c=>{
   // All economic and combat writers share character row locks; trades acquire both in stable order.
   const locked={};for(const p of [a,b].sort((x,y)=>x.characterId.localeCompare(y.characterId)))locked[p.characterId]=await lock(c,p);
   const old=await receipt(c,a.characterId,mutation,"economy_trade",signature);if(old)return old;
   if(socialReady){
    await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
    if(await one(c,"SELECT blocker FROM social_blocks WHERE (blocker=$1 AND blocked=$2) OR (blocker=$2 AND blocked=$1)",[a.accountId,b.accountId]))fail("economy_trade_blocked");
   }
   const plans=[];
   for(const [p,give,take]of [[a,oa,ob],[b,ob,oa]]){
    const row=locked[p.characterId],gear=await init(c,row),before=await inventory(c,p.characterId),bag={...before};
    if(row.coins<give.coins)fail("economy_insufficient_coins");
    // Outgoing ownership checked before incoming transfers, even for identical items.
    for(const [id,n]of Object.entries(give.items)){delta(bag,id,-n);if(Object.values(gear).includes(id)&&!bag[id])fail("economy_item_equipped")}
    for(const [id,n]of Object.entries(take.items))delta(bag,id,n);
    const coins=row.coins-give.coins+take.coins;if(!safeCoins(coins))fail("economy_coin_limit");
    validateBag(before,bag,gear);plans.push({p,before,bag,coins});
   }
   const learnedRecipes={};
   for(const plan of plans){await saveBag(c,plan.p.characterId,plan.before,plan.bag);if(discoveryEnabled)await recordAcquisitions(c,plan.p.characterId,plan.before,plan.bag);learnedRecipes[plan.p.characterId]=(await learnDerived(c,plan.p.characterId,[plan.before,plan.bag])).learned}
   const result={signature,action:"trade",settled:true,learned_recipes:learnedRecipes};
   await writeReceipt(c,a.characterId,mutation,"economy_trade",result,plans[0].coins);
   await c.query("UPDATE player_characters SET coins=$2,revision=revision+1,updated_at=now() WHERE character_id=$1",[b.characterId,plans[1].coins]);return result;
  });
 }

 // Other-calling commissions (owner mandate 2026-12-18: crafting better
 // gear as a social loop). Synchronous, trade-session pattern: nothing is
 // reserved or escrowed until both sides confirm, so no schema. The
 // requester supplies every material, the recipe coins and a negotiated
 // fee; the crafter must be calling-compatible AND recipe-known (the
 // discovery gate binds the hands, not the purse); output lands in the
 // requester's bag, fee + smithing/tailoring training go to the crafter.
 // Cooking and Fen tier-4 masterwork stay out of v1 (controller enforces
 // the base-workshop location). Quote is pure catalog math shared with
 // the controller breakdown; settle recomputes it, never trusts a client.
 function commissionQuote(item_id,quantity,fee){
  const r=typeof item_id==="string"&&Object.hasOwn(recipes,item_id)?recipes[item_id]:null;
  if(!r||r.profession==="cooking"||!active(items[r.output]))return null;
  if(!Number.isSafeInteger(quantity)||quantity<1||quantity>10)return null;
  if(!Number.isSafeInteger(fee)||fee<0||fee>100000)return null;
  const materials=Object.fromEntries(Object.entries(r.materials).map(([m,n])=>[m,n*quantity]));
  return {item_id:r.id,name:r.name,quantity,materials,recipe_coins:r.coins*quantity,fee,total_coins:r.coins*quantity+fee};
 }
 async function settleCommission(requester,crafter,terms,mutation){
  if(requester.accountId===crafter.accountId||requester.characterId===crafter.characterId)fail("economy_invalid_commission");
  const quote=commissionQuote(terms?.item_id,terms?.quantity,terms?.fee);
  if(!quote)fail("economy_invalid_commission");
  const signature=JSON.stringify([requester.characterId,crafter.characterId,quote.item_id,quote.quantity,quote.fee]);
  const socialReady=social&&await social.ready();
  if(social&&!socialReady)fail("economy_social_unavailable");
  return tx(async c=>{
   const locked={};for(const p of [requester,crafter].sort((x,y)=>x.characterId.localeCompare(y.characterId)))locked[p.characterId]=await lock(c,p);
   const old=await receipt(c,requester.characterId,mutation,"economy_commission",signature);if(old)return old;
   if(socialReady){
    await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
    if(await one(c,"SELECT blocker FROM social_blocks WHERE (blocker=$1 AND blocked=$2) OR (blocker=$2 AND blocked=$1)",[requester.accountId,crafter.accountId]))fail("economy_trade_blocked");
   }
   const r=recipes[quote.item_id],reqRow=locked[requester.characterId],craftRow=locked[crafter.characterId];
   if(!compatible(craftRow.calling,r.output,items[r.output].kind))fail("economy_incompatible_item");
   const reqGear=await init(c,reqRow),reqBefore=await inventory(c,requester.characterId),reqBag={...reqBefore};
   const craftGear=await init(c,craftRow),craftBefore=await inventory(c,crafter.characterId),craftBag={...craftBefore};
   if(discoverable(r)&&!known(r,await learnedRecipes(c,crafter.characterId),craftBag))fail("economy_recipe_unknown");
   if(reqRow.coins<quote.total_coins)fail("economy_insufficient_coins");
   for(const [mat,n]of Object.entries(quote.materials))if((reqBag[mat]||0)<n)fail("economy_missing_item");
   for(const [mat,n]of Object.entries(quote.materials))delta(reqBag,mat,-n);
   delta(reqBag,r.output,quote.quantity);
   const reqCoins=reqRow.coins-quote.total_coins,craftCoins=craftRow.coins+quote.fee;
   if(!safeCoins(reqCoins)||!safeCoins(craftCoins))fail("economy_coin_limit");
   validateBag(reqBefore,reqBag,reqGear);validateBag(craftBefore,craftBag,craftGear);
   await saveBag(c,requester.characterId,reqBefore,reqBag);
   if(discoveryEnabled)await recordAcquisitions(c,requester.characterId,reqBefore,reqBag);
   const learnedRecipesOut={};
   learnedRecipesOut[requester.characterId]=(await learnDerived(c,requester.characterId,[reqBefore,reqBag])).learned;
   learnedRecipesOut[crafter.characterId]=(await learnDerived(c,crafter.characterId,[craftBefore,craftBag])).learned;
   await train(c,crafter.characterId,items[r.output].kind==="weapon"?"smithing":"tailoring",items[r.output].tier*quote.quantity);
   const result={signature,action:"commission",settled:true,item_id:quote.item_id,quantity:quote.quantity,fee:quote.fee,learned_recipes:learnedRecipesOut};
   await writeReceipt(c,requester.characterId,mutation,"economy_commission",result,reqCoins);
   await c.query("UPDATE player_characters SET coins=$2,revision=revision+1,updated_at=now() WHERE character_id=$1",[crafter.characterId,craftCoins]);return result;
  });
 }
 async function market(){
  const stockRows=await rows(pool,"SELECT item_id,remaining,restock_at FROM economy_stock");
  const stock=Object.fromEntries(stockRows.map(r=>[r.item_id,new Date(r.restock_at).getTime()<=Date.now()?items[r.item_id]?.stock||0:Number(r.remaining)]));
  return Object.values(items).filter(i=>i.buy).map(i=>({id:i.id,remaining:stock[i.id]??i.stock}));
 }
 return {ready,snapshot,currentEquipment,mutate,settle,validateOffer,commissionQuote,settleCommission,market,regionalQuotes};
}
module.exports={createEconomyRepository};
