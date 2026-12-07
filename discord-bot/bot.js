"use strict";
const {Client,GatewayIntentBits,Events,MessageFlags,PermissionFlagsBits:P}=require("discord.js");
const {GUILD_ID,readToken,SITE_URL,X_URL,ROADMAP_URL,HEALTH_URL}=require("./config");
const {setupCommunity}=require("./community");
const {register}=require("./register");
const bootstrapped=new Set();
async function bootstrapGuild(guild){
 if(guild.id!==GUILD_ID||bootstrapped.has(guild.id))return;
 bootstrapped.add(guild.id);
 try{
  await register();
  console.log("BELLROOT_GUILD_COMMANDS_READY");
  const actions=await setupCommunity(guild);
  console.log("BELLROOT_GUILD_SETUP_OK changes="+actions.length);
 }catch(error){
  bootstrapped.delete(guild.id);
  console.error("BELLROOT_GUILD_SETUP_PENDING code="+(error.code||error.message));
 }
}
const client=new Client({intents:[GatewayIntentBits.Guilds]});
const safe={allowedMentions:{parse:[]}};
client.once(Events.ClientReady, c=>{
 console.log("BELLROOT_BOT_READY app="+c.user.id+" guild_count="+c.guilds.cache.size);
 const guild=c.guilds.cache.get(GUILD_ID);
 if(guild)bootstrapGuild(guild);
});
client.on(Events.GuildCreate,guild=>bootstrapGuild(guild));
client.on(Events.InteractionCreate, async interaction=>{
 if(!interaction.isChatInputCommand())return;
 if(interaction.guildId!==GUILD_ID){
  await interaction.reply({content:"This assistant serves the official Bellroot community.",flags:MessageFlags.Ephemeral,...safe});return;
 }
 try{
  switch(interaction.commandName){
   case "help":
    return await interaction.reply({content:"**Bellroot Assistant** 🌱\n/play — Start Bellroot\n/server-status — Multiplayer status\n/roadmap — Roadmap\n/report-bug — Report an issue\nOfficial updates: "+X_URL,flags:MessageFlags.Ephemeral,...safe});
   case "play":
    return await interaction.reply({content:"**Explore the World Tree. Hear the song of an age.**\n"+SITE_URL+"\nPrivate co-op is currently an invite-only four-player training arena, not persistent multiplayer progression.",...safe});
   case "roadmap":
    return await interaction.reply({content:"**Bellroot development roadmap:** "+ROADMAP_URL+"\nFollow "+X_URL+" for updates.",...safe});
   case "server-status":{
    await interaction.deferReply({flags:MessageFlags.Ephemeral});
    let status="Offline, sleeping, or not reachable";
    try{
     const response=await fetch(HEALTH_URL,{signal:AbortSignal.timeout(6000)});
     if(response.ok){const body=await response.json();if(body.status==="ok")status="Online (private testing)"}
    }catch{}
    return await interaction.editReply("**Bellroot Co-op Alpha:** "+status+"\nThis test service may sleep when idle. A healthy server does not guarantee an open party slot.");
   }
   case "report-bug":{
    const summary=interaction.options.getString("summary",true);
    const steps=interaction.options.getString("steps",true);
    const channel=interaction.guild.channels.cache.find(c=>c.name==="bug-reports"&&c.isTextBased());
    if(!channel)return await interaction.reply({content:"No #bug-reports channel yet. Please contact staff.",flags:MessageFlags.Ephemeral,...safe});
    await channel.send({content:("**Bellroot bug report**\nBy: "+interaction.user.username+"\n**Summary:** "+summary+"\n**Reproduction:** "+steps).slice(0,1800),...safe});
    return await interaction.reply({content:"Your report was posted to #bug-reports. Thank you!",flags:MessageFlags.Ephemeral,...safe});
   }
   case "setup-bellroot":{
    if(!interaction.memberPermissions?.has(P.Administrator))return await interaction.reply({content:"Only server administrators can use setup.",flags:MessageFlags.Ephemeral,...safe});
    await interaction.deferReply({flags:MessageFlags.Ephemeral});
    const changes=await setupCommunity(interaction.guild);
    return await interaction.editReply((changes.length?("**Bellroot community configured:**\n"+changes.join("\n")):"Channels and roles already exist.").slice(0,1900));
   }
  }
 }catch(e){
  console.error("BOT_COMMAND_ERROR name="+interaction.commandName+" code="+(e.code||"unknown"));
  const message="Unable to complete that command. Please try again or contact a moderator.";
  if(interaction.deferred||interaction.replied)await interaction.editReply(message).catch(()=>{});
  else await interaction.reply({content:message,flags:MessageFlags.Ephemeral,...safe}).catch(()=>{});
 }
});
if(require.main===module)client.login(readToken()).catch(e=>{console.error("BOT_LOGIN_FAILED code="+(e.code||e.status||"unknown"));process.exitCode=1});
module.exports={client};
