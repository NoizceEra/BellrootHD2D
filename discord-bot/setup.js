"use strict";
const {Client,GatewayIntentBits}=require("discord.js");
const {GUILD_ID,readToken}=require("./config");
const {setupCommunity}=require("./community");
(async()=>{
 const client=new Client({intents:[GatewayIntentBits.Guilds]});
 try{
   await client.login(readToken());
   const guild=await client.guilds.fetch(GUILD_ID);
   const actions=await setupCommunity(guild,{dryRun:process.argv.includes("--dry-run")});
   for(const action of actions)console.log(action);
   console.log("BELLROOT_SETUP_DONE changes="+actions.length);
 }finally{client.destroy()}
})().catch(e=>{console.error("BELLROOT_SETUP_FAILED code="+(e.code||e.status||"unknown"));process.exitCode=1});
