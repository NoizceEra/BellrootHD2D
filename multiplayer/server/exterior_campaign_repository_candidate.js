"use strict";
// Private PostgreSQL adapter: no admission or position-writing endpoint.
// Proof issuer and authoritative movement host are separate trusted services.
const {advance}=require("./exterior_campaign_progress_candidate");
const {isDeepStrictEqual}=require("node:util");
function createCampaignRepository(pool){
 const select="SELECT p.*,v.proof_id,a.status FROM exterior_qa.progress p JOIN exterior_qa.predecessor v USING(character_id) JOIN public.player_characters c ON c.character_id=p.character_id AND c.account_id=p.account_id JOIN public.player_accounts a ON a.account_id=p.account_id WHERE p.account_id=$1 AND p.character_id=$2 AND p.instance_id=$3 AND NOT v.revoked AND a.status='active'";
 const args=i=>[i.accountId,i.characterId,i.instanceId];
 async function read(i){
  const r=(await pool.query(select,args(i))).rows[0];
  if(!r)return null;
  return {authenticated:true,active:true,accountId:r.account_id,characterId:r.character_id,instanceId:r.instance_id,predecessorVerified:true,proofId:r.proof_id,revision:Number(r.revision),region:r.region,position:{x:r.x,z:r.z},alive:r.alive,inCombat:r.in_combat,story:r.story,records:r.records};
 }
 async function compareAndSet(i,old,next,req){
  if(!old||!next||!i||["accountId","characterId","instanceId"].some(k=>i[k]!==old[k])||typeof old.proofId!=="string")return false;
  const expected=advance(old,req);
  if(!expected.ok||!isDeepStrictEqual(expected,next))return false;
  const r=await pool.query("UPDATE exterior_qa.progress p SET revision=$4,story=$5::jsonb,records=$6::jsonb WHERE p.account_id=$1 AND p.character_id=$2 AND p.instance_id=$3 AND p.revision=$7 AND p.region=$8 AND p.x=$9 AND p.z=$10 AND p.alive AND NOT p.in_combat AND p.story=$11::jsonb AND p.records=$12::jsonb AND EXISTS(SELECT 1 FROM exterior_qa.predecessor v JOIN public.player_characters c ON c.character_id=v.character_id JOIN public.player_accounts a ON a.account_id=c.account_id WHERE v.character_id=p.character_id AND v.proof_id=$13 AND NOT v.revoked AND c.account_id=p.account_id AND a.status='active')", [...args(i),next.revision,JSON.stringify(next.story),JSON.stringify(next.records),old.revision,old.region,old.position.x,old.position.z,JSON.stringify(old.story),JSON.stringify(old.records),old.proofId]);
  return r.rowCount===1;
 }
 return {read,compareAndSet};
}
module.exports={createCampaignRepository};
