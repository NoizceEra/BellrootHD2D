"use strict";
const {ChannelType,PermissionFlagsBits:P}=require("discord.js");
const categories=[
 {name:"🌱・START HERE",channels:[["welcome","🌱 Welcome to Bellroot | Begin your journey beneath the World Tree."],["rules","📜 The Grove's community rules."],["announcements","📣 Official Bellroot news and announcements."],["start-here","🗺️ Get started: play, connect and find your people."]]},
 {name:"🌳・THE GROVE",channels:[["general","🍃 Gather at the roots. Community conversation."],["introductions","👋 Say hello to fellow adventurers."],["screenshots","📸 Share your favorite Bellroot moments."],["lore-discussion","📖 World Tree legends, secrets and theories."]]},
 {name:"⚔️・ADVENTURERS",channels:[["play-bellroot","🎮 Play the game: https://www.bellroot.fun"],["find-a-party","🛡️ Find other players for co-op testing."],["classes-and-builds","✨ Classes, skills, builds and talent discussions."],["game-help","🧭 Troubleshooting and gameplay questions."]]},
 {name:"🛠️・DEVELOPMENT",channels:[["updates","🔨 Dev logs and development notes."],["bug-reports","🐛 Help us squash bugs: provide steps and screenshots."],["suggestions","💡 Share your ideas for Bellroot."],["known-issues","⚠️ Known issues and current limitations."]]},
 {name:"🔊・VOICE GROVE",channels:[]},
 {name:"🔒・STAFF",private:true,channels:[["mod-chat","🔐 Private moderator coordination."],["bot-logs","📋 Bot and moderation audit log."]]}
];
const roleNames=["Developer","Moderator","Playtester","Adventurer"];
function canon(name){return name.replace(/^[^\p{L}\p{N}]+/u,"").toLowerCase().trim()}
function plan(names){const have=new Set(names.map(canon));return categories.flatMap(c=>[{type:"category",name:c.name},...c.channels.map(([name])=>({type:"channel",name}))]).filter(x=>!have.has(canon(x.name)))}
async function setupCommunity(guild,{dryRun=false}={}){
 await guild.roles.fetch();await guild.channels.fetch();
 const member=await guild.members.fetchMe();
 if(!member.permissions.has(P.ManageChannels)||!member.permissions.has(P.ManageRoles))throw Error("Bot requires Manage Channels and Manage Roles.");
 const events=[],roles=new Map();
 for(const name of roleNames){
  let role=guild.roles.cache.find(x=>x.name===name);
  if(!role){if(dryRun){events.push("Would create role "+name);continue}role=await guild.roles.create({name,reason:"Bellroot setup",mentionable:false,permissions:[]});events.push("Created role "+name)}
  roles.set(name,role);
 }
 const channels=[...guild.channels.cache.values()];
 for(const group of categories){
  let category=channels.find(x=>x.type===ChannelType.GuildCategory&&canon(x.name)===canon(group.name));
  const overwrites=group.private&&!dryRun?[{id:guild.roles.everyone.id,deny:[P.ViewChannel]},{id:roles.get("Developer").id,allow:[P.ViewChannel]},{id:roles.get("Moderator").id,allow:[P.ViewChannel]}]:undefined;
  if(!category){if(dryRun){events.push("Would create category "+group.name);continue}category=await guild.channels.create({name:group.name,type:ChannelType.GuildCategory,permissionOverwrites:overwrites,reason:"Bellroot setup"});channels.push(category);events.push("Created category "+group.name)}
  for(const [name,topic] of group.channels){
   if(channels.some(x=>x.type===ChannelType.GuildText&&x.name.toLowerCase()===name.toLowerCase()))continue;
   if(dryRun){events.push("Would create #"+name);continue}
   const child=await guild.channels.create({name,type:ChannelType.GuildText,parent:category.id,topic,reason:"Bellroot setup"});
   channels.push(child);events.push("Created #"+name);
  }
 }
 return events;
}
module.exports={categories,roleNames,plan,setupCommunity};