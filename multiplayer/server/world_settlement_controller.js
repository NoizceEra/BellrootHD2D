"use strict";
const {MAP,ANCHOR}=require("./world_settlement_repository");
function createSettlementController({repository,everyone,send,clock=Date.now}){
 const settlement=repository?.settlement;
 const visible=p=>p?.joined&&p.settlementEnabled&&p.inst?.map===MAP&&!p.homePhase&&!p.inst.dungeons.locked(p);
 const usable=p=>visible(p)&&p.accountId&&p.characterId&&p.economyEnabled&&p.mode==="input_v1"&&!p.pendingCharacter&&p.progressionCharacterId===p.characterId&&(p.progressionEpoch??0)===(p.selectionEpoch||0);
 const id=p=>({accountId:p.accountId,characterId:p.characterId});
 const near=p=>Number.isFinite(p.x)&&Number.isFinite(p.z)&&Math.hypot(p.x-ANCHOR.x,p.z-ANCHOR.z)<=4;
 const current=(ws,p,epoch,character)=>everyone.get(ws)===p&&visible(p)&&(p.selectionEpoch||0)===epoch&&p.characterId===character;
 const error=(ws,code,request_id)=>send(ws,{type:"settlement_error",code,...(typeof request_id==="string"&&request_id.length<=36?{request_id}:{})});
 const publish=(state)=>{for(const [ws,p]of everyone)if(visible(p)&&state.revision>=(p.settlementRevision??-1)&&(state.revision>(p.settlementRevision??-1)||Number(state.season?.start_ms)>(p.settlementSeason??-Infinity))){p.settlementRevision=state.revision;p.settlementSeason=Number(state.season?.start_ms);send(ws,{type:"settlement_state",...state})}};
 let refreshing=null,lastRefresh=-Infinity;
 function update(){
  if(!settlement||refreshing||clock()-lastRefresh<3000||![...everyone.values()].some(visible))return;
  lastRefresh=clock();
  refreshing=settlement.snapshot().then(s=>publish(s.state)).catch(()=>{}).finally(()=>{refreshing=null});
 }
 async function handle(ws,p,msg){
  if(!["settlement_get","settlement_contribute"].includes(msg.type))return false;
  if(!settlement||!visible(p)){error(ws,"settlement_unavailable",msg.request_id);return true}
  if(p.settlementBusy||clock()-(p.lastSettlement??-Infinity)<750){error(ws,"settlement_cooldown",msg.request_id);return true}
  const mutation=msg.type==="settlement_contribute";
  if(mutation&&(!usable(p)||!near(p)||p.economyBusy)){error(ws,!usable(p)?"settlement_account_required":!near(p)?"settlement_out_of_range":"settlement_cooldown",msg.request_id);return true}
  p.settlementBusy=true;p.lastSettlement=clock();
  if(mutation)p.economyBusy=true;
  const actor=id(p),epoch=p.selectionEpoch||0,character=p.characterId;
  try{
   const result=mutation?await settlement.contribute(actor,msg):await settlement.snapshot(usable(p)?actor:null);
   publish(result.state);
   if(current(ws,p,epoch,character)){
    // Always return current state on explicit refresh, even if revision unchanged.
    if(result.state.revision>=(p.settlementRevision??-1))send(ws,{type:"settlement_state",...result.state});
    if(result.personal&&result.state.revision>=(p.settlementRevision??-1))send(ws,{type:"settlement_personal",revision:result.state.revision,...result.personal,can_contribute:usable(p)&&near(p)});
    if(mutation){
     send(ws,{type:"settlement_result",request_id:msg.request_id,accepted:result.accepted,duplicate:result.duplicate});
     // Refresh authoritative progression, never mutate local solo bag.
     await p.inst.progression.onCharacterSelected(ws,p);
    }
   }
  }catch(e){if(current(ws,p,epoch,character))error(ws,String(e.message).startsWith("settlement_")?e.message:"settlement_storage_unavailable",msg.request_id)}
  finally{p.settlementBusy=false;if(mutation)p.economyBusy=false}
  return true;
 }
 return {handle,update};
}
module.exports={createSettlementController};
