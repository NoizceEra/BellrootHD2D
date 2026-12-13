"use strict";
// Fail closed when deployment flags precede the required database migration.
async function pvpFeatures({enabled,competitive,durableRanked,guild,tournaments,repository}){
 if(!enabled)return [];
 try{if(!await repository?.social?.ready?.())return []}catch{return []}
 const features=["practice_duels_v1"];
 if(!competitive)return features;
 if(durableRanked){
  try{if(!await repository?.pvp?.ready?.())return features}catch{return features}
 }
 features.push("pvp_queue_v1");
 if(durableRanked)features.push("pvp_ranked_season_v1");
 if(guild&&typeof repository?.social?.pvpGuildFor==="function")features.push("pvp_guild_v1");
 if(tournaments)features.push("pvp_tournament_v1");
 return features;
}
function permits(features,msg){
 if(!features?.includes("practice_duels_v1"))return false;
 if(msg.type==="duel_queue_join"||msg.type==="duel_ladder"){
  if(!features.includes("pvp_queue_v1"))return false;
  if(msg.mode==="guild2")return features.includes("pvp_guild_v1");
  if(msg.mode==="tournament4")return features.includes("pvp_tournament_v1");
 }
 return true;
}
module.exports={pvpFeatures,permits};
