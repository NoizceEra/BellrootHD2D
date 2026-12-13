"use strict";
// Private candidate transport. Inject explicitly into an isolated world_presence
// fixture; never registered by index.js or a production environment variable.
// Mainland movement and rewards remain separate; this sidecar does not move avatars.
const {PROTOCOL}=require("./underroot_travel_candidate");
const {normalizeIntent}=require("./world_movement");
const {performance}=require("node:perf_hooks");
const {createExpeditionPresence}=require("./underroot_expedition_presence");
const {createEncounterPresence}=require("./underroot_encounters_candidate");
const deny=code=>({ok:false,code});
const exact=(x,keys)=>x&&typeof x==="object"&&!Array.isArray(x)&&Object.keys(x).length===keys.length&&keys.every(k=>Object.hasOwn(x,k));
const token=x=>typeof x==="string"&&/^[A-Za-z0-9_-]{1,64}$/.test(x);
const revision=x=>Number.isSafeInteger(x)&&x>=0;
function createUnderrootCandidateAdapter(db,{exchange=false,economy=false,companions=false,vault=false,transcription=false}={}){
 if(typeof db?.query!=="function")throw Error("database query adapter required");
 async function one(sql,args){
  const rows=(await db.query(sql,args)).rows;
  if(rows.length!==1||typeof rows[0]?.result?.ok!=="boolean")throw Error("invalid database response");
  return rows[0].result;
 }
 return Object.freeze({
  ...(vault&&transcription?{transcribe:(account,character,instance,req)=>one("SELECT exterior_qa.transcribe($1,$2,$3,$4,$5) AS result",[account,character,instance,req.revision,req.choice])}:{}),
  ...(exchange?{exchange:(account,character,instance,req)=>one("SELECT travel_qa.exchange($1,$2,$3,$4,$5,$6) AS result",[account,character,instance,req.revision,req.requestId,req.offer])}:{}),
  ...(vault?{vault:(account,character,instance,req)=>one("SELECT travel_qa.vault_action($1,$2,$3,$4,$5,$6,$7) AS result",[account,character,instance,req.revision,req.requestId,req.operation,req.target])}:{}),
  ...(companions?{companion:(account,character,instance,req)=>one("SELECT travel_qa.companion_action($1,$2,$3,$4,$5,$6,$7) AS result",[account,character,instance,req.revision,req.requestId,req.operation,req.target])}:{}),
  ...(economy?{economy:(account,character,instance,req)=>one("SELECT travel_qa.economy_action($1,$2,$3,$4,$5,$6,$7) AS result",[account,character,instance,req.revision,req.requestId,req.action,req.target])}:{}),
  snapshot:(account,character)=>one("SELECT travel_qa.snapshot($1,$2) AS result",[account,character]),
  travel:(account,character,instance,request)=>one(vault?"SELECT travel_qa.vault_travel($1,$2,$3,$4,$5::jsonb) AS result":"SELECT travel_qa.travel($1,$2,$3,$4,$5::jsonb) AS result",[account,character,instance,PROTOCOL,JSON.stringify(request)]),
  step:(account,character,instance,rev,dx,dz,ms)=>one(vault?"SELECT travel_qa.vault_step($1,$2,$3,$4,$5,$6,$7) AS result":"SELECT travel_qa.step($1,$2,$3,$4,$5,$6,$7) AS result",[account,character,instance,rev,dx,dz,ms])
 });
}
function createUnderrootCandidateController(adapter,{clock=()=>performance.now(),now=()=>Date.now(),encounters=false}={}){
 const state=new WeakMap(),inflight=new Set();
 const presence=createExpeditionPresence({now});
 const encounterPresence=encounters?createEncounterPresence({clock}):null;
 const publish=(peer,snap,current,send)=>{presence.commit(peer,snap,current,send);if(snap?.ok)encounterPresence?.commit(peer,snap,current,send)};
 async function handle(peer,msg,isCurrent,send=()=>{}){
  if(!peer.accountId||!peer.characterId||!peer.underrootCandidate||!Number.isFinite(peer.underrootAuthExpiry)||peer.underrootAuthExpiry*1000<=now())return deny("unauthorized");
  if(peer.pendingCharacter||peer.pendingSave||peer.worldRequests||peer.homePhase||peer.economyBusy||peer.partyId||peer.inst.dungeons.locked(peer)||peer.underrootBusy)return deny("busy");
  const account=peer.accountId,character=peer.characterId,epoch=peer.selectionEpoch;
  const current=()=>isCurrent()&&peer.accountId===account&&peer.characterId===character&&peer.selectionEpoch===epoch&&peer.underrootAuthExpiry*1000>now();
  // A replacement socket must not observe a snapshot while its predecessor
  // is still committing. This is process-local fencing, not a distributed lease.
  if(inflight.has(character))return deny("busy");
  const type=msg.type;
  if(type==="underroot_snapshot"){
   if(!exact(msg,["type","protocol"])||msg.protocol!==PROTOCOL)return deny("invalid_request");
  }else if(type==="underroot_travel"){
   if(!exact(msg,["type","target","revision","requestId"])||!token(msg.target)||!token(msg.requestId)||!revision(msg.revision))return deny("invalid_request");
  }else if(type==="underroot_exchange"){
   if(!peer.underrootExclusive||typeof adapter.exchange!=="function")return deny("unauthorized");
   if(!exact(msg,["type","revision","requestId","offer"])||!revision(msg.revision)||!token(msg.requestId)||!["resin","fibre"].includes(msg.offer))return deny("invalid_request");
  }else if(type==="underroot_economy"){
   if(!peer.underrootExclusive||typeof adapter.economy!=="function")return deny("unauthorized");
   if(!exact(msg,["type","revision","requestId","action","target"])||!revision(msg.revision)||!token(msg.requestId)||!["visit","craft","equip","unequip"].includes(msg.action)||typeof msg.target!=="string"||!/^[a-z_]{1,64}$/.test(msg.target))return deny("invalid_request");
  }else if(type==="underroot_vault"){
   if(!peer.underrootExclusive||typeof adapter.vault!=="function")return deny("unauthorized");
   if(!exact(msg,["type","revision","requestId","operation","target"])||!revision(msg.revision)||!token(msg.requestId)||!["state","consent","strike","claim"].includes(msg.operation)||typeof msg.target!=="string"||!(/^[a-z_]{0,64}$/).test(msg.target))return deny("invalid_request");
   if(msg.operation==="strike"?!["vault_listener","vault_relay","vault_custodian"].includes(msg.target):msg.target!=="")return deny("invalid_request");
  }else if(type==="underroot_companion"){
   if(!peer.underrootExclusive||typeof adapter.companion!=="function")return deny("unauthorized");
   if(!exact(msg,["type","revision","requestId","operation","target"])||!revision(msg.revision)||!token(msg.requestId)||!["state","observe","befriend"].includes(msg.operation)||typeof msg.target!=="string"||!(/^[a-z_:]{0,64}$/).test(msg.target))return deny("invalid_request");
  }else if(type==="underroot_transcribe"){
   if(!peer.underrootExclusive||typeof adapter.transcribe!=="function"||typeof adapter.vault!=="function")return deny("unauthorized");
   if(!exact(msg,["type","revision","choice"])||!revision(msg.revision)||!["preserve","share"].includes(msg.choice))return deny("invalid_request");
  }else if(type==="underroot_attack"){
   if(!peer.underrootExclusive||!encounterPresence)return deny("unauthorized");
   if(!exact(msg,["type","revision","seq","target"])||!revision(msg.revision)||!revision(msg.seq)||!token(msg.target))return deny("invalid_request");
  }else if(type==="underroot_input"){
   if(!exact(msg,["type","revision","seq","dx","dz"])||!revision(msg.revision)||!normalizeIntent(msg))return deny("invalid_input");
  }else return deny("invalid_request");
  peer.underrootBusy=true;inflight.add(character);
  try{
   const snap=await adapter.snapshot(account,character);
   if(!current())return null;
   if(!snap.ok){presence.forget(peer);encounterPresence?.forget(peer);return snap;}
   if(type==="underroot_snapshot"){
    if(state.get(peer)?.epoch!==epoch)state.set(peer,{epoch,seq:-1,at:clock()});
    publish(peer,snap,current,send);
    return snap;
   }
   // Only the private encounter opt-in uses session-owned health. Downed
   // characters may request snapshots but cannot mutate movement or economy.
   if(encounterPresence&&encounterPresence.readVitals(peer,snap.instanceId).downed)return deny("encounter_downed");
   const old=state.get(peer);
   if(!old||old.epoch!==epoch)return deny("snapshot_required");
   if(type==="underroot_transcribe"){
    if(msg.revision!==snap.revision)return deny("stale_revision");
    const out=await adapter.transcribe(account,character,snap.instanceId,msg);
    if(!current())return null;
    return out;
   }
   if(type==="underroot_vault"){
    const out=await adapter.vault(account,character,snap.instanceId,msg);
    if(!current())return null;
    if(out.ok){old.at=clock();publish(peer,out,current,send)}
    return out;
   }
   if(type==="underroot_companion"){
    const out=await adapter.companion(account,character,snap.instanceId,msg);
    if(!current())return null;
    if(out.ok){old.at=clock();publish(peer,out,current,send)}
    return out;
   }
   if(type==="underroot_attack"){
    if(msg.revision!==snap.revision)return deny("stale_revision");
    if(msg.seq<=old.seq)return deny("stale_input");
    old.seq=msg.seq;
    return encounterPresence.attack(peer,snap,msg.target);
   }
   if(type==="underroot_travel"||type==="underroot_exchange"||type==="underroot_economy"){
    const out=await (type==="underroot_travel"?adapter.travel(account,character,snap.instanceId,msg):type==="underroot_exchange"?adapter.exchange(account,character,snap.instanceId,msg):adapter.economy(account,character,snap.instanceId,msg));
    if(!current())return null;
    old.at=clock();
    publish(peer,out,current,send);
    return out;
   }
   if(msg.seq<=old.seq)return deny("stale_input");
   const elapsed=Math.floor(clock()-old.at);
   if(elapsed<50)return deny("input_rate");
   old.seq=msg.seq;old.at=clock();
   const out=await adapter.step(account,character,snap.instanceId,msg.revision,msg.dx,msg.dz,Math.min(elapsed,200));
   if(!current())return null;
   publish(peer,out,current,send);
   return out;
  }catch{return current()?deny("storage_unavailable"):null}
  finally{peer.underrootBusy=false;inflight.delete(character)}
 }
 return Object.freeze({handle,vaultEnabled:typeof adapter.vault==="function",transcriptionEnabled:typeof adapter.vault==="function"&&typeof adapter.transcribe==="function",companionsEnabled:typeof adapter.companion==="function",encountersEnabled:Boolean(encounterPresence),exchangeEnabled:typeof adapter.exchange==="function",economyEnabled:typeof adapter.economy==="function",forget:peer=>{presence.forget(peer);encounterPresence?.forget(peer)},tick:()=>{presence.tick();encounterPresence?.tick()}});
}
module.exports={createUnderrootCandidateAdapter,createUnderrootCandidateController};
