 "use strict";
// Private server adapter, never an admission packet. Uses a trusted resolver.
const {performance}=require("node:perf_hooks");
const {PROTOCOL,allowed,createExteriorAuthority}=require("./exterior_pvp_candidate");
function createExteriorTransport({store,resolve,clock=()=>performance.now(),now=Date.now,matchActive=()=>false}){
 const sessions=new WeakMap(),inflight=new Set(),authority=createExteriorAuthority({now}),instances=new Map(),generations=new WeakMap(),accountLeases=new Map(),characterLeases=new Map();
 function instance(s){
  const key=JSON.stringify([s.region,s.instanceId]);let i=instances.get(key);
  if(!i){if(instances.size>=256)throw Error("instance_capacity");i={map:s.region,key:s.instanceId,refs:0,lookup:key};instances.set(key,i)}
  i.refs++;return i;
 }
 function release(e){if(e&&--e.inst.refs===0)instances.delete(e.inst.lookup)}
 const deny=code=>({ok:false,code});
 function forget(p){
  generations.set(p,(generations.get(p)||0)+1);
  const e=sessions.get(p);
  if(e){release(e);if(accountLeases.get(e.session.accountId)===p)accountLeases.delete(e.session.accountId);if(characterLeases.get(e.session.characterId)===p)characterLeases.delete(e.session.characterId)}
  sessions.delete(p);authority.forget(p)
 }
 function leased(p){const e=sessions.get(p);return !!e&&accountLeases.get(e.session.accountId)===p&&characterLeases.get(e.session.characterId)===p}
 function validGrant(g,account,character,instance,region){
  return !!g&&g.authenticated===true&&g.protocol===PROTOCOL&&g.accountId===account&&g.characterId===character&&g.instanceId===instance&&Number.isFinite(g.expiresAt)&&g.expiresAt>now()&&g.alive===true&&g.inCombat===false&&allowed(g,region);
 }
 function arena(p){const e=sessions.get(p);return leased(p)&&e.grant.expiresAt>now()&&allowed(e.grant,e.inst.map)&&authority.arena(p)}
 async function handle(p,msg,current){
  if(!p?.accountId||!p.characterId||typeof current!=="function"||!current())return deny("unauthorized");
  const account=p.accountId,character=p.characterId,epoch=p.selectionEpoch;
  let generation=generations.get(p)||0;
  const live=()=>current()&&p.accountId===account&&p.characterId===character&&p.selectionEpoch===epoch&&(generations.get(p)||0)===generation;
  if(inflight.has(character))return deny("busy");
  if(!msg||typeof msg.type!=="string")return deny("invalid_request");
  inflight.add(character);
  try{
   if(msg.type==="exterior_snapshot"){
    if(Object.keys(msg).length!==2||msg.protocol!==PROTOCOL)return deny("invalid_request");
    const session=await resolve(account,character);
    if(!live())return null;
    if(!session||session.accountId!==account||session.characterId!==character||session.protocol!==PROTOCOL||session.authenticated!==true){forget(p);return deny("unauthorized")}
    let s=store.read(session);if(!s||!validGrant(session,account,character,s.instanceId,s.region)){forget(p);return deny("unauthorized")}
    for(const owner of [accountLeases.get(account),characterLeases.get(character)]){
     if(owner&&owner!==p){
      const old=sessions.get(owner);
      if(old&&old.current())return deny("already_connected");
      forget(owner);
     }
    }
    const previous=sessions.get(p);
    if(previous&&previous.epoch===epoch&&matchActive(p))return deny("match_active");
    s=store.syncGrant(session,session);if(!s){forget(p);return deny("unauthorized")}
    const inst=instance(s);forget(p);generation=generations.get(p);sessions.set(p,{session,grant:{...session},epoch,at:clock(),inst,current:live});accountLeases.set(account,p);characterLeases.set(character,p);
    return publish(p,s,live);
   }
   const e=sessions.get(p);
   if(!e||e.epoch!==epoch||!leased(p))return deny("snapshot_required");
   const verified=await resolve(account,character);
   if(!live())return null;
   if(!validGrant(verified,account,character,e.session.instanceId,e.inst.map)){forget(p);return deny("unauthorized")}
   e.grant={...verified};
   if(msg.type!=="exterior_travel"&&msg.type!=="exterior_input")return deny("invalid_request");
   const before=store.read(e.session);
   const updated=store.syncGrant(e.session,verified);
   if(!updated){forget(p);return deny("unauthorized")}
   // A changed grant increments the committed revision; return the new snapshot
   // instead of applying a mutation against the client's previous revision.
   if(before&&updated.revision!==before.revision){publish(p,updated,live);return {ok:false,code:"grant_changed",revision:updated.revision,region:updated.region,position:{...updated.position}}}
   if(msg.type==="exterior_travel"){
    if(matchActive(p))return deny("match_active");
    if(!allowed(e.grant,msg.target))return deny("locked_destination");
    const r=store.travel(e.session,msg);if(!r.ok)return r;
    e.at=clock();return publish(p,store.read(e.session),live);
   }
   if(msg.type==="exterior_input"){
    const elapsed=Math.floor(clock()-e.at);if(elapsed<50)return deny("input_rate");
    e.at=clock();const r=store.step(e.session,msg,Math.min(elapsed,200));if(!r.ok)return r;
    return publish(p,store.read(e.session),live);
   }
   return deny("invalid_request");
  }catch{return live()?deny("storage_unavailable"):null}
  finally{inflight.delete(character)}
 }
 function publish(p,s,live){
  if(!s||!live())return deny("unauthorized");
  const e=sessions.get(p);if(!e)return deny("snapshot_required");
  if(e.inst.map!==s.region){const i=instance(s);release(e);e.inst=i}
  // This is an isolated adapter peer, not the mainland world presence peer.
  p.inst=e.inst;p.x=s.position.x;p.z=s.position.z;
  const old=authority.snapshot(p);
  if(!old||s.revision>old.revision){if(!authority.commit(p,s,live))return deny("authority_unavailable")}
  return {ok:true,region:s.region,position:{...s.position},revision:s.revision};
 }
 // Trusted host must call this on revocation or lease refresh; no client route.
 async function revalidate(p,current){
  const e=sessions.get(p);if(!e)return false;
  try{
   const s=await resolve(p.accountId,p.characterId);
   if(sessions.get(p)!==e)return false;
   if(!current()||p.selectionEpoch!==e.epoch||!validGrant(s,p.accountId,p.characterId,e.session.instanceId,e.inst.map)||!store.read(e.session)){forget(p);return false}
   e.grant={...s};
   return true;
  }catch{if(sessions.get(p)===e)forget(p);return false}
 }
 return {handle,forget,revalidate,arena};
}
module.exports={createExteriorTransport};
