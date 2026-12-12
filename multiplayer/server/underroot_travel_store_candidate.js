"use strict";
// Isolated persistence prototype, not a production database or authentication adapter.
const {DatabaseSync}=require("node:sqlite");
const {decide,PROTOCOL}=require("./underroot_travel_candidate");
const deny=code=>({ok:false,code});
const exact=(x,keys)=>x&&typeof x==="object"&&!Array.isArray(x)&&Object.keys(x).length===keys.length&&keys.every(k=>Object.hasOwn(x,k));
const RECEIPT_WINDOW=32;
const token=x=>typeof x==="string"&&/^[A-Za-z0-9_-]{1,64}$/.test(x);
class CandidateTravelStore{
 constructor(file){
  this.db=new DatabaseSync(file);
  this.db.exec("PRAGMA busy_timeout=2000; PRAGMA foreign_keys=ON; CREATE TABLE IF NOT EXISTS characters (id TEXT PRIMARY KEY, revision INTEGER NOT NULL, state TEXT NOT NULL); CREATE TABLE IF NOT EXISTS receipts (character_id TEXT NOT NULL REFERENCES characters(id), request_id TEXT NOT NULL, fingerprint TEXT NOT NULL, result TEXT NOT NULL, PRIMARY KEY(character_id,request_id));");
 }
 close(){this.db.close()}
 // Fixtures only. Never expose this to an untrusted client.
 seed(state){
  if(!token(state.characterId)||!token(state.instanceId)||!Number.isSafeInteger(state.revision)||state.revision<0)throw Error("invalid fixture");
  this.db.prepare("INSERT INTO characters VALUES (?,?,?)").run(state.characterId,state.revision,JSON.stringify(state));
 }
 read(id){
  const row=this.db.prepare("SELECT state FROM characters WHERE id=?").get(id);
  return row?JSON.parse(row.state):null;
 }
 handle(session,request){
  if(!session||session.authenticated!==true||!token(session.characterId)||!token(session.instanceId)||session.protocol!==PROTOCOL)return deny("unauthorized");
  if(!exact(request,["type","target","revision","requestId"])||request.type!=="underroot_travel"||!token(request.requestId)||!token(request.target)||!Number.isSafeInteger(request.revision)||request.revision<0)return deny("invalid_request");
  const id=session.characterId, fingerprint=JSON.stringify([session.instanceId,request.type,request.target,request.revision]);
  let began=false;
  try{
   this.db.exec("BEGIN IMMEDIATE");began=true;
   const state=this.read(id);
   if(!state||state.instanceId!==session.instanceId||state.protocol!==session.protocol){this.db.exec("ROLLBACK");return deny("unauthorized")}
   const prior=this.db.prepare("SELECT fingerprint,result FROM receipts WHERE character_id=? AND request_id=?").get(id,request.requestId);
   if(prior){
    this.db.exec("COMMIT");
    if(prior.fingerprint!==fingerprint)return deny("request_id_conflict");
    const saved=JSON.parse(prior.result);
    // A duplicate may acknowledge only the current committed transition.
    // Never hand an old destination back to a reconnecting client.
    if(saved.revision!==state.revision||saved.region!==state.region||saved.instanceId!==state.instanceId)return deny("stale_revision");
    return {...saved,replayed:true};
   }
   const result=decide(state,{type:request.type,target:request.target,revision:request.revision});
   if(!result.ok){this.db.exec("ROLLBACK");return result}
   const next={...state,region:result.region,position:result.position,revision:result.revision};
   const update=this.db.prepare("UPDATE characters SET revision=?,state=? WHERE id=? AND revision=?").run(next.revision,JSON.stringify(next),id,state.revision);
   if(update.changes!==1){this.db.exec("ROLLBACK");return deny("stale_revision")}
   this.db.prepare("INSERT INTO receipts VALUES (?,?,?,?)").run(id,request.requestId,fingerprint,JSON.stringify(result));
   // Bound retained IDs. A pruned old-revision request still fails CAS.
   this.db.prepare("DELETE FROM receipts WHERE character_id=? AND CAST(json_extract(result,'$.revision') AS INTEGER)<=?").run(id,next.revision-RECEIPT_WINDOW);
   this.db.exec("COMMIT");
   return result;
  }catch(error){
   if(began)try{this.db.exec("ROLLBACK")}catch{}
   return deny("transaction_failed");
  }
 }
}
module.exports={CandidateTravelStore,RECEIPT_WINDOW};
