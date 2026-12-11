"use strict";
// Default-off, character-scoped protocol. No client-controlled actor or money totals.
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const uuid=v=>typeof v==="string"&&UUID.test(v);
const shapes=Object.freeze({
 market_browse:["type","cursor","limit"],
 market_history:["type","limit"],
 market_create:["type","request_id","item_id","quantity","unit_price"],
 market_buy:["type","request_id","listing_id","unit_price"],
 market_cancel:["type","request_id","listing_id"],
 market_claim:["type","request_id","listing_id"]
});
function createMarketplaceController({repository,everyone,send,enabled=false,clock=Date.now}){
 const market=enabled===true?repository?.marketplace:null;
 const ready=async()=>!!market&&await market.ready();
 const usable=p=>!!(p?.joined&&p.marketplaceEnabled&&p.economyEnabled&&uuid(p.accountId)&&uuid(p.characterId)&&p.mode==="input_v1"&&!p.pendingCharacter&&!p.homePhase&&p.inst&&!p.inst.dungeons.locked(p)&&p.progressionCharacterId===p.characterId&&(p.progressionEpoch??0)===(p.selectionEpoch||0));
 const error=(ws,code,id)=>send(ws,{type:"market_error",code,...(uuid(id)?{request_id:id}:{})});
 async function handle(ws,p,msg){
  if(!msg||!Object.hasOwn(shapes,msg.type))return false;
  if(!market||!usable(p)){error(ws,"market_unavailable",msg.request_id);return true}
  if(Object.keys(msg).some(k=>!shapes[msg.type].includes(k))){error(ws,"market_request",msg.request_id);return true}
  const write=!["market_browse","market_history"].includes(msg.type);
  if(write&&!uuid(msg.request_id)){error(ws,"market_request",msg.request_id);return true}
  const now=clock();
  if(p.marketBusy||p.economyBusy||p.companionWrite||now-(p.lastMarket??-Infinity)<750){error(ws,"market_cooldown",msg.request_id);return true}
  const actor={accountId:p.accountId,characterId:p.characterId},epoch=p.selectionEpoch||0;
  const current=()=>everyone.get(ws)===p&&usable(p)&&p.accountId===actor.accountId&&p.characterId===actor.characterId&&(p.selectionEpoch||0)===epoch;
  p.marketBusy=true;p.lastMarket=now;
  if(write)p.economyBusy=true;
  try{
   if(!await ready()||!current()){if(current())error(ws,"market_unavailable",msg.request_id);return true}
   let result;
   switch(msg.type){
    case "market_browse":result=await market.browse({cursor:msg.cursor??null,limit:msg.limit??20});break;
    case "market_history":result=await market.history(actor,msg.limit??20);break;
    case "market_create":result=await market.create(actor,msg.request_id,{item_id:msg.item_id,quantity:msg.quantity,unit_price:msg.unit_price});break;
    case "market_buy":result=await market.buy(actor,msg.request_id,msg.listing_id,msg.unit_price);break;
    case "market_cancel":case "market_claim":result=await market.close(actor,msg.request_id,msg.listing_id,msg.type.slice(7));break;
   }
   if(current()){
    send(ws,{type:"market_result",action:msg.type,...(write?{request_id:msg.request_id}:{}),result});
    if(write)await p.inst.progression.onCharacterSelected(ws,p);
   }
  }catch(e){if(current())error(ws,typeof e.message==="string"&&/^market_[a-z_]+$/.test(e.message)?e.message:"market_storage_unavailable",msg.request_id)}
  finally{p.marketBusy=false;if(write)p.economyBusy=false}
  return true;
 }
 return {ready,handle};
}
module.exports={createMarketplaceController};
