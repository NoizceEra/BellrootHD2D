"use strict";
const { ChannelType,PermissionFlagsBits:P }=require("discord.js");
const categories=[
 {name:"START HERE",channels:[["welcome","Welcome to the World Tree."],["rules","Community rules."],["announcements","Official Bellroot announcements."],["start-here","How to begin your Bellroot adventure."]]},
 {name:"THE GROVE",channels:[["general","Adventurer conversation."],["introductions","Introduce yourself."],["screenshots","Share discoveries."],["lore-discussion","World Tree stories and theories."]]},
 {name:"ADVENTURERS",channels:[["play-bellroot","Game links and help."],["find-a-party","Find friends for private co-op."],["classes-and-builds","Callings, skills and builds."],["game-help","Assistance and troubleshooting."]]},
 {name:"DEVELOPMENT",channels:[["updates","Development notes."],["bug-reports","Reproducible bug reports."],["suggestions","Community ideas."],["known-issues","Known issues and limitations."]]},
 {name:"STAFF",private:true,channels:[["mod-chat","Moderator coordination."],["bot-logs","Bot activity logs."]]}
];
const roleNames=["Developer","Moderator","Playtester","Adventurer"];
function plan(names){
 const have=new Set(names.map(x=>x.toLowerCase()));
 return categories.flatMap(c=>[{type:"category",name:c.name},...c.channels.map(([name])=>({type:"channel",name}))]).filter(x=>!have.has(x.name.toLowerCase()));
}
async function setupCommunity(guild,{dryRun=false}={}){
 await guild.roles.fetch();await guild.channels.fetch();
 const member=await guild.members.fetchMe();
 if(!member.permissions.has(P.ManageChannels)||!member.permissions.has(P.ManageRoles))throw Error("Bot requires Manage Channels and Manage Roles for initial setup.");
 const events=[],roles=new Map();
 for(const name of roleNames){
   let role=guild.roles.cache.find(x=>x.name===name);
   if(!role){
     if(dryRun){events.push("Would create role "+name);continue}
     role=await guild.roles.create({name,reason:"Bellroot initial setup",mentionable:false,permissions:[]});events.push("Created role "+name);
   }
   roles.set(name,role);
 }
 const channels=[...guild.channels.cache.values()];
 for(const group of categories){
   const overwrites=group.private&&!dryRun?[
     {id:guild.roles.everyone.id,deny:[P.ViewChannel]},
     {id:roles.get("Developer").id,allow:[P.ViewChannel]},
     {id:roles.get("Moderator").id,allow:[P.ViewChannel]}
   ]:undefined;
   let category=channels.find(x=>x.type===ChannelType.GuildCategory&&x.name.toLowerCase()===group.name.toLowerCase());
   if(!category){
     if(dryRun){events.push("Would create category "+group.name);continue}
     category=await guild.channels.create({name:group.name,type:ChannelType.GuildCategory,permissionOverwrites:overwrites,reason:"Bellroot initial setup"});
     channels.push(category);events.push("Created category "+group.name);
   }
   for(const [name,topic] of group.channels){
     if(channels.some(x=>x.type===ChannelType.GuildText&&x.name.toLowerCase()===name.toLowerCase()))continue;
     if(dryRun){events.push("Would create #"+name);continue}
     const child=await guild.channels.create({name,type:ChannelType.GuildText,parent:category.id,topic,permissionOverwrites:overwrites,reason:"Bellroot initial setup"});
     channels.push(child);events.push("Created #"+name);
   }
 }
 return events;
}
module.exports={categories,roleNames,plan,setupCommunity};
