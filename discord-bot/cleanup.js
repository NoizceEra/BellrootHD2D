"use strict";
const {Client,GatewayIntentBits,ChannelType,PermissionFlagsBits:P}=require("discord.js");
const {readToken,GUILD_ID}=require("./config");
const {categories,roleNames}=require("./community");
const canon=n=>n.replace(/^[^\p{L}\p{N}]+/u,"").toLowerCase().trim();
const key=n=>n.toLowerCase().trim();
const dry=process.argv.includes("--dry-run");
const SAFE_REASON="Bellroot Discord audited consolidation";
(async()=>{
const c=new Client({intents:[GatewayIntentBits.Guilds]});
try{
 await c.login(readToken());const g=await c.guilds.fetch(GUILD_ID);await g.channels.fetch();await g.roles.fetch();
 const own=await g.members.fetchMe();if(!own.permissions.has(P.ManageChannels)||!own.permissions.has(P.ManageRoles))throw Error("Missing manage permissions");
 const all=[...g.channels.cache.values()];
 const text=all.filter(x=>x.type===ChannelType.GuildText);
 const history=new Map();
 for(const ch of text){try{const m=await ch.messages.fetch({limit:1});history.set(ch.id,m.size)}catch(e){history.set(ch.id,-1);console.log("PRESERVE inaccessible #"+ch.name+" "+ch.id)}}
 const primaryByName=new Map();for(const ch of text.sort((a,b)=>a.createdTimestamp-b.createdTimestamp)){if(!primaryByName.has(key(ch.name)))primaryByName.set(key(ch.name),ch)}
 const roles=new Map();for(const n of roleNames){const found=g.roles.cache.filter(x=>x.name===n).sort((a,b)=>b.position-a.position);if(found.size)roles.set(n,found.first())}
 const report=[];
 async function act(label,fn){report.push((dry?"PLAN ":"DO ")+label);if(!dry){try{await fn();console.log("OK "+label)}catch(e){console.log("FAILED "+label+" code="+(e.code||e.message));throw e}}}
 const liveCategories=new Map();
 for(const spec of categories){
  let existing=all.filter(x=>x.type===ChannelType.GuildCategory&&canon(x.name)===canon(spec.name)).sort((a,b)=>a.createdTimestamp-b.createdTimestamp)[0];
  if(!existing){
   if(spec.private){report.push("SKIP private STAFF category: bot cannot access restricted channels");continue}
   if(false){await act("Create restricted STAFF category",async()=>{existing=await g.channels.create({name:spec.name,type:ChannelType.GuildCategory,permissionOverwrites:[{id:g.roles.everyone.id,deny:[P.ViewChannel]},{id:roles.get("Developer").id,allow:[P.ViewChannel]},{id:roles.get("Moderator").id,allow:[P.ViewChannel]}],reason:SAFE_REASON})})}
   else{await act("Create category "+spec.name,async()=>{existing=await g.channels.create({name:spec.name,type:ChannelType.GuildCategory,reason:SAFE_REASON})})}
  }else if(existing.name!==spec.name){const obj=existing;await act("Rename category "+obj.name+" to "+spec.name,()=>obj.setName(spec.name,SAFE_REASON))}
  if(existing)liveCategories.set(canon(spec.name),existing);
 }
 for(const spec of categories){if(spec.private)continue;const parent=liveCategories.get(canon(spec.name));if(!parent)continue;
  if(spec.private){
   const overwrites=[{id:g.roles.everyone.id,deny:[P.ViewChannel]},{id:roles.get("Developer").id,allow:[P.ViewChannel]},{id:roles.get("Moderator").id,allow:[P.ViewChannel]}];
   const blocked=parent.permissionOverwrites.cache.get(g.roles.everyone.id)?.deny.has(P.ViewChannel);
   if(!blocked)throw Error("STAFF category is not private; refusing to continue");
  }
  for(const [name,topic] of spec.channels){
   let ch=primaryByName.get(key(name));
   if(!ch){await act("Create #"+name,async()=>{ch=await g.channels.create({name,type:ChannelType.GuildText,parent:parent.id,topic,reason:SAFE_REASON});primaryByName.set(key(name),ch)})}
   else{
    if(ch.parentId!==parent.id)await act("Move #"+name+" under "+spec.name,()=>ch.setParent(parent.id,{lockPermissions:spec.private,reason:SAFE_REASON}));
    if(ch.topic!==topic)await act("Update topic #"+name,()=>ch.setTopic(topic,SAFE_REASON));
   }
   if(ch&&spec.private){const everyone=ch.permissionOverwrites.cache.get(g.roles.everyone.id);if(everyone&&!everyone.deny.has(P.ViewChannel))throw Error("Unsafe staff child permission "+name)}
  }
 }
 const duplicates=text.filter(ch=>primaryByName.get(key(ch.name))?.id!==ch.id);
 for(const ch of duplicates){if((history.get(ch.id)??-1)!==0){report.push("PRESERVE populated duplicate "+ch.name+" "+ch.id);continue}await act("Delete empty duplicate #"+ch.name+" "+ch.id,()=>ch.delete(SAFE_REASON))}
 const canonical=new Set([...liveCategories.values()].map(c=>c.id));
 for(const cat of all.filter(x=>x.type===ChannelType.GuildCategory&&!canonical.has(x.id))){if(cat.name==="___hidden___"){report.push("PRESERVE inaccessible restricted category "+cat.id);continue}const children=g.channels.cache.filter(x=>x.parentId===cat.id);if(children.size) {report.push("PRESERVE nonempty legacy category "+cat.name);continue}await act("Delete empty surplus category "+cat.name+" "+cat.id,()=>cat.delete(SAFE_REASON))}
 const voice=all.find(x=>x.type===ChannelType.GuildVoice);const voiceCategory=liveCategories.get("VOICE GROVE");
 if(voice&&voiceCategory){if(voice.parentId!==voiceCategory.id)await act("Move voice General to VOICE GROVE",()=>voice.setParent(voiceCategory.id,{reason:SAFE_REASON}));if(voice.name!=="🌿・Grove Voice")await act("Rename voice room 🌿・Grove Voice",()=>voice.setName("🌿・Grove Voice",SAFE_REASON))}
 const staff=liveCategories.get("STAFF");
 if(staff){for(const name of ["mod-chat","bot-logs"]){const ch=primaryByName.get(name);if(ch&&!ch.permissionOverwrites.cache.has(g.roles.everyone.id))report.push("VERIFY inheritance #"+name)}}
 for(const name of ["Developer","Moderator","Playtester"]){const arr=g.roles.cache.filter(x=>x.name===name).sort((a,b)=>b.position-a.position);if(arr.size<2)continue;const main=arr.first();for(const extra of arr.values()){if(extra.id===main.id)continue;const holders=extra.members.size;if(holders>0){report.push("PRESERVE duplicate role "+name+" holders="+holders+" id="+extra.id);continue}await act("Delete unused duplicate role "+name+" "+extra.id,()=>extra.delete(SAFE_REASON))}}
 console.log("AUDIT_ACTIONS "+JSON.stringify(report));console.log("TOTAL_ACTIONS "+report.length);
}finally{c.destroy()}
})().catch(e=>{console.error("CLEANUP_FAILED "+(e.code||e.message));process.exitCode=1});