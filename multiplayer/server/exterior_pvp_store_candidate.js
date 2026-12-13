"use strict";
// Private SQLite prototype. Admission is explicitly server-only, never a public packet.
const {DatabaseSync}=require("node:sqlite");
const {PROTOCOL,IDS,allowed,clear,decide,configs,advance}=require("./exterior_pvp_candidate");
const token=x=>typeof x==="string"&&/^[A-Za-z0-9_#-]{1,80}$/.test(x);
const deny=code=>({ok:false,code});
class ExteriorStore{
 constructor(file,{clock=Date.now}={}){
  this.clock=clock;this.db=new DatabaseSync(file);
  this.db.exec("PRAGMA foreign_keys=ON; PRAGMA busy_timeout=2000; CREATE TABLE IF NOT EXISTS exterior_state (character TEXT PRIMARY KEY,account TEXT NOT NULL,revision INTEGER NOT NULL,state TEXT NOT NULL); CREATE TABLE IF NOT EXISTS exterior_receipts(character TEXT NOT NULL REFERENCES exterior_state(character),request TEXT NOT NULL,fingerprint TEXT NOT NULL,result TEXT NOT NULL,PRIMARY KEY(character,request));");
 }
 close(){this.db.close()}
 // Trusted admission only: caller must validate earned campaign progression separately.
 admit(s){
  if(!token(s.accountId)||!token(s.characterId)||!token(s.instanceId)||s.authenticated!==true||s.protocol!==PROTOCOL||s.revision!==0||!allowed(s,s.region)||!clear(s.region,s.position)||s.alive!==true||s.inCombat!==false||!Number.isFinite(s.expiresAt)||s.expiresAt<=this.clock())return false;
  try{this.db.prepare("INSERT INTO exterior_state VALUES(?,?,?,?)").run(s.characterId,s.accountId,0,JSON.stringify(s));return true}catch{return false}
 }
 read(session){
  if(session?.authenticated!==true||session.protocol!==PROTOCOL||!token(session.accountId)||!token(session.characterId)||!token(session.instanceId))return null;
  const row=this.db.prepare("SELECT state FROM exterior_state WHERE character=? AND account=?").get(session.characterId,session.accountId);
  if(!row)return null;const s=JSON.parse(row.state);
  return s.instanceId===session.instanceId&&s.expiresAt>this.clock()?s:null;
 }
 // Update only from the trusted resolver; never dispatch this as a client action.
 // Permission changes do not overwrite movement or extend the original lease.
 syncGrant(session,grant){
  if(!grant||grant.authenticated!==true||grant.protocol!==PROTOCOL||grant.accountId!==session.accountId||grant.characterId!==session.characterId||grant.instanceId!==session.instanceId||!Number.isFinite(grant.expiresAt)||grant.expiresAt<=this.clock()||grant.alive!==true||grant.inCombat!==false)return null;
  try{
   this.db.exec("BEGIN IMMEDIATE");const s=this.read(session);
   if(!s||!allowed(grant,s.region)){this.db.exec("ROLLBACK");return null}
   const next={...s,campaignComplete:true,briarwoodSurveyComplete:grant.briarwoodSurveyComplete===true};
   if(next.briarwoodSurveyComplete!==s.briarwoodSurveyComplete){
    if(s.revision>=Number.MAX_SAFE_INTEGER){this.db.exec("ROLLBACK");return null}
    next.revision++;
    const u=this.db.prepare("UPDATE exterior_state SET revision=?,state=? WHERE character=? AND revision=?").run(next.revision,JSON.stringify(next),s.characterId,s.revision);
    if(u.changes!==1){this.db.exec("ROLLBACK");return null}
   }
   this.db.exec("COMMIT");return next;
  }catch{try{this.db.exec("ROLLBACK")}catch{}return null}
 }
 // Elapsed time comes from the trusted server tick, never the packet.
 step(session,req,elapsedMs){
  if(!req||Object.keys(req).length!==5||!["type","revision","seq","dx","dz"].every(k=>Object.hasOwn(req,k))||req.type!=="exterior_input"||!Number.isSafeInteger(req.revision)||!Number.isSafeInteger(req.seq)||req.seq<0||!Number.isFinite(req.dx)||!Number.isFinite(req.dz)||Math.abs(req.dx)>1||Math.abs(req.dz)>1||!Number.isFinite(elapsedMs)||elapsedMs<=0||elapsedMs>200)return deny("invalid_input");
  try{
   this.db.exec("BEGIN IMMEDIATE");const s=this.read(session);
   if(!s){this.db.exec("ROLLBACK");return deny("unauthorized")}
   if(s.revision!==req.revision||req.seq<=(s.lastSeq??-1)||s.revision>=Number.MAX_SAFE_INTEGER){this.db.exec("ROLLBACK");return deny("stale_revision")}
   if(!allowed(s,s.region)||!s.alive||s.inCombat||!clear(s.region,s.position)){this.db.exec("ROLLBACK");return deny("unavailable")}
   const now=Math.max(1,this.clock()),p={mode:"input_v1",joined:true,x:s.position.x,z:s.position.z,dx:req.dx,dz:req.dz,lastIntentAt:now};
   advance(p,elapsedMs,now,configs[s.region]);
   if(!clear(s.region,p)){this.db.exec("ROLLBACK");return deny("blocked_geometry")}
   const next={...s,position:{x:p.x,z:p.z},revision:s.revision+1,lastSeq:req.seq};
   const update=this.db.prepare("UPDATE exterior_state SET revision=?,state=? WHERE character=? AND revision=?").run(next.revision,JSON.stringify(next),s.characterId,s.revision);
   if(update.changes!==1){this.db.exec("ROLLBACK");return deny("stale_revision")}
   this.db.exec("COMMIT");return {ok:true,region:next.region,position:next.position,revision:next.revision,instanceId:next.instanceId,characterId:next.characterId};
  }catch{try{this.db.exec("ROLLBACK")}catch{}return deny("storage_unavailable")}
 }
 travel(session,req){
  if(!req||Object.keys(req).length!==4||!["type","requestId","target","revision"].every(k=>Object.hasOwn(req,k))||req.type!=="exterior_travel"||!token(req.requestId)||!token(req.target)||!Number.isSafeInteger(req.revision))return deny("invalid_request");
  const fp=JSON.stringify([session?.instanceId,req.target,req.revision]);
  try{
   this.db.exec("BEGIN IMMEDIATE");const s=this.read(session);
   if(!s){this.db.exec("ROLLBACK");return deny("unauthorized")}
   const prior=this.db.prepare("SELECT fingerprint,result FROM exterior_receipts WHERE character=? AND request=?").get(s.characterId,req.requestId);
   if(prior){
    this.db.exec("COMMIT");const result=JSON.parse(prior.result);
    if(prior.fingerprint!==fp)return deny("request_conflict");
    return s.revision===result.revision?{...result,replayed:true}:deny("stale_revision");
   }
   const result=decide(s,{type:req.type,target:req.target,revision:req.revision});
   if(!result.ok){this.db.exec("ROLLBACK");return result}
   const next={...s,...result};
   const update=this.db.prepare("UPDATE exterior_state SET revision=?,state=? WHERE character=? AND revision=?").run(next.revision,JSON.stringify(next),s.characterId,s.revision);
   if(update.changes!==1){this.db.exec("ROLLBACK");return deny("stale_revision")}
   this.db.prepare("INSERT INTO exterior_receipts VALUES(?,?,?,?)").run(s.characterId,req.requestId,fp,JSON.stringify(result));
   this.db.prepare("DELETE FROM exterior_receipts WHERE character=? AND request NOT IN (SELECT request FROM exterior_receipts WHERE character=? ORDER BY rowid DESC LIMIT 32)").run(s.characterId,s.characterId);
   this.db.exec("COMMIT");return result;
  }catch{try{this.db.exec("ROLLBACK")}catch{}return deny("storage_unavailable")}
 }
}
module.exports={ExteriorStore};
