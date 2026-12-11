"use strict";
// LW12: public calendar derived from UTC season. No claim or reputation minting.
const {seasonWindow}=require("./world_season_calendar");
const FESTIVALS=Object.freeze({
 Seedwake:Object.freeze({name:"Seedwake Lanterns",focus:"Restoration",faction:"lantern_concord"}),
 Highbough:Object.freeze({name:"Highbough Gathering",focus:"Craft and travel",faction:"windwright_circle"}),
 Harvestsong:Object.freeze({name:"Harvestsong Market",focus:"Craft and trade",faction:"windwright_circle"}),
 Stillwater:Object.freeze({name:"Stillwater Stories",focus:"Heritage",faction:"rootsong_archive"})
});
function festivalAt(now){
 const s=seasonWindow(now),f=FESTIVALS[s.name];
 return {id:"festival:"+s.id,name:f.name,focus:f.focus,faction:f.faction,start_ms:s.start_ms,end_ms:s.end_ms,next_name:FESTIVALS[s.next_name].name,guild_week_id:s.guild_week_id,optional:true,reward_available:false};
}
module.exports={FESTIVALS,festivalAt};
