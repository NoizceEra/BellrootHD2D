"use strict";
const {REST,Routes}=require("discord.js");
const {APP_ID,GUILD_ID,readToken}=require("./config");
const {body}=require("./commands");
async function register(){
 const rest=new REST({version:"10"}).setToken(readToken());
 const commands=await rest.put(Routes.applicationGuildCommands(APP_ID,GUILD_ID),{body});
 console.log("BELLROOT_COMMANDS_REGISTERED count="+commands.length);
}
if(require.main===module)register().catch(e=>{console.error("REGISTER_FAILED status="+(e.status||e.code||"unknown"));process.exitCode=1});
module.exports={register};
