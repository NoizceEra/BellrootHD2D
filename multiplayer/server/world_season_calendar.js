"use strict";
// LW05 UTC calendar. Align to existing Monday guild week, no extra reward ledger.
const WEEK=7*86400000,EPOCH=Date.UTC(1970,0,5);
const SEASONS=Object.freeze(["Seedwake","Highbough","Harvestsong","Stillwater"]);
function seasonWindow(now=Date.now()){
 if(!Number.isSafeInteger(now)||now<0||now>Number.MAX_SAFE_INTEGER-WEEK)throw Error("invalid_season_clock");
 const week=Math.floor((now-EPOCH)/WEEK),index=((week%4)+4)%4,start=EPOCH+week*WEEK;
 return {id:"season-week-"+week,name:SEASONS[index],start_ms:start,end_ms:start+WEEK,next_name:SEASONS[(index+1)%4],guild_week_id:"guild-week-"+week};
}
module.exports={WEEK,EPOCH,SEASONS,seasonWindow};
