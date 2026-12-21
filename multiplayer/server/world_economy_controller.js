"use strict";
const {randomUUID}=require("node:crypto");
const {items,recipes,compatible,signature,salvageYield}=require("./world_economy_catalog");
const {bonusFor}=require("./world_provisions");
const {ANCHOR}=require("./world_settlement_repository");
const GATE={x:.6,z:1.8},FEN_WORKSHOP={x:-100,z:-121},TTL=90000,TRADE_DECLINE_COOLDOWN_MS=30000;
const CITY=require("./lebellia_collision.json").services;
function createEconomyController({repository,everyone,send,clock=Date.now}){
 const economy=repository?.economy,trades=new Map(),byPeer=new Map(),commissions=new Map(),commissionByPeer=new Map();
 const declineCooldowns=new Map(); // sorted account pair -> until; invite-decline anti-spam
 const commissionDeclines=new Map(); // same, commission invites
 const pairKey=(a,b)=>a<b?a+"\0"+b:b+"\0"+a;
 // Privacy filter mirroring world_duel.js, both directions: either side
 // muting/blocking the other (session peer id or durable account sets
 // cached on the peer) or hiding presence makes the pair unavailable,
 // with no signal about which rule fired and nothing sent to the target.
 const filtered=(a,b)=>a.showPresence===false||b.showPresence===false||
  !!a.muted?.has(b.id)||!!b.muted?.has(a.id)||
  !!(a.accountId&&(b.blockedAccounts?.has(a.accountId)||b.mutedAccounts?.has(a.accountId)))||
  !!(b.accountId&&(a.blockedAccounts?.has(b.accountId)||a.mutedAccounts?.has(b.accountId)));
 const identity=p=>({accountId:p.accountId,characterId:p.characterId});
 const usable=p=>p?.joined&&!p.homePhase&&p.economyEnabled&&p.accountId&&p.characterId&&p.progressionCharacterId===p.characterId&&!p.pendingCharacter&&!p.inst.dungeons.locked(p);
 const near=(a,b)=>Number.isFinite(a.x)&&Number.isFinite(a.z)&&Number.isFinite(b.x)&&Number.isFinite(b.z)&&Math.hypot(a.x-b.x,a.z-b.z)<=4;
 const atChimecross=p=>p.inst.map==="chimecross"&&near(p,GATE);
 const atCity=(p,service)=>p.inst.map==="lebellia"&&p.mode==="input_v1"&&(p.progressionEpoch??0)===(p.selectionEpoch||0)&&near(p,CITY[service]);
 const atMerchant=p=>atChimecross(p)||atCity(p,"market");
 const atBaseWorkshop=p=>atChimecross(p)||atCity(p,"artisan");
 const atFenWorkshop=p=>p.inst.map==="willowmere_fen"&&p.mode==="input_v1"&&p.chorlingAuthority===true&&near(p,FEN_WORKSHOP);
 const fenMaster=p=>p.progressionCharacterId===p.characterId&&p.progressionEpoch===(p.selectionEpoch||0)&&Number.isSafeInteger(p.trialProgress?.quests?.fen_sluice_vigil)&&p.trialProgress.quests.fen_sluice_vigil>=2;
 const gardenNearby=p=>usable(p)&&p.settlementEnabled===true&&p.mode==="input_v1"&&p.inst.map==="chimecross"&&near(p,ANCHOR);
 async function atGarden(p){
  if(!gardenNearby(p)||!repository?.settlement)return false;
  const id=identity(p),epoch=p.selectionEpoch||0;
  try{const result=await repository.settlement.snapshot();return result.state.complete===true&&gardenNearby(p)&&same(p,id)&&(p.selectionEpoch||0)===epoch}catch{return false}
 }
 const canCraft=(p,r,garden=false)=>!!r&&(r.profession==="cooking"?(r.station==="chimecross"?(atBaseWorkshop(p)||garden&&gardenNearby(p)):atFenWorkshop(p)&&fenMaster(p)):(atBaseWorkshop(p)||atFenWorkshop(p)&&fenMaster(p)&&items[r.output].tier===4));
 const same=(p,id)=>p.accountId===id.accountId&&p.characterId===id.characterId;
 const member=p=>trades.get(byPeer.get(p.id));
 const error=(ws,code)=>send(ws,{type:"error",code});
 const close=(t,notice)=>{trades.delete(t.id);for(const x of t.members){byPeer.delete(x.p.id);send(x.ws,{type:"trade_closed",notice})}};
 function current(t){return t.members.every(x=>everyone.get(x.ws)===x.p&&usable(x.p)&&same(x.p,x.identity))&&t.members[0].p.inst===t.members[1].p.inst&&near(t.members[0].p,t.members[1].p)}
 function broadcast(t){for(const x of t.members){const other=t.members.find(y=>y!==x);send(x.ws,{type:"trade_state",id:t.id,phase:t.phase,revision:t.revision,expires_ms:Math.max(0,t.expires-clock()),partner:other.p.name,can_accept:t.phase==="invite"&&t.members[1]===x,offer:x.offer,other_offer:other.offer,confirmed:x.confirmed,other_confirmed:other.confirmed})}}
 const commissionOf=p=>commissions.get(commissionByPeer.get(p.id));
 const closeCommission=(t,notice)=>{commissions.delete(t.id);for(const x of t.members){commissionByPeer.delete(x.p.id);send(x.ws,{type:"commission_closed",notice})}};
 function currentCommission(t){return t.members.every(x=>everyone.get(x.ws)===x.p&&usable(x.p)&&same(x.p,x.identity)&&atBaseWorkshop(x.p))&&t.members[0].p.inst===t.members[1].p.inst&&near(t.members[0].p,t.members[1].p)}
 function broadcastCommission(t){const quote=t.terms?economy.commissionQuote(t.terms.item_id,t.terms.quantity,t.terms.fee):null;for(const x of t.members){const other=t.members.find(y=>y!==x);send(x.ws,{type:"commission_state",id:t.id,phase:t.phase,revision:t.revision,expires_ms:Math.max(0,t.expires-clock()),partner:other.p.name,role:t.members[0]===x?"requester":"crafter",can_accept:t.phase==="invite"&&t.members[1]===x,terms:t.terms,quote,confirmed:x.confirmed,other_confirmed:other.confirmed})}}
 function update(){for(const [key,until]of declineCooldowns)if(until<=clock())declineCooldowns.delete(key);for(const [key,until]of commissionDeclines)if(until<=clock())commissionDeclines.delete(key);for(const t of trades.values())if(t.phase!=="settling"&&(t.expires<=clock()||!current(t)))close(t,"Trade expired or participant unavailable. No items reserved.");for(const t of commissions.values())if(t.phase!=="settling"&&(t.expires<=clock()||!currentCommission(t)))closeCommission(t,"Commission expired or participant unavailable. No items reserved.")}
 function disconnect(p){const t=member(p);if(t&&t.phase!=="settling")close(t,"Trade cancelled.");const cm=commissionOf(p);if(cm&&cm.phase!=="settling")closeCommission(cm,"Commission cancelled.")}
 async function snapshot(ws,p,extraLearned=[]){
  const id=identity(p),epoch=p.selectionEpoch||0;
  const state=await economy.snapshot(id),stock=await economy.market(),garden=await atGarden(p);
  // One signature material teaches every calling's tier server-side; the
  // toast names only recipes this calling can actually see and craft.
  const learnedRecipes=[...new Set([...(state.learned_recipes||[]),...extraLearned])].filter(rid=>Object.hasOwn(recipes,rid)&&compatible(state.calling,recipes[rid].output,items[recipes[rid].output].kind)).map(rid=>({id:rid,name:recipes[rid].name}));
  const profile=p.settlementEnabled===true?(garden?"garden":atChimecross(p)?"chimecross":null):null;
  const regional_quotes=profile&&typeof economy.regionalQuotes==="function"?await economy.regionalQuotes(profile):[];
  if(everyone.get(ws)!==p||!same(p,id)||(p.selectionEpoch||0)!==epoch)return;
  send(ws,{type:"economy_state",...state,learned_recipes:learnedRecipes,...(profile?{regional_quotes}:{}),catalog:Object.values(items).map(i=>i.provision?{...i,provision_bonus:bonusFor(i.id)}:{...i,salvage:salvageYield(i.id),salvage_available_here:!!(recipes[i.id]&&recipes[i.id].profession!=="cooking"&&canCraft(p,recipes[i.id],garden))}),recipes:Object.values(recipes).filter(r=>r.profession==="cooking"||compatible(state.calling,r.output,items[r.output].kind)).map(r=>!state.known_recipes||state.known_recipes.includes(r.id)?{...r,known:true,available_here:canCraft(p,r,garden),...(r.profession==="cooking"?{mastery_met:state.professions.cooking.xp>=r.mastery}:{})}:{id:r.id,name:r.name,output:r.output,known:false,hint:signature(r),available_here:false}),stock,merchant:atMerchant(p),merchant_location:atCity(p,"market")?"Lebellia Bellmarket":atChimecross(p)?"Chimecross Trading Post":"",crafting_location:atCity(p,"artisan")?"Lebellia Artisan Row":atChimecross(p)?"Chimecross Trading Post":garden?"Resting Garden Kitchen":atFenWorkshop(p)?"Fen Masterwork Counter":"",fen_master:fenMaster(p)});
 }
 async function refresh(ws,p,id,learned=[]){if(everyone.get(ws)===p&&same(p,id)){await p.inst.progression.onCharacterSelected(ws,p);await snapshot(ws,p,learned)}}
 async function handle(ws,p,msg){
  if(!["economy_get","economy_action","trade_open","trade_accept","trade_offer","trade_confirm","trade_cancel","commission_open","commission_accept","commission_terms","commission_confirm","commission_cancel"].includes(msg.type))return false;
  if(!economy||!usable(p)){error(ws,"economy_account_required");return true}
  update();
  if(p.economyBusy||clock()-(p.lastEconomy||0)<400){error(ws,"economy_cooldown");return true}
  p.economyBusy=true;p.lastEconomy=clock();
  try{
   if(msg.type==="economy_get"){await snapshot(ws,p);return true}
   if(msg.type==="economy_action"){
    if(member(p)?.phase==="settling")throw Error("economy_trade_busy");
    if(["buy","sell"].includes(msg.action)&&!atMerchant(p))throw Error("economy_merchant_out_of_range");
    if(msg.action==="regional_buy"){
     const allowed=p.settlementEnabled===true&&(msg.profile==="chimecross"?atChimecross(p):msg.profile==="garden"&&await atGarden(p));
     if(!allowed||everyone.get(ws)!==p||!usable(p))throw Error("economy_merchant_out_of_range");
    }
    if(msg.action==="craft"){
     const recipe=typeof msg.item_id==="string"&&Object.hasOwn(recipes,msg.item_id)?recipes[msg.item_id]:null;
     const garden=recipe?.profession==="cooking"&&recipe.station==="chimecross"&&await atGarden(p);
     if(recipe?.profession==="cooking"&&!canCraft(p,recipe,garden))throw Error("economy_cooking_station_required");
     if(!atBaseWorkshop(p)&&!canCraft(p,recipe,garden))throw Error(atFenWorkshop(p)?"economy_fen_masterwork_locked":"economy_merchant_out_of_range");
    }
    if(msg.action==="salvage"){
     // Salvage happens at a workshop, mirroring craft location rules;
     // unknown/material/provision ids fall through to the repository's
     // economy_invalid_item.
     const recipe=typeof msg.item_id==="string"&&Object.hasOwn(recipes,msg.item_id)?recipes[msg.item_id]:null;
     if(recipe&&recipe.profession!=="cooking"&&!canCraft(p,recipe))throw Error(atFenWorkshop(p)?"economy_fen_masterwork_locked":"economy_merchant_out_of_range");
    }
    const id=identity(p),result=await economy.mutate(id,msg.action,msg,msg.request_id)||{};
    await refresh(ws,p,id,result.duplicate?[]:result.learned_recipes||[]);send(ws,{type:"economy_notice",notice:"Transaction recorded."});return true;
   }
   if(msg.type.startsWith("commission_")){
    let cm=commissionOf(p);
    if(msg.type==="commission_open"){
     if(cm||member(p))throw Error("economy_trade_busy");
     if(!atBaseWorkshop(p))throw Error("economy_merchant_out_of_range");
     const other=[...everyone].find(([s2,q])=>q!==p&&q.id===msg.target_id&&usable(q)&&q.inst===p.inst&&near(p,q)&&atBaseWorkshop(q));
     // One generic refusal for unknown / busy / muted / blocked / hidden,
     // exactly like trade_open: probing reveals nothing, target unnotified.
     if(!other||member(other[1])||commissionOf(other[1])||other[1].accountId===p.accountId||filtered(p,other[1]))throw Error("economy_commission_unavailable");
     if((commissionDeclines.get(pairKey(p.accountId,other[1].accountId))||0)>clock())throw Error("economy_commission_cooldown");
     if(repository.social&&await repository.social.ready()&&(await repository.social.blockedAccounts(p.accountId)).has(other[1].accountId))throw Error("economy_commission_unavailable");
     if(commissionOf(p)||commissionOf(other[1])||member(p)||member(other[1])||everyone.get(ws)!==p||everyone.get(other[0])!==other[1]||!usable(p)||!usable(other[1])||p.inst!==other[1].inst||!near(p,other[1])||!atBaseWorkshop(p)||!atBaseWorkshop(other[1])||filtered(p,other[1]))throw Error("economy_commission_unavailable");
     const make=(ws2,p2)=>({ws:ws2,p:p2,identity:identity(p2),confirmed:false});
     cm={id:randomUUID(),members:[make(ws,p),make(...other)],phase:"invite",revision:0,terms:null,expires:clock()+TTL};
     commissions.set(cm.id,cm);for(const x of cm.members)commissionByPeer.set(x.p.id,cm.id);broadcastCommission(cm);return true;
    }
    if(!cm||msg.commission_id!==cm.id||!currentCommission(cm))throw Error("economy_commission_unavailable");
    if(cm.phase==="settling")throw Error("economy_trade_busy");
    if(msg.type==="commission_cancel"){
     if(cm.phase==="invite"&&cm.members[1].p===p)commissionDeclines.set(pairKey(cm.members[0].identity.accountId,cm.members[1].identity.accountId),clock()+TRADE_DECLINE_COOLDOWN_MS);
     closeCommission(cm,"Commission cancelled.");return true}
    if(msg.type==="commission_accept"){
     if(cm.phase!=="invite"||cm.members[1].p!==p)throw Error("economy_commission_unavailable");
     if(filtered(cm.members[0].p,cm.members[1].p)){closeCommission(cm,"Commission cancelled.");throw Error("economy_commission_unavailable")}
     cm.phase="terms";cm.revision++;broadcastCommission(cm);return true;
    }
    if(cm.phase!=="terms"||msg.revision!==cm.revision)throw Error("economy_commission_stale");
    const x=cm.members.find(y=>y.p===p);
    if(msg.type==="commission_terms"){
     if(cm.members[0].p!==p)throw Error("economy_commission_unavailable");
     const quote=economy.commissionQuote(msg.item_id,msg.quantity,msg.fee);
     if(!quote)throw Error("economy_invalid_commission");
     cm.terms={item_id:quote.item_id,quantity:quote.quantity,fee:quote.fee};cm.revision++;
     for(const y of cm.members)y.confirmed=false;broadcastCommission(cm);return true;
    }
    if(!cm.terms)throw Error("economy_invalid_commission");
    x.confirmed=true;
    if(!cm.members.every(y=>y.confirmed)){broadcastCommission(cm);return true}
    cm.phase="settling";broadcastCommission(cm);
    const [req,craft]=cm.members;
    let settled;try{settled=await economy.settleCommission(req.identity,craft.identity,cm.terms,cm.id)}
    catch(e){closeCommission(cm,"Commission rejected: "+(String(e.message).startsWith("economy_")?e.message:"storage unavailable"));return true}
    closeCommission(cm,"Commission completed atomically.");
    await Promise.allSettled(cm.members.map(y=>refresh(y.ws,y.p,y.identity,settled.duplicate?[]:settled.learned_recipes?.[y.identity.characterId]||[])));return true;
   }
   let t=member(p);
   if(msg.type==="trade_open"){
    if(t||commissionOf(p))throw Error("economy_trade_busy");
    const other=[...everyone].find(([s,q])=>q!==p&&q.id===msg.target_id&&usable(q)&&q.inst===p.inst&&near(p,q));
    // One generic refusal for unknown / busy / muted / blocked / hidden:
    // probing reveals nothing and the target is never notified.
    if(!other||member(other[1])||other[1].accountId===p.accountId||filtered(p,other[1]))throw Error("economy_trade_unavailable");
    // A declined invite rests the pair (either direction) so decline
    // cannot be answered with a fresh invite every few seconds.
    if((declineCooldowns.get(pairKey(p.accountId,other[1].accountId))||0)>clock())throw Error("economy_trade_cooldown");
    if(repository.social&&await repository.social.ready()&&(await repository.social.blockedAccounts(p.accountId)).has(other[1].accountId))throw Error("economy_trade_unavailable");
    if(member(p)||member(other[1])||everyone.get(ws)!==p||everyone.get(other[0])!==other[1]||!usable(p)||!usable(other[1])||p.inst!==other[1].inst||!near(p,other[1])||filtered(p,other[1]))throw Error("economy_trade_unavailable");
    const make=(ws,p)=>({ws,p,identity:identity(p),offer:{coins:0,items:{}},confirmed:false});
    t={id:randomUUID(),members:[make(ws,p),make(...other)],phase:"invite",revision:0,expires:clock()+TTL};
    trades.set(t.id,t);for(const x of t.members)byPeer.set(x.p.id,t.id);broadcast(t);return true;
   }
   if(!t||msg.trade_id!==t.id||!current(t))throw Error("economy_trade_unavailable");
   if(t.phase==="settling")throw Error("economy_trade_busy");
   if(msg.type==="trade_cancel"){
    // Recipient cancelling a pending invite is a decline: rest the pair.
    // The inviter withdrawing, or either side cancelling after accept,
    // carries no cooldown.
    if(t.phase==="invite"&&t.members[1].p===p)declineCooldowns.set(pairKey(t.members[0].identity.accountId,t.members[1].identity.accountId),clock()+TRADE_DECLINE_COOLDOWN_MS);
    close(t,"Trade cancelled.");return true}
   if(msg.type==="trade_accept"){
    if(t.phase!=="invite"||t.members[1].p!==p)throw Error("economy_trade_unavailable");
    // Re-validate privacy at accept: either side may have muted, blocked
    // or hidden presence since the invite landed.
    if(filtered(t.members[0].p,t.members[1].p)){close(t,"Trade cancelled.");throw Error("economy_trade_unavailable")}
    t.phase="offer";t.revision++;broadcast(t);return true;
   }
   if(t.phase!=="offer"||msg.revision!==t.revision)throw Error("economy_trade_stale");
   const x=t.members.find(x=>x.p===p);
   if(msg.type==="trade_offer"){
    x.offer=economy.validateOffer(msg.offer);t.revision++;for(const y of t.members)y.confirmed=false;broadcast(t);return true;
   }
   x.confirmed=true;
   if(!t.members.every(y=>y.confirmed)){broadcast(t);return true}
   t.phase="settling";broadcast(t);
   const [a,b]=t.members;
   let settled;try{settled=await economy.settle(a.identity,b.identity,a.offer,b.offer,t.id)}
   catch(e){close(t,"Trade rejected: "+(String(e.message).startsWith("economy_")?e.message:"storage unavailable"));return true}
   close(t,"Trade completed atomically.");
   await Promise.allSettled(t.members.map(y=>refresh(y.ws,y.p,y.identity,settled.duplicate?[]:settled.learned_recipes?.[y.identity.characterId]||[])));return true;
  }catch(e){error(ws,String(e.message).startsWith("economy_")?e.message:"economy_storage_unavailable")}
  finally{p.economyBusy=false}
  return true;
 }
 return {handle,update,disconnect,snapshot};
}
module.exports={createEconomyController,TRADE_DECLINE_COOLDOWN_MS};
