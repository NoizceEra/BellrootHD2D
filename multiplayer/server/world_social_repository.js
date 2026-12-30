"use strict";
const {randomUUID}=require("node:crypto");
const {cleanText,isCleanName}=require("./safety_filter");
const HANDLE=/^[a-zA-Z0-9_]{2,20}$/, GUILD=/^[a-zA-Z][a-zA-Z0-9 _-]{2,23}$/;
const MAX_FRIENDS=50,MAX_GUILD=20,MAX_BLOCKS=100,MAX_MUTES=100,MOTD_MAX=160,NOTE_MAX=120,NOTE_MEMORY_MAX=10000;
const EVENT_TITLE_MAX=60,EVENT_WHEN_MAX=40,EVENT_NOTE_MAX=120,EVENT_BOARD_MAX=12,EVENT_PER_MEMBER=3,EVENT_TTL_MS=7*86400000,EVENT_GUILDS_MAX=2000,EVENT_REMIND_COOLDOWN_MS=30*60000;
const WEEK_MS=7*86400000,MONDAY_EPOCH=Date.UTC(1970,0,5);
const DECLINE_COOLDOWN_MS=86400000,DECLINE_MEMORY_MAX=10000;
const MOTD_SET_COOLDOWN_MS=60000,EVENT_ANNOUNCE_COOLDOWN_MS=30000,EVENT_REMIND_SENDER_COOLDOWN_MS=60000,ANNOUNCE_MEMORY_MAX=10000;
const FESTIVALS=Object.freeze([
 {name:"Lantern Week",goal:12,theme:"Light the roads through shared vigils and victories."},
 {name:"Root & Reed Gathering",goal:16,theme:"Strengthen the kingdoms through guild expeditions."},
 {name:"Bellkeeper Jubilee",goal:20,theme:"Unite the guild through regional challenges."}
]);
function festivalWindow(now=Date.now()){
 const week=Math.floor((now-MONDAY_EPOCH)/WEEK_MS),start=MONDAY_EPOCH+week*WEEK_MS;
 return {...FESTIVALS[((week%FESTIVALS.length)+FESTIVALS.length)%FESTIVALS.length],id:"guild-week-"+week,start_ms:start,end_ms:start+WEEK_MS};
}
function createSocialRepository(pool,tx,clock=Date.now){
 // Friend/guild decline rest (anti-grief parity with party/meet/trade/
 // duel/commission): declining a pending friend request rests that
 // direction for a day, declining a guild invite rests that guild for
 // that account (officer rotation cannot bypass). These invites are
 // durable inbox items, not popups, so the rest is 24h rather than
 // 30s. Bounded in-memory maps like the MOTD/note fallbacks: a
 // restart clears rests; a durable version needs a future schema.
 const friendDeclines=new Map(),guildDeclines=new Map();
 // Guild announce throttle: an officer MOTD set and an event post
 // each broadcast guild-wide, and the generic social cooldown is
 // only 600ms -- alternating MOTD text (DB update + activity row
 // per set) or cancel/repost event cycling could popup-spam the
 // whole guild ~100x/min, officer/poster rotation included. Both
 // gates are per guild, bounded in-memory like the decline rests
 // above (restart clears; no schema). MOTD sets are refused
 // inside the window so the stored text always matches the last
 // broadcast; event posts still land on the board, only the
 // announcement is held. An identical MOTD re-set is a no-op
 // success (no write, activity row, or broadcast).
 const guildMotdSetAt=new Map(),guildEventAnnounceAt=new Map(),guildRemindSenderAt=new Map();
 const announceGate=(map,key,now,window)=>{
  const last=map.get(key);
  if(last!==undefined&&now-last<window)return false;
  for(const [k,at] of map)if(now-at>=window)map.delete(k);
  map.delete(key);map.set(key,now);
  while(map.size>ANNOUNCE_MEMORY_MAX)map.delete(map.keys().next().value);
  return true;
 };
 const restUntil=(map,key)=>{
  const until=map.get(key);if(until===undefined)return 0;
  if(until<=clock()){map.delete(key);return 0}return until;
 };
 const setRest=(map,key)=>{
  const now=clock();
  for(const [k,until] of map)if(until<=now)map.delete(k);
  map.delete(key);map.set(key,now+DECLINE_COOLDOWN_MS);
  while(map.size>DECLINE_MEMORY_MAX)map.delete(map.keys().next().value);
 };
 const rows=async(c,sql,args=[]) => (await c.query(sql,args)).rows;
 const one=async(c,sql,args=[]) => (await rows(c,sql,args))[0]||null;
 const fail=code=>{throw Error(code)};
 async function target(c,handle,actor){
  if(typeof handle!=="string"||!HANDLE.test(handle))fail("social_invalid_handle");
  const row=await one(c,"SELECT account_id FROM player_characters WHERE lower(handle)=lower($1)",[handle]);
  if(!row||row.account_id===actor)fail("social_target_unavailable");return row.account_id;
 }
 async function blocked(c,a,b){return !!await one(c,"SELECT blocker FROM social_blocks WHERE (blocker=$1 AND blocked=$2) OR (blocker=$2 AND blocked=$1)",[a,b])}
 // Durable mute either direction (schema 012, probe-and-degrade via
 // mutesReady on the pool so an unapplied schema never aborts the
 // mutate transaction): async solicitation parity with the picked-id
 // path's meetFiltered -- a handle friend/guild invite must not land
 // in the inbox of someone who muted the inviter, nor from an inviter
 // who muted the recipient. Generic refusal, same as blocked.
 async function mutedEither(c,a,b){
  if(!await mutesReady())return false;
  return !!await one(c,"SELECT muter FROM social_mutes WHERE (muter=$1 AND muted=$2) OR (muter=$2 AND muted=$1)",[a,b]);
 }
 async function link(c,a,b){return one(c,"SELECT * FROM social_friends WHERE a=$1 AND b=$2",[...([a,b].sort())])}
 async function member(c,a){return one(c,"SELECT guild_id,role FROM social_guild_members WHERE account_id=$1",[a])}
 async function handleFor(c,id){return (await one(c,"SELECT handle FROM player_characters WHERE account_id=$1 ORDER BY created_at ASC,character_id ASC LIMIT 1",[id]))?.handle||"Adventurer"}
 async function count(c,sql,args){return Number((await one(c,sql,args)).total)}
 let enabled=false,checkedAt=0,checking=null;
 const HOME_ITEMS=Object.freeze({lantern:{quest:"grove_vigil",goal:3},planter:{quest:"reedmarsh_vigil",goal:1},relic:{quest:"fen_vault_clear",goal:1},rug:{quest:"harmony_vigil",goal:1},archive:{quest:"research_pealbud",goal:3},chime:{quest:"fen_sluice_vigil",goal:2}});
 let homeEnabled=false,homeChecked=0;
 async function housingReady(){
  if(homeEnabled)return true;
  if(Date.now()-homeChecked<15000)return false;
  homeChecked=Date.now();
  try{await pool.query("SELECT 1 FROM character_homes LIMIT 0");homeEnabled=true;return true}catch{return false}
 }
 async function homeFor(c,account,character){
  return one(c,"SELECT character_id,handle FROM player_characters WHERE account_id=$1 AND character_id=$2",[account,character]);
 }
 function homeLayout(row){
  let obj;try{obj=JSON.parse(row?.layout||"{}")}catch{obj={}}
  return Object.fromEntries(Object.entries(obj||{}).filter(([id,slot])=>Object.hasOwn(HOME_ITEMS,id)&&Number.isInteger(slot)&&slot>=0&&slot<=1));
 }
 async function homeState(account,character){
  if(!await housingReady()||!await homeFor(pool,account,character))return {available:false};
  const row=await one(pool,"SELECT privacy,layout,revision FROM character_homes WHERE character_id=$1",[character]);
  const ledger=Object.fromEntries((await rows(pool,"SELECT quest_id,stage FROM character_quests WHERE character_id=$1",[character])).map(r=>[r.quest_id,Number(r.stage)]));
  return {available:true,owned:!!row,eligible:(ledger.grove_vigil||0)>=3,privacy:row?.privacy||"private",revision:Number(row?.revision||0),layout:homeLayout(row),items:Object.entries(HOME_ITEMS).map(([id,k])=>({id,...k,progress:ledger[k.quest]||0,earned:(ledger[k.quest]||0)>=k.goal}))};
 }
 async function homeAction(account,character,action,data){
  if(!await housingReady())fail("social_housing_unavailable");
  return tx(async c=>{
   await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
   const owner=await homeFor(c,account,character);if(!owner)fail("social_housing_unavailable");
   const row=await one(c,"SELECT privacy,layout,revision FROM character_homes WHERE character_id=$1",[character]);
   if(action==="home_claim"){
    const q=await one(c,"SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id='grove_vigil'",[character]);
    if((Number(q?.stage)||0)<3)fail("social_home_not_earned");
    if(!row)await c.query("INSERT INTO character_homes(character_id) VALUES($1) ON CONFLICT DO NOTHING",[character]);
    return;
   }
   if(!row||!Number.isSafeInteger(data.revision)||data.revision!==Number(row.revision))fail("social_home_stale");
   let privacy=row.privacy,layout=homeLayout(row);
   if(action==="home_privacy"){
    if(!["private","friends","guild"].includes(data.privacy))fail("social_invalid_action");
    privacy=data.privacy;
   }else if(action==="home_decor"){
    if(typeof data.item!=="string"||!Object.hasOwn(HOME_ITEMS,data.item)||![-1,0,1].includes(data.slot))fail("social_invalid_action");
    if(data.slot===-1)delete layout[data.item];
    else{
     const k=HOME_ITEMS[data.item],q=await one(c,"SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[character,k.quest]);
     if((Number(q?.stage)||0)<k.goal)fail("social_home_not_earned");
     layout[data.item]=data.slot;
    }
   }else fail("social_invalid_action");
   await c.query("UPDATE character_homes SET privacy=$2,layout=$3,revision=revision+1 WHERE character_id=$1",[character,privacy,JSON.stringify(layout)]);
  });
 }
 // Internal only: stable character identity, never serialized in social_home_view.
 async function homeAccess(account,handle){
  if(!await housingReady())fail("social_housing_unavailable");
  return tx(async c=>{
   await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
   if(typeof handle!=="string"||!HANDLE.test(handle))fail("social_home_unavailable");
   const owner=await one(c,"SELECT account_id,character_id,handle FROM player_characters WHERE lower(handle)=lower($1)",[handle]);
   if(!owner||await blocked(c,account,owner.account_id))fail("social_home_unavailable");
   const row=await one(c,"SELECT privacy,layout,revision FROM character_homes WHERE character_id=$1",[owner.character_id]);
   if(!row)fail("social_home_unavailable");
   let allowed=owner.account_id===account;
   if(!allowed&&row.privacy==="friends")allowed=!!(await link(c,account,owner.account_id))?.accepted;
   if(!allowed&&row.privacy==="guild"){
    const a=await member(c,account),b=await member(c,owner.account_id);allowed=!!a&&!!b&&a.guild_id===b.guild_id;
   }
   if(!allowed)fail("social_home_unavailable");
   return {ownerAccount:owner.account_id,ownerCharacter:owner.character_id,handle:owner.handle,layout:homeLayout(row),revision:Number(row.revision)};
  });
 }
 async function homeView(account,handle){
  const view=await homeAccess(account,handle);
  return {handle:view.handle,layout:view.layout,read_only:true};
 }
 async function ready(){
  if(enabled)return true;
  if(checking)return checking;
  if(Date.now()-checkedAt<15000)return false;
  checkedAt=Date.now();
  checking=(async()=>{try{
   for(const table of ["social_preferences","social_friends","social_blocks","social_guilds","social_guild_members","social_guild_invites","social_guild_receipts","social_guild_activity"])await pool.query("SELECT 1 FROM "+table+" LIMIT 0");
   enabled=true;return true;
  }catch{return false}finally{checking=null}})();
  return checking;
 }
 async function activity(c,guild,actor,kind,detail){
  await c.query("INSERT INTO social_guild_activity(activity_id,guild_id,actor_handle,event_kind,detail) VALUES($1,$2,$3,$4,$5)",[randomUUID(),guild,await handleFor(c,actor),kind,detail]);
  const excess=await rows(c,"SELECT activity_id FROM social_guild_activity WHERE guild_id=$1 ORDER BY created_at DESC,activity_id DESC OFFSET 30",[guild]);
  for(const row of excess)await c.query("DELETE FROM social_guild_activity WHERE activity_id=$1",[row.activity_id]);
 }
 async function guildFestival(guildId,c=pool){
  const festival=festivalWindow();
  // Count immutable, server-issued guild reward receipts rather than the bounded activity log.
  const progress=await count(c,"SELECT count(*) AS total FROM social_guild_receipts g JOIN mutation_receipts r ON r.mutation_id=g.mutation_id WHERE g.guild_id=$1 AND r.created_at >= $2 AND r.created_at < $3",[guildId,new Date(festival.start_ms),new Date(festival.end_ms)]);
  return {...festival,progress,complete:progress>=festival.goal};
 }
 // Internal hall authorization uses only the selected character and current
 // account membership. Never accepts a client guild identifier.
 async function guildHallAccess(account,character){
  if(!await ready())fail("social_home_unavailable");
  return tx(async c=>{
   await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
   if(!await homeFor(c,account,character))fail("social_home_unavailable");
   const m=await member(c,account);
   if(!m)fail("social_home_unavailable");
   const g=await one(c,"SELECT guild_id,name,renown FROM social_guilds WHERE guild_id=$1",[m.guild_id]);
   if(!g)fail("social_home_unavailable");
   const renown=Number(g.renown),festival=await guildFestival(g.guild_id,c);
   const layout={rug:0};
   if(renown>=25)layout.lantern=0;
   if(renown>=100){layout.planter=1;layout.archive=1}
   if(renown>=250)layout.relic=0;
   if(festival.complete)layout.chime=1;
   const key="guild:"+g.guild_id;
   return {ownerAccount:key,ownerCharacter:key,handle:g.name,revision:renown*2+Number(festival.complete),layout,guild:{renown,festival,role:m.role}};
  });
 }
 async function state(account){
  const prefs=await one(pool,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[account]);
  const fs=await rows(pool,"SELECT * FROM social_friends WHERE a=$1 OR b=$1",[account]);
  const notes=await friendNotes(account);
  const friends=await Promise.all(fs.map(async f=>{const id=f.a===account?f.b:f.a;const pref=await one(pool,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[id]);return {account_id:id,handle:await handleFor(pool,id),status:f.accepted?"friend":f.requester===account?"outgoing":"incoming",share_presence:pref?.show_presence!==false,note:f.accepted?(notes.get(id)||""):""}}));
  const blocks=await rows(pool,"SELECT blocked FROM social_blocks WHERE blocker=$1",[account]);
  const guildMembership=await member(pool,account);let guild=null;
  if(guildMembership){
   const g=await one(pool,"SELECT guild_id,name,renown FROM social_guilds WHERE guild_id=$1",[guildMembership.guild_id]);
   const roster=await rows(pool,"SELECT account_id,role FROM social_guild_members WHERE guild_id=$1",[g.guild_id]);
   const motd=await motdFor(pool,g.guild_id);
   // Durable mute/block of the setter hides the MOTD in state too,
   // exactly like guildMotd() login/read (was unfiltered here).
   const motdHidden=!!motd.set_by&&motd.set_by!==account&&await mailFiltered(account,motd.set_by);
   guild={...g,motd:motdHidden?"":motd.text,motd_by:motdHidden?"":await motdByVisible(pool,account,motd),motd_at:motdHidden?null:motd.at,motd_durable:motd.durable,festival:await guildFestival(g.guild_id),activity:await rows(pool,"SELECT actor_handle,event_kind,detail,created_at FROM social_guild_activity WHERE guild_id=$1 ORDER BY created_at DESC,activity_id DESC LIMIT 15",[g.guild_id]),goal:100,milestone:Math.floor(Number(g.renown)/100),restoration:[{name:"Lantern Watch",goal:25},{name:"Reedgate Restoration",goal:100},{name:"Bellkeeper Order",goal:250}].map(x=>({...x,complete:Number(g.renown)>=x.goal})),role:guildMembership.role,members:await Promise.all(roster.map(async m=>({handle:await handleFor(pool,m.account_id),role:m.role})))};
  }
  const invites=await rows(pool,"SELECT i.guild_id,g.name FROM social_guild_invites i JOIN social_guilds g ON g.guild_id=i.guild_id WHERE i.account_id=$1 AND i.expires_at>now()",[account]);
  // Ignore list (account mutes) as public handles only; empty until schema
  // 012 is applied, when the controller unions in this session's ignores.
  const mutes_available=await mutesReady();
  const mutes=mutes_available?await muteHandles(account):[];
  return {show_presence:prefs?.show_presence!==false,friends,blocks:await Promise.all(blocks.map(b=>handleFor(pool,b.blocked))),mutes,mutes_available,guild,invites};
 }
 async function mutate(actor,action,data={}){
  return tx(async c=>{
   // Alpha-sized, serialized social writes: caps, consent, leadership and blocking
   // are checked inside one transaction; normal combat doesn't take this lock.
   await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
   if(action==="privacy"){
    if(typeof data.enabled!=="boolean")fail("social_invalid_action");
    await c.query("INSERT INTO social_preferences(account_id,show_presence) VALUES($1,$2) ON CONFLICT(account_id) DO UPDATE SET show_presence=EXCLUDED.show_presence",[actor,data.enabled]);return {policy:{showPresence:data.enabled}};
   }
   if(["friend_request","friend_accept","friend_remove","block","unblock"].includes(action)){
    // Block/unblock/friend_request may carry a controller-resolved
    // target_account (from an online peer id, exact under duplicate
    // display names). Only the controller sets it; client packets
    // never reach mutate with it intact. It must still name a real
    // character account.
    let other;
    if(["block","unblock","friend_request"].includes(action)&&typeof data.target_account==="string"){
     if(data.target_account===actor||!await one(c,"SELECT account_id FROM player_characters WHERE account_id=$1 LIMIT 1",[data.target_account]))fail("social_target_unavailable");
     other=data.target_account;
    }else other=await target(c,data.handle,actor);
    const pair=[actor,other].sort();
    if(action==="block"){
     // Already-blocked is a success no-op even at cap (mute parity);
     // the limit error must only fire for a genuinely new entry.
     if(!await one(c,"SELECT blocked FROM social_blocks WHERE blocker=$1 AND blocked=$2",[actor,other])&&
      await count(c,"SELECT count(*) AS total FROM social_blocks WHERE blocker=$1",[actor])>=MAX_BLOCKS)fail("social_block_limit");
     await c.query("INSERT INTO social_blocks(blocker,blocked) VALUES($1,$2) ON CONFLICT DO NOTHING",[actor,other]);
     await c.query("DELETE FROM social_friends WHERE a=$1 AND b=$2",pair);
     await deleteNotes(c,actor,other);
     await c.query("DELETE FROM social_guild_invites WHERE (inviter=$1 AND account_id=$2) OR (inviter=$2 AND account_id=$1)",[actor,other]);return {policy:{blockedAccount:other}};
    }
    if(action==="unblock"){await c.query("DELETE FROM social_blocks WHERE blocker=$1 AND blocked=$2",[actor,other]);return}
    if(action==="friend_remove"){
     const f=await link(c,actor,other);
     await c.query("DELETE FROM social_friends WHERE a=$1 AND b=$2",pair);await deleteNotes(c,actor,other);
     // Removing a pending incoming request is the decline: rest that
     // direction. Cancelling your own outgoing request and removing
     // an accepted friend stay uncooled.
     if(f&&!f.accepted&&f.requester===other)setRest(friendDeclines,other+"\0"+actor);
     return;
    }
    if(await blocked(c,actor,other))fail("social_target_unavailable");
    // Creation gate only: accepting a pending request is the
    // recipient's explicit consent and supersedes an earlier mute,
    // exactly as it clears the decline rest below.
    if(action==="friend_request"&&await mutedEither(c,actor,other))fail("social_target_unavailable");
    const f=await link(c,actor,other);
    if(action==="friend_accept"){
     if(!f||f.requester===actor||f.accepted)fail("social_request_unavailable");
     await c.query("UPDATE social_friends SET accepted=true WHERE a=$1 AND b=$2",pair);
     // Consent supersedes an earlier decline either way, so the rest
     // cannot resurrect after a later unfriend.
     friendDeclines.delete(actor+"\0"+other);friendDeclines.delete(other+"\0"+actor);return;
    }
    if(f)fail("social_request_exists");
    if(restUntil(friendDeclines,actor+"\0"+other))fail("social_request_cooldown");
    for(const id of [actor,other])if(await count(c,"SELECT count(*) AS total FROM social_friends WHERE a=$1 OR b=$1",[id])>=MAX_FRIENDS)fail("social_friend_limit");
    await c.query("INSERT INTO social_friends(a,b,requester) VALUES($1,$2,$3)",[...pair,actor]);return;
   }
   const m=await member(c,actor);
   if(action==="guild_create"){
    const name=typeof data.name==="string"?data.name.trim():"";
    if(m||!GUILD.test(name)||!isCleanName(name)||/^(admin|system|staff|bellroot|moderator)$/i.test(name))fail("guild_invalid_name_or_member");
    const key=name.toLowerCase();if(await one(c,"SELECT guild_id FROM social_guilds WHERE name_key=$1",[key]))fail("guild_name_taken");
    const id=randomUUID();await c.query("INSERT INTO social_guilds(guild_id,name,name_key) VALUES($1,$2,$3)",[id,name,key]);
    await c.query("INSERT INTO social_guild_members(account_id,guild_id,role) VALUES($1,$2,'owner')",[actor,id]);await activity(c,id,actor,"created","Founded the guild.");return;
   }
   if(action==="guild_accept"||action==="guild_decline"){
    if(typeof data.guild_id!=="string"||!/^[-a-f0-9]{36}$/i.test(data.guild_id))fail("guild_invite_unavailable");
    const inv=await one(c,"SELECT inviter FROM social_guild_invites WHERE guild_id=$1 AND account_id=$2 AND expires_at>now()",[data.guild_id,actor]);
    if(!inv)fail("guild_invite_unavailable");
    if(action==="guild_decline"){
     await c.query("DELETE FROM social_guild_invites WHERE guild_id=$1 AND account_id=$2",[data.guild_id,actor]);
     setRest(guildDeclines,data.guild_id.toLowerCase()+"\0"+actor);return;
    }
    const inviter=await member(c,inv.inviter);
    if(m||!inviter||inviter.guild_id!==data.guild_id||inviter.role==="member"||await blocked(c,actor,inv.inviter))fail("guild_invite_unavailable");
    if(await count(c,"SELECT count(*) AS total FROM social_guild_members WHERE guild_id=$1",[data.guild_id])>=MAX_GUILD)fail("guild_full");
    await c.query("INSERT INTO social_guild_members(account_id,guild_id,role) VALUES($1,$2,'member')",[actor,data.guild_id]);
    await c.query("DELETE FROM social_guild_invites WHERE account_id=$1",[actor]);
    guildDeclines.delete(data.guild_id.toLowerCase()+"\0"+actor);
    await activity(c,data.guild_id,actor,"joined","Joined the guild.");return;
   }
   if(!m)fail("guild_required");
   if(action==="guild_leave"){
    if(m.role==="owner"){
     if(await count(c,"SELECT count(*) AS total FROM social_guild_members WHERE guild_id=$1",[m.guild_id])>1)fail("guild_transfer_required");
     motdMemory.delete(m.guild_id);guildEventMemory.delete(m.guild_id);
     guildMotdSetAt.delete(m.guild_id);guildEventAnnounceAt.delete(m.guild_id);
     await c.query("DELETE FROM social_guilds WHERE guild_id=$1",[m.guild_id]);return;
    }
    await activity(c,m.guild_id,actor,"left","Left the guild.");await c.query("DELETE FROM social_guild_members WHERE account_id=$1",[actor]);dropMemberEvents(m.guild_id,actor);return;
   }
   if(action==="guild_motd"){
    // Message of the day: owner/officer set or clear (empty text), every
    // member reads it in state()/guildMotd(). Same text rules as chat:
    // sanitized, no links, bounded. Returns the stored MOTD so the
    // controller can broadcast exactly what was saved.
    if(m.role==="member")fail("guild_permission_denied");
    const text=cleanMotd(data.text);
    if(text===null)fail("guild_motd_invalid");
    const current=await motdFor(c,m.guild_id);
    if(current.text===text)
     return {motd:text,motd_by:await motdByVisible(c,actor,current),motd_at:current.at,announce:false};
    if(!announceGate(guildMotdSetAt,m.guild_id,clock(),MOTD_SET_COOLDOWN_MS))
     fail("guild_motd_cooldown");
    const by=text?await handleFor(c,actor):"",at=text?clock():null;
    if(await motdReady()){
     await c.query("UPDATE social_guilds SET motd=$2,motd_by=$3,motd_set_by=$4,motd_at=$5 WHERE guild_id=$1",
      [m.guild_id,text,by,text?actor:null,at?new Date(at):null]);
    }else if(text)motdMemory.set(m.guild_id,{text,by,set_by:actor,at});
    else motdMemory.delete(m.guild_id);
    await activity(c,m.guild_id,actor,"motd",text?"Updated the message of the day.":"Cleared the message of the day.");
    return {motd:text,motd_by:await motdByVisible(c,null,{by,set_by:actor}),motd_at:at,announce:true};
   }
   if(!["guild_invite","guild_kick","guild_promote","guild_demote","guild_transfer"].includes(action))fail("social_invalid_action");
   if(m.role==="member")fail("guild_permission_denied");
   // guild_invite may carry the same controller-resolved exact
   // account; kick/promote/demote/transfer stay roster-handle based.
   let other;
   if(action==="guild_invite"&&typeof data.target_account==="string"){
    if(data.target_account===actor||!await one(c,"SELECT account_id FROM player_characters WHERE account_id=$1 LIMIT 1",[data.target_account]))fail("social_target_unavailable");
    other=data.target_account;
   }else other=await target(c,data.handle,actor);
   const their=await member(c,other);
   if(action==="guild_invite"){
    if(their||await blocked(c,actor,other)||await mutedEither(c,actor,other))fail("social_target_unavailable");
    if(restUntil(guildDeclines,String(m.guild_id).toLowerCase()+"\0"+other))fail("guild_invite_cooldown");
    if(await count(c,"SELECT count(*) AS total FROM social_guild_members WHERE guild_id=$1",[m.guild_id])>=MAX_GUILD)fail("guild_full");
    await c.query("DELETE FROM social_guild_invites WHERE expires_at<=now()");
    if(await count(c,"SELECT count(*) AS total FROM social_guild_invites WHERE guild_id=$1",[m.guild_id])>=MAX_GUILD*2)fail("guild_invite_limit");
    if(await count(c,"SELECT count(*) AS total FROM social_guild_invites WHERE account_id=$1",[other])>=10)fail("guild_invite_limit");
    await c.query("INSERT INTO social_guild_invites(guild_id,account_id,inviter,expires_at) VALUES($1,$2,$3,$4) ON CONFLICT(guild_id,account_id) DO UPDATE SET inviter=EXCLUDED.inviter,expires_at=EXCLUDED.expires_at",[m.guild_id,other,actor,new Date(Date.now()+7*86400000)]);return;
   }
   if(!their||their.guild_id!==m.guild_id||their.role==="owner")fail("guild_target_unavailable");
   if(action==="guild_kick"){
    if(m.role==="officer"&&their.role!=="member")fail("guild_permission_denied");
    await c.query("DELETE FROM social_guild_members WHERE account_id=$1",[other]);
    await c.query("DELETE FROM social_guild_invites WHERE inviter=$1 AND guild_id=$2",[other,m.guild_id]);dropMemberEvents(m.guild_id,other);await activity(c,m.guild_id,actor,"removed","Removed "+await handleFor(c,other)+".");return;
   }
   if(m.role!=="owner")fail("guild_permission_denied");
   if(action==="guild_transfer"){
    await c.query("UPDATE social_guild_members SET role='member' WHERE account_id=$1",[actor]);
    await c.query("UPDATE social_guild_members SET role='owner' WHERE account_id=$1",[other]);await activity(c,m.guild_id,actor,"transfer","Transferred leadership to "+await handleFor(c,other)+".");return;
   }
   await c.query("UPDATE social_guild_members SET role=$2 WHERE account_id=$1",[other,action==="guild_promote"?"officer":"member"]);
   await activity(c,m.guild_id,actor,"role",("guild_promote"===action?"Promoted ":"Demoted ")+await handleFor(c,other)+".");
  });
 }
 // Bidirectional: party invites, trade and meet checks stay mutual.
 async function blockedAccounts(actor){
  const list=await rows(pool,"SELECT blocker,blocked FROM social_blocks WHERE blocker=$1 OR blocked=$1",[actor]);
  return new Set(list.map(r=>r.blocker===actor?r.blocked:r.blocker));
 }
 // Directional: accounts this actor blocked. Chat delivery is recipient-side,
 // so only the blocker's own list filters what the blocker receives.
 async function blockedBy(actor){
  const list=await rows(pool,"SELECT blocked FROM social_blocks WHERE blocker=$1",[actor]);
  return new Set(list.map(r=>r.blocked));
 }
 // Durable mutes live in schema 012, which may not be applied yet: probe like
 // housingReady and degrade to session-only mute instead of failing social.
 let mutesEnabled=false,mutesCheckedAt=0;
 async function mutesReady(){
  if(mutesEnabled)return true;
  if(Date.now()-mutesCheckedAt<15000)return false;
  mutesCheckedAt=Date.now();
  try{await pool.query("SELECT 1 FROM social_mutes LIMIT 0");mutesEnabled=true;return true}catch{return false}
 }
 async function mutedAccounts(actor){
  if(!await mutesReady())return new Set();
  const list=await rows(pool,"SELECT muted FROM social_mutes WHERE muter=$1",[actor]);
  return new Set(list.map(r=>r.muted));
 }
 // Returns true when the mute state is durable, false when schema 012 is not
 // applied yet (caller keeps the session mute either way).
 async function setMute(actor,other,muted){
  if(!actor||!other||actor===other)return false;
  if(!await mutesReady())return false;
  if(muted===false){
   await pool.query("DELETE FROM social_mutes WHERE muter=$1 AND muted=$2",[actor,other]);
   return true;
  }
  if(await count(pool,"SELECT count(*) AS total FROM social_mutes WHERE muter=$1",[actor])>=MAX_MUTES&&
     !await one(pool,"SELECT muted FROM social_mutes WHERE muter=$1 AND muted=$2",[actor,other]))fail("social_mute_limit");
  await pool.query("INSERT INTO social_mutes(muter,muted) VALUES($1,$2) ON CONFLICT DO NOTHING",[actor,other]);
  return true;
 }
 // Ignore list for the friends panel: public handles, sorted, bounded.
 async function muteHandles(actor){
  if(!await mutesReady())return [];
  const list=await rows(pool,"SELECT muted FROM social_mutes WHERE muter=$1 LIMIT $2",[actor,MAX_MUTES]);
  return (await Promise.all(list.map(r=>handleFor(pool,r.muted)))).sort((a,b)=>a.toLowerCase().localeCompare(b.toLowerCase()));
 }
 // Ignore/unignore by character handle (works while they are offline).
 // Resolves like every other social target: malformed, unknown and self
 // handles fail the same friendly way, and no account id reaches the wire
 // (the controller strips it). persisted=false means schema 012 is not
 // applied yet and the caller keeps the ignore for this session only.
 async function setMuteByHandle(actor,handle,muted){
  const other=await target(pool,handle,actor);
  const persisted=await setMute(actor,other,muted!==false);
  return {account_id:other,handle:await handleFor(pool,other),persisted};
 }
 // Ignore/unignore by controller-resolved account (online peer id):
 // exact when a guest shares the account holder's display name.
 async function setMuteByAccount(actor,other,muted){
  if(typeof other!=="string"||other===actor||!await one(pool,"SELECT account_id FROM player_characters WHERE account_id=$1 LIMIT 1",[other]))fail("social_target_unavailable");
  const persisted=await setMute(actor,other,muted!==false);
  return {account_id:other,handle:await handleFor(pool,other),persisted};
 }
 async function canMeet(actor,handle){
  return canMeetAccount(actor,await target(pool,handle,actor));
 }
 // Exact-account meet check (picked peer id / known invite pair):
 // same accepted-friend + presence + block gates, no handle lookup
 // a duplicate display name could redirect.
 async function canMeetAccount(actor,other){
  if(typeof other!=="string"||other===actor||!await one(pool,"SELECT account_id FROM player_characters WHERE account_id=$1 LIMIT 1",[other]))fail("social_target_unavailable");
  const f=await link(pool,actor,other);
  const pref=await one(pool,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[other]);
  if(!f?.accepted||pref?.show_presence===false||await blocked(pool,actor,other))fail("social_target_unavailable");
  return other;
 }
 async function guildRecipients(actor){return tx(async c=>{
  await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
  const m=await member(c,actor);if(!m)fail("guild_required");
  const roster=await rows(c,"SELECT account_id FROM social_guild_members WHERE guild_id=$1",[m.guild_id]);
  // Directional like world chat: members who blocked the sender do not
  // receive; the sender's own blocks do not silence them for the guild.
  const blockers=new Set((await rows(c,"SELECT blocker FROM social_blocks WHERE blocked=$1",[actor])).map(r=>r.blocker));
  return roster.map(r=>r.account_id).filter(id=>id===actor||!blockers.has(id));
 });}
 async function recordGuildReward(c,account,mutationId,points){
  if(!enabled||points<=0)return;
  await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
  const m=await member(c,account);if(!m)return;
  await c.query("INSERT INTO social_guild_receipts(mutation_id,guild_id) VALUES($1,$2)",[mutationId,m.guild_id]);
  const old=Number((await one(c,"SELECT renown FROM social_guilds WHERE guild_id=$1",[m.guild_id])).renown);
  await c.query("UPDATE social_guilds SET renown=LEAST(1000000,renown+$2) WHERE guild_id=$1",[m.guild_id,points]);
  for(const [goal,name] of [[25,"Lantern Watch"],[100,"Reedgate Restoration"],[250,"Bellkeeper Order"]])if(old<goal&&old+points>=goal)await activity(c,m.guild_id,account,"restoration","Completed "+name+".");
  await activity(c,m.guild_id,account,"renown","Earned "+points+" guild renown.");
 }
 // Offline mail directory (world_mail.js): read-only lookups over existing
 // tables, no schema change. A known player is an existing character handle;
 // self-mail resolves to null. mailFiltered is directional like chat: only
 // the recipient's own block/mute of the sender silences delivery.
 async function mailTarget(handle,actor){
  if(typeof handle!=="string"||!HANDLE.test(handle))return null;
  const row=await one(pool,"SELECT account_id,handle FROM player_characters WHERE lower(handle)=lower($1)",[handle]);
  if(!row||row.account_id===actor)return null;
  return row;
 }
 async function mailFiltered(recipient,sender){
  if(await one(pool,"SELECT blocker FROM social_blocks WHERE blocker=$1 AND blocked=$2",[recipient,sender]))return true;
  if(await mutesReady()&&await one(pool,"SELECT muter FROM social_mutes WHERE muter=$1 AND muted=$2",[recipient,sender]))return true;
  return false;
 }
 // /who presence opt-out, cached on the peer at join/privacy change.
 async function showPresence(account){
  const pref=await one(pool,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[account]);
  return pref?.show_presence!==false;
 }
 // Guild presence roster (world_mail.js): membership + presence opt-out.
 // Account ids stay server-side; the controller strips them before sending.
 async function guildRoster(account){
  const m=await member(pool,account);if(!m)return null;
  const g=await one(pool,"SELECT name FROM social_guilds WHERE guild_id=$1",[m.guild_id]);
  if(!g)return null;
  const roster=await rows(pool,"SELECT account_id,role FROM social_guild_members WHERE guild_id=$1",[m.guild_id]);
  const members=await Promise.all(roster.map(async r=>{
   const pref=await one(pool,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[r.account_id]);
   return {account_id:r.account_id,handle:await handleFor(pool,r.account_id),role:r.role,show_presence:pref?.show_presence!==false};
  }));
  return {name:g.name,members};
 }
 // Guild message of the day (guild_motd_v1, schema 014), same
 // probe-and-degrade pattern as mutes/mail: until the motd column
 // exists the MOTD lives in this bounded map (one entry per guild, a
 // restart clears it). set_by is server-only, for mute/block filtering
 // on delivery; clients only ever see text + the setter's handle.
 const motdMemory=new Map();
 let motdEnabled=false,motdCheckedAt=0;
 async function motdReady(){
  if(motdEnabled)return true;
  if(Date.now()-motdCheckedAt<15000)return false;
  motdCheckedAt=Date.now();
  try{await pool.query("SELECT motd FROM social_guilds LIMIT 0");motdEnabled=true;return true}catch{return false}
 }
 function cleanMotd(input){
  if(typeof input!=="string"||input.length>500)return null;
  const text=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
  if(text.length>MOTD_MAX||/https?:\/\/|www\./i.test(text))return null;
  return cleanText(text);
 }
 async function motdFor(c,guildId){
  if(await motdReady()){
   const row=await one(c,"SELECT motd,motd_by,motd_set_by,motd_at FROM social_guilds WHERE guild_id=$1",[guildId]);
   if(row)return {text:row.motd||"",by:row.motd_by||"",set_by:row.motd_set_by||null,
    at:row.motd_at?(row.motd_at instanceof Date?row.motd_at.getTime():Date.parse(row.motd_at)):null,durable:true};
  }
  const held=motdMemory.get(guildId);
  return held?{text:held.text,by:held.by,set_by:held.set_by,at:held.at,durable:false}
   :{text:"",by:"",set_by:null,at:null,durable:false};
 }
 // Hidden-setter MOTD: the text is guild business and still reaches
 // every member, but a setter with show_presence=false is not named
 // to other readers (announce/read/state), exactly like a hidden
 // event poster. The setter still sees their own name; a null reader
 // (the announce broadcast, whose recipients are all others) never
 // does. Client renders an empty by as no attribution.
 async function motdByVisible(c,reader,motd){
  if(!motd.by||!motd.set_by||reader===motd.set_by)return motd.by;
  const pref=await one(c,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[motd.set_by]);
  return pref?.show_presence===false?"":motd.by;
 }
 // Login / /motd read: null when guildless, no MOTD set, or the reader
 // muted/blocked the setter (silently hidden, exactly like chat).
 async function guildMotd(account){
  const m=await member(pool,account);if(!m)return null;
  const motd=await motdFor(pool,m.guild_id);
  if(!motd.text)return null;
  if(motd.set_by&&motd.set_by!==account&&await mailFiltered(account,motd.set_by))return null;
  const g=await one(pool,"SELECT name FROM social_guilds WHERE guild_id=$1",[m.guild_id]);
  return {name:g?.name||"",text:motd.text,by:await motdByVisible(pool,account,motd),at:motd.at};
 }

 // Guild event board (guild_events_v1): in-memory only like the LFG
 // board (a restart clears every posting; no schema, no prod apply).
 // Any member may post (capped per member + per guild), the poster or
 // an officer/owner may cancel, any member may RSVP (toggle). Postings
 // expire after 7 days and are pruned lazily on every board touch;
 // leaving/kicked members lose their postings and RSVPs. The poster
 // or an officer/owner may remind signed-up members (guild_event_
 // remind_v1, /event remind N): at most once per event per 30 min,
 // recipients are the RSVP set minus the sender and anyone hidden
 // from / hiding the sender. Text follows
 // the MOTD rules (sanitized, no links, bounded). Rows carry handles
 // only -- never account ids, coordinates, or emails. A poster (or
 // RSVP) who muted/blocked the reader, was muted/blocked by the
 // reader, or hid their presence (show_presence opt-out) is silently
 // hidden from that reader, exactly like /who and the MOTD; the
 // poster always sees their own posting.
 const guildEventMemory=new Map(); // guild_id -> {nextId,events:[...]}
 function cleanEventText(input,max,allowEmpty){
  if(typeof input!=="string"||input.length>500)return null;
  const text=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
  if((!allowEmpty&&!text)||text.length>max||/https?:\/\/|www\./i.test(text))return null;
  return text;
 }
 function pruneEvents(guildId,now){
  const board=guildEventMemory.get(guildId);if(!board)return null;
  board.events=board.events.filter(e=>e.expires_at>now);
  if(!board.events.length){guildEventMemory.delete(guildId);return null}
  return board;
 }
 function dropMemberEvents(guildId,account){
  const board=guildEventMemory.get(guildId);if(!board)return;
  board.events=board.events.filter(e=>e.poster!==account);
  for(const e of board.events)e.rsvps.delete(account);
  if(!board.events.length)guildEventMemory.delete(guildId);
 }
 async function hiddenFrom(reader,other){
  if(reader===other)return false;
  if(await mailFiltered(reader,other)||await mailFiltered(other,reader))return true;
  const pref=await one(pool,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[other]);
  return pref?.show_presence===false;
 }
 async function guildEventView(account,m,now){
  const board=pruneEvents(m.guild_id,now);
  const g=await one(pool,"SELECT name FROM social_guilds WHERE guild_id=$1",[m.guild_id]);
  const events=[];
  for(const e of board?board.events:[]){
   if(await hiddenFrom(account,e.poster))continue;
   const rsvps=[];
   for(const id of e.rsvps)if(!await hiddenFrom(account,id))rsvps.push(await handleFor(pool,id));
   rsvps.sort((a,b)=>a.toLowerCase().localeCompare(b.toLowerCase()));
   events.push({id:e.id,title:e.title,when:e.when,note:e.note,by:e.by,
    mine:e.poster===account,can_cancel:e.poster===account||m.role!=="member",can_remind:e.poster===account||m.role!=="member",
    rsvps,rsvp_count:rsvps.length,rsvped:e.rsvps.has(account),
    expires_at:e.expires_at,days_left:Math.max(1,Math.ceil((e.expires_at-now)/86400000))});
  }
  return {name:g?.name||"",role:m.role,events};
 }
 // action: list | post {title,when,note} | cancel {id} | rsvp {id} |
 // remind {id}. Returns the reader's board view; post also returns
 // `posted` and remind returns `remind` (account ids stay server-side,
 // the controller strips them) so it can tell online guildmates.
 async function guildEvents(account,action,data={},now=Date.now()){
  const m=await member(pool,account);if(!m)fail("guild_required");
  let posted=null,remind=null;
  if(action==="post"){
   const title=cleanEventText(data.title,EVENT_TITLE_MAX,false);
   const when=cleanEventText(data.when,EVENT_WHEN_MAX,false);
   const note=data.note===undefined||data.note===""?"":cleanEventText(data.note,EVENT_NOTE_MAX,true);
   if(title===null||when===null||note===null)fail("guild_event_invalid");
   let board=pruneEvents(m.guild_id,now);
   if(!board){
    if(guildEventMemory.size>=EVENT_GUILDS_MAX)fail("guild_event_limit");
    board={nextId:1,events:[]};guildEventMemory.set(m.guild_id,board);
   }
   if(board.events.length>=EVENT_BOARD_MAX||
      board.events.filter(e=>e.poster===account).length>=EVENT_PER_MEMBER)
    fail("guild_event_limit");
   const by=await handleFor(pool,account);
   const event={id:board.nextId++,title,when,note,by,poster:account,
    rsvps:new Set(),expires_at:now+EVENT_TTL_MS};
   board.events.push(event);
   const pref=await one(pool,"SELECT show_presence FROM social_preferences WHERE account_id=$1",[account]);
   const hidden=pref?.show_presence===false;
   posted={id:event.id,title,when,by,hidden,
    announce:!hidden&&announceGate(guildEventAnnounceAt,m.guild_id,now,EVENT_ANNOUNCE_COOLDOWN_MS)};
  }else if(action==="cancel"||action==="rsvp"||action==="remind"){
   const board=pruneEvents(m.guild_id,now);
   const event=board&&Number.isInteger(data.id)?board.events.find(e=>e.id===data.id):null;
   // A posting hidden from this reader reads as simply not there.
   if(!event||await hiddenFrom(account,event.poster))fail("guild_event_unavailable");
   if(action==="cancel"){
    if(event.poster!==account&&m.role==="member")fail("guild_permission_denied");
    board.events=board.events.filter(e=>e!==event);
    if(!board.events.length)guildEventMemory.delete(m.guild_id);
   }else if(action==="remind"){
    if(event.poster!==account&&m.role==="member")fail("guild_permission_denied");
    const targets=[...event.rsvps].filter(id=>id!==account);
    if(!targets.length)fail("guild_event_no_rsvps");
    if(event.last_remind_at&&now-event.last_remind_at<EVENT_REMIND_COOLDOWN_MS)
     fail("guild_event_remind_cooldown");
    // Per-sender gate too: the per-event cooldown alone lets one
    // officer ping the same RSVPs once per board event back-to-back.
    const lastRemind=guildRemindSenderAt.get(account);
    if(lastRemind!==undefined&&now-lastRemind<EVENT_REMIND_SENDER_COOLDOWN_MS)
     fail("guild_event_remind_cooldown");
    const recipients=[];
    for(const id of targets)if(!await hiddenFrom(id,account))recipients.push(id);
    if(!recipients.length)fail("guild_event_no_rsvps");
    event.last_remind_at=now;
    announceGate(guildRemindSenderAt,account,now,EVENT_REMIND_SENDER_COOLDOWN_MS);
    remind={id:event.id,title:event.title,when:event.when,
     by:await handleFor(pool,account),recipients};
   }else if(event.rsvps.has(account))event.rsvps.delete(account);
   else{
    if(event.rsvps.size>=MAX_GUILD)fail("guild_event_limit");
    event.rsvps.add(account);
   }
  }else if(action!=="list")fail("guild_event_invalid");
  const view=await guildEventView(account,m,now);
  if(posted)view.posted=posted;
  if(remind)view.remind=remind;
  return view;
 }
 // Private per-friend notes (friend_notes_v1, schema 015), same
 // probe-and-degrade pattern as mutes/MOTD: until the table exists
 // notes live in this bounded map (owner\0friend -> note, a restart
 // clears them). A note is only ever returned to its owner, in their
 // own social_state; the friend is never notified. Accepted friends
 // only; removing the friendship or blocking deletes both directions.
 const noteMemory=new Map();
 let notesEnabled=false,notesCheckedAt=0;
 async function notesReady(){
  if(notesEnabled)return true;
  if(Date.now()-notesCheckedAt<15000)return false;
  notesCheckedAt=Date.now();
  try{await pool.query("SELECT 1 FROM social_friend_notes LIMIT 0");notesEnabled=true;return true}catch{return false}
 }
 function cleanNote(input){
  if(typeof input!=="string"||input.length>500)return null;
  const text=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
  if(text.length>NOTE_MAX||/https?:\/\/|www\./i.test(text))return null;
  return cleanText(text);
 }
 const noteKey=(owner,friend)=>owner+"\u0000"+friend;
 async function friendNotes(account){
  if(await notesReady()){
   const list=await rows(pool,"SELECT friend,note FROM social_friend_notes WHERE owner=$1 LIMIT $2",[account,MAX_FRIENDS]);
   return new Map(list.map(r=>[r.friend,r.note]));
  }
  const held=new Map();
  for(const [key,note] of noteMemory){
   const [owner,friend]=key.split("\u0000");
   if(owner===account)held.set(friend,note);
  }
  return held;
 }
 async function deleteNotes(c,a,b){
  noteMemory.delete(noteKey(a,b));noteMemory.delete(noteKey(b,a));
  if(await notesReady())
   await c.query("DELETE FROM social_friend_notes WHERE (owner=$1 AND friend=$2) OR (owner=$2 AND friend=$1)",[a,b]);
 }
 // Set or clear (empty text) the owner's note on an accepted friend.
 // Blocked pairs have no friend link, so they fail like non-friends;
 // unknown/self/malformed handles fail like every social target. No
 // account id reaches the wire (the controller strips it).
 async function setFriendNote(actor,handle,input){
  const other=await target(pool,handle,actor);
  const text=cleanNote(input);
  if(text===null)fail("social_note_invalid");
  const f=await link(pool,actor,other);
  if(!f?.accepted||await blocked(pool,actor,other))fail("social_note_unavailable");
  const persisted=await notesReady();
  if(persisted){
   if(text)await pool.query("INSERT INTO social_friend_notes(owner,friend,note) VALUES($1,$2,$3) ON CONFLICT(owner,friend) DO UPDATE SET note=EXCLUDED.note,updated_at=now()",[actor,other,text]);
   else await pool.query("DELETE FROM social_friend_notes WHERE owner=$1 AND friend=$2",[actor,other]);
  }else if(text){
   if(noteMemory.size>=NOTE_MEMORY_MAX&&!noteMemory.has(noteKey(actor,other)))fail("social_note_limit");
   noteMemory.set(noteKey(actor,other),text);
  }else noteMemory.delete(noteKey(actor,other));
  return {account_id:other,handle:await handleFor(pool,other),note:text,persisted};
 }
 // Durable offline mail (schema 013), same probe-and-degrade pattern as
 // mutes: until the table exists mailReady() is false and world_mail.js
 // keeps its bounded in-memory store. Bounds/expiry stay owned by
 // world_mail.js and arrive as arguments (cutoffMs/limit), so the two
 // stores can never drift apart. Letters returned here carry the
 // sender account for server-internal use only (per-sender cap, mail
 // reports); world_mail.js maps explicit fields to clients, so it
 // never goes on the wire. Recipient never leaves this layer.
 let mailEnabled=false,mailCheckedAt=0;
 async function mailReady(){
  if(mailEnabled)return true;
  if(Date.now()-mailCheckedAt<15000)return false;
  mailCheckedAt=Date.now();
  try{await pool.query("SELECT 1 FROM social_mail LIMIT 0");mailEnabled=true;return true}catch{return false}
 }
 const mailRow=r=>({id:r.mail_id,sender:r.sender,from_handle:r.from_handle,text:r.body,
  at:r.created_at instanceof Date?r.created_at.getTime():Date.parse(r.created_at),
  read:r.is_read===true});
 async function mailPrune(c,account,cutoffMs){
  await c.query("DELETE FROM social_mail WHERE recipient=$1 AND created_at<=$2",[account,new Date(cutoffMs)]);
 }
 async function mailInbox(account,cutoffMs){
  await mailPrune(pool,account,cutoffMs);
  return (await rows(pool,"SELECT mail_id,sender,from_handle,body,is_read,created_at FROM social_mail WHERE recipient=$1 ORDER BY created_at ASC,mail_id ASC",[account])).map(mailRow);
 }
 // Returns false when the (pruned) inbox is already at the limit, or
 // "sender_cap" when the sender already holds senderLimit unread
 // letters there (checked first, so a capped sender cannot probe
 // inbox fullness); the advisory lock serializes mail writes so both
 // caps hold under races.
 async function mailInsert(letter,cutoffMs,limit,senderLimit){
  return tx(async c=>{
   await c.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",["bellroot-social-v1"]);
   await mailPrune(c,letter.recipient,cutoffMs);
   if(senderLimit!==undefined&&await count(c,"SELECT count(*) AS total FROM social_mail WHERE recipient=$1 AND sender=$2 AND NOT is_read",[letter.recipient,letter.sender])>=senderLimit)return "sender_cap";
   if(await count(c,"SELECT count(*) AS total FROM social_mail WHERE recipient=$1",[letter.recipient])>=limit)return false;
   await c.query("INSERT INTO social_mail(mail_id,recipient,sender,from_handle,body,created_at) VALUES($1,$2,$3,$4,$5,$6)",
    [letter.id,letter.recipient,letter.sender,letter.from_handle,letter.text,new Date(letter.at)]);
   return true;
  });
 }
 async function mailMarkRead(account,id,cutoffMs){
  await mailPrune(pool,account,cutoffMs);
  const row=await one(pool,"UPDATE social_mail SET is_read=true WHERE recipient=$1 AND mail_id=$2 RETURNING mail_id,sender,from_handle,body,is_read,created_at",[account,id]);
  return row?mailRow(row):null;
 }
 // Returns the remaining letter count, or null when no such letter.
 async function mailDelete(account,id,cutoffMs){
  await mailPrune(pool,account,cutoffMs);
  const gone=await one(pool,"DELETE FROM social_mail WHERE recipient=$1 AND mail_id=$2 RETURNING mail_id",[account,id]);
  if(!gone)return null;
  return count(pool,"SELECT count(*) AS total FROM social_mail WHERE recipient=$1",[account]);
 }
 return {ready,state,mutate,canMeet,canMeetAccount,guildRecipients,recordGuildReward,blockedAccounts,blockedBy,mutesReady,mutedAccounts,setMute,muteHandles,setMuteByHandle,setMuteByAccount,housingReady,homeState,homeAction,homeView,homeAccess,guildHallAccess,mailTarget,mailFiltered,guildRoster,showPresence,mailReady,mailInbox,mailInsert,mailMarkRead,mailDelete,motdReady,guildMotd,guildEvents,notesReady,setFriendNote,friendNotes};
}
module.exports={createSocialRepository,festivalWindow,DECLINE_COOLDOWN_MS,MOTD_SET_COOLDOWN_MS,EVENT_ANNOUNCE_COOLDOWN_MS};
