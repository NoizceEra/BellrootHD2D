"use strict";
const fs=require("node:fs");
const path=require("node:path");
const APP_ID="1579562926279229550",GUILD_ID="1579553199591915670";
const SITE_URL="https://www.bellroot.fun/",X_URL="https://x.com/Bellroot_Fun";
const ROADMAP_URL="https://github.com/NoizceEra/BellrootHD2D/blob/main/docs/ROADMAP.md";
const HEALTH_URL="https://bellroot-coop-alpha.onrender.com/health";
function readToken(){
 const token=process.env.DISCORD_BOT_TOKEN||fs.readFileSync(path.join(process.env.LOCALAPPDATA||"", "Bellroot","discord-bot-token.txt"),"utf8");
 if(!token||token.trim().length<45)throw Error("Discord credential missing");
 return token.trim();
}
module.exports={APP_ID,GUILD_ID,SITE_URL,X_URL,ROADMAP_URL,HEALTH_URL,readToken};
