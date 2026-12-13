"use strict";
// Server-only seasonal ratings; no gameplay currency, inventory or save changes.
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const SEASON=/^[0-9]{4}-Q[1-4]$/;
const PAIR_LIMIT=3;
function seasonFor(ms=Date.now()){
 const d=new Date(ms);
 if(!Number.isFinite(d.getTime()))throw Error("pvp_invalid_time");
 return d.getUTCFullYear()+"-Q"+(Math.floor(d.getUTCMonth()/3)+1);
}
function createPvpRepository(pool,tx){
 const identity=p=>{if(!UUID.test(p?.accountId||"")||!UUID.test(p?.characterId||""))throw Error("pvp_identity")};
 const seasonCheck=s=>{if(typeof s!=="string"||!SEASON.test(s))throw Error("pvp_season")};
 async function owner(c,p){
  identity(p);
  const a=(await c.query("SELECT character_id,handle FROM player_characters WHERE account_id=$1 AND character_id=$2",[p.accountId,p.characterId])).rows[0];
  const b=(await c.query("SELECT status FROM player_accounts WHERE account_id=$1",[p.accountId])).rows[0];
  if(!a||b?.status!=="active")throw Error("pvp_identity");
  return a;
 }
 async function ready(){
  try{await pool.query("SELECT 1 FROM pvp_season_ratings LIMIT 0");await pool.query("SELECT 1 FROM pvp_ranked_receipts LIMIT 0");return true}catch{return false}
 }
 const defaultRow=()=>({rating:1000,wins:0,losses:0});
 async function row(c,season,character){
  const r=(await c.query("SELECT rating,wins,losses FROM pvp_season_ratings WHERE season=$1 AND character_id=$2",[season,character])).rows[0];
  return r?{rating:Number(r.rating),wins:Number(r.wins),losses:Number(r.losses)}:defaultRow();
 }
 async function put(c,season,character,r){
  await c.query("INSERT INTO pvp_season_ratings(season,character_id,rating,wins,losses) VALUES($1,$2,$3,$4,$5) ON CONFLICT(season,character_id) DO UPDATE SET rating=EXCLUDED.rating,wins=EXCLUDED.wins,losses=EXCLUDED.losses,updated_at=now()",[season,character,r.rating,r.wins,r.losses]);
 }
 async function record({matchId,season,winner,loser,endedAt}){
  identity(winner);identity(loser);seasonCheck(season);
  if(!UUID.test(matchId||"")||winner.accountId===loser.accountId||winner.characterId===loser.characterId||!Number.isFinite(endedAt))throw Error("pvp_result");
  const day=new Date(endedAt).toISOString().slice(0,10),pair=[winner.accountId,loser.accountId].sort();
  return tx(async c=>{
   await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-pvp-ranked-v1"]);
   await owner(c,winner);await owner(c,loser);
   const prior=(await c.query("SELECT season,winner_character_id,loser_character_id,rated FROM pvp_ranked_receipts WHERE match_id=$1",[matchId])).rows[0];
   if(prior){
    if(prior.season!==season||prior.winner_character_id!==winner.characterId||prior.loser_character_id!==loser.characterId)throw Error("pvp_receipt_conflict");
    return {duplicate:true,rated:prior.rated,reason:prior.rated?"stored":"pair_limit"};
   }
   const count=Number((await c.query("SELECT count(*) AS total FROM pvp_ranked_receipts WHERE pair_a=$1 AND pair_b=$2 AND match_day=$3 AND rated=true",[pair[0],pair[1],day])).rows[0].total);
   const rated=count<PAIR_LIMIT;
   await c.query("INSERT INTO pvp_ranked_receipts(match_id,season,winner_character_id,loser_character_id,pair_a,pair_b,match_day,rated) VALUES($1,$2,$3,$4,$5,$6,$7,$8)",[matchId,season,winner.characterId,loser.characterId,pair[0],pair[1],day,rated]);
   if(!rated)return {duplicate:false,rated:false,reason:"pair_limit"};
   const a=await row(c,season,winner.characterId),b=await row(c,season,loser.characterId);
   const delta=Math.round(24*(1-1/(1+10**((b.rating-a.rating)/400))));
   a.rating=Math.min(100000,a.rating+delta);a.wins++;
   b.rating=Math.max(0,b.rating-delta);b.losses++;
   await put(c,season,winner.characterId,a);await put(c,season,loser.characterId,b);
   return {duplicate:false,rated:true,reason:"stored"};
  });
 }
 async function standings(p,season=seasonFor()){
  seasonCheck(season);const me=await owner(pool,p),personal={name:me.handle,...await row(pool,season,p.characterId)};
  const leaders=(await pool.query("SELECT c.handle AS name,r.rating,r.wins,r.losses FROM pvp_season_ratings r JOIN player_characters c ON c.character_id=r.character_id JOIN player_accounts a ON a.account_id=c.account_id WHERE r.season=$1 AND a.status='active' ORDER BY r.rating DESC,r.wins DESC,c.handle ASC LIMIT 20",[season])).rows.map(r=>({name:r.name,rating:Number(r.rating),wins:Number(r.wins),losses:Number(r.losses)}));
  return {season,personal,leaders};
 }
 return {ready,record,standings};
}
module.exports={createPvpRepository,seasonFor,PAIR_LIMIT};
