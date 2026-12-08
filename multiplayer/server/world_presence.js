"use strict";
// Bellroot shared world: opt-in server-owned locomotion, compatible with
// older client position packets until the web release is verified.
// Authoritative only for explicitly defined movement, Sentinel and Harmony Bell
// event slices. Full RPG combat, loadout, inventory and economy remain separate.
const { randomUUID,createHmac }=require("node:crypto");
const { WebSocketServer,WebSocket }=require("ws");
const { issueGuest,resumeGuest }=require("./guest_identity");
const { TICK_MS,SPAWN,normalizeIntent,advance }=require("./world_movement");
const { createWorldSocial }=require("./world_social");
const { createWorldEncounter }=require("./world_encounter");
const { createWorldParties }=require("./world_parties");
const { createWorldProgression }=require("./world_progression");
const { createWorldInteractables }=require("./world_interactables");
const CAPACITY=24, MAX_PAYLOAD=9216, MAX_COORD=5000, MAX_SPEED=24;
const CLASSES=new Set(["bellstaff","bow","blades","hammer","windhook","sage"]);
const AOI_RADIUS=28, AOI_EXIT=34;
function validCoord(v){return typeof v==="number"&&Number.isFinite(v)&&Math.abs(v)<=MAX_COORD}
function normalizeName(value){if(typeof value!=="string")return null;const name=value.trim();if(/^(admin|administrator|mod|moderator|staff|system|bellroot|grove)$/i.test(name))return null;return /^[a-zA-Z0-9 _-]{2,20}$/.test(name)?name:null}
function startWorldPresence({server,allowedOrigins=new Set(),enabled=false,signingKey="",oidcVerifier=null,repository=null}){
 const peers=new Map();
 const canResume=typeof signingKey==="string"&&signingKey.length>=32;
 const wss=new WebSocketServer({noServer:true,maxPayload:MAX_PAYLOAD,perMessageDeflate:false,verifyClient(info,done){
  if(!enabled)return done(false,503,"Shared world unavailable");
  if(peers.size>=CAPACITY)return done(false,503,"Shared world capacity");
  if(allowedOrigins.size&&(!info.origin||!allowedOrigins.has(info.origin)))return done(false,403,"Origin not allowed");
  done(true);
 }});
 function emit(ws,msg){if(ws.readyState===WebSocket.OPEN)ws.send(JSON.stringify(msg))}
 function activeWorld(p){return p.joined&&!(p.accountId&&repository&&!p.characterId)}
 function summary(p){return {id:p.id,name:p.name,class_id:p.classId,x:p.x,z:p.z}}
 function near(a,b,radius=AOI_RADIUS){return Math.hypot(a.x-b.x,a.z-b.z)<=radius}
 function occupants(of){return [...peers.values()].filter(p=>activeWorld(p)&&p!==of&&near(of,p)).map(summary)}
 const social=createWorldSocial({send:emit,peers,near,canReceive:activeWorld});
 const progression=createWorldProgression({send:emit,peers,repository});
 const encounter=createWorldEncounter({send:emit,peers,
  onDefeat:(contributors,revision)=>progression.awardDefeat(contributors,revision)});
 const parties=createWorldParties({send:emit,peers,near});
 const interactables=createWorldInteractables({send:emit,peers,
  onComplete:(participants,revision)=>progression.awardBellActivation(participants,revision)});
 function syncAOI(ws,peer){
  if(!activeWorld(peer))return;
  for(const [otherWs,other] of peers){
   if(!activeWorld(other)||other===peer)continue;
   const otherVisible=other.visible.has(peer.id);
   const peerVisible=peer.visible.has(other.id);
   const distance=Math.hypot(peer.x-other.x,peer.z-other.z);
   const showOther=distance<=(peerVisible?AOI_EXIT:AOI_RADIUS);
   if(showOther&&!peerVisible){peer.visible.add(other.id);emit(ws,{type:"player_join",player:summary(other)})}
   else if(!showOther&&peerVisible){peer.visible.delete(other.id);emit(ws,{type:"player_leave",id:other.id})}
   if(showOther&&!otherVisible){other.visible.add(peer.id);emit(otherWs,{type:"player_join",player:summary(peer)})}
   else if(!showOther&&otherVisible){other.visible.delete(peer.id);emit(otherWs,{type:"player_leave",id:peer.id})}
  }
 }
 function moveNotice(ws,peer){
  syncAOI(ws,peer);
  for(const [otherWs,other]of peers)if(activeWorld(other)&&other!==peer&&other.visible.has(peer.id)&&
      otherWs.readyState===WebSocket.OPEN&&otherWs.bufferedAmount<65536){
   emit(otherWs,{type:"player_move",id:peer.id,x:peer.x,z:peer.z});
  }
 }
 let lastTick=Date.now();
 const ticker=setInterval(()=>{
  const now=Date.now(),elapsed=Math.min(150,now-lastTick);lastTick=now;
  encounter.update();
  interactables.update();
  for(const [ws,peer] of peers){
   if(!peer.joined||peer.mode!=="input_v1"||peer.accountId&&repository&&!peer.characterId)continue;
   if(advance(peer,elapsed,now))moveNotice(ws,peer);
   // Acks describe the authoritative position but must never flood a client
   // that is unable to keep up (background tab, slow phone, flaky connection).
   if(ws.readyState===WebSocket.OPEN&&ws.bufferedAmount<65536&&
      (peer.seq!==peer.lastAckSeq||now-(peer.lastAckAt||0)>=500)){
     emit(ws,{type:"position_ack",seq:peer.seq,x:peer.x,z:peer.z});
     peer.lastAckSeq=peer.seq;peer.lastAckAt=now;
   }
   if(repository && peer.accountId && peer.characterId && now-peer.lastSaved>3500){
     peer.lastSaved=now;
     void repository.persistPosition(peer.accountId,peer.characterId,{x:peer.x,z:peer.z,regionId:"chimecross"}).catch(()=>{
       emit(ws,{type:"error",code:"character_save_unavailable"});
     });
   }
  }
 },TICK_MS);
 ticker.unref();
 wss.on("connection",ws=>{
  const peer={id:null,joined:false,name:"",classId:"bellstaff",x:SPAWN.x,z:SPAWN.z,
   mode:"legacy",seq:-1,dx:0,dz:0,lastIntentAt:0,lastMove:0,lastMessage:0,lastAckSeq:null,lastAckAt:0,
   rate:0,rateStart:Date.now(),visible:new Set(),joining:false,lastChatAt:0,accountId:null,characterId:null,pendingCharacter:false,lastSaved:0};
  peers.set(ws,peer);
  const timeout=setTimeout(()=>{if(!peer.joined)ws.close(1008,"Join timeout")},10000);
  timeout.unref();
  ws.on("message",async raw=>{
   const now=Date.now();
   if(now-peer.rateStart>=1000){peer.rate=0;peer.rateStart=now}
   if(++peer.rate>15){ws.close(1008,"Rate limited");return}
   let msg;try{msg=JSON.parse(String(raw))}catch{return}
   if(!msg||typeof msg!=="object"||Array.isArray(msg))return;
   if(!peer.joined){
    if(msg.type!=="join"||peer.joining)return;
    peer.joining=true;
    try {
    let authenticatedId=null;
    if(msg.oidc_token!==undefined){
     if(msg.session || !oidcVerifier || typeof msg.oidc_token!=="string"){
      emit(ws,{type:"error",code:"unauthorized"});return;
     }
     try {
      const claims=await oidcVerifier.verifyToken(msg.oidc_token);
      if(ws.readyState!==WebSocket.OPEN || !peers.has(ws))return;
      if(!canResume)throw Error("signing_key_unavailable");
      if(repository) peer.accountId=await repository.ensureAccount(claims.issuer,claims.subject);
      authenticatedId="acct_"+createHmac("sha256",signingKey)
       .update("bellroot-oidc-sub-v1:").update(claims.issuer).update("\\0")
       .update(claims.subject).digest("hex").slice(0,32);
      if([...peers.values()].some(p=>p!==peer&&p.joined&&p.id===authenticatedId)){
       emit(ws,{type:"error",code:"already_online"});return;
      }
     }catch{emit(ws,{type:"error",code:"unauthorized"});return;}
    }
    let resumed=null;
    if(msg.session!==undefined&&msg.session!==null&&msg.session!==""){
     resumed=resumeGuest(msg.session,signingKey,now);
     if(!resumed){emit(ws,{type:"error",code:"invalid_session"});return}
     if([...peers.values()].some(p=>p!==peer&&p.joined&&p.id===resumed.id)){
      emit(ws,{type:"error",code:"already_online"});return;
     }
    }
    const name=resumed?.name||normalizeName(msg.name),classId=resumed?.classId||msg.class_id;
    if(!name||!CLASSES.has(classId)){emit(ws,{type:"error",code:"invalid_identity"});return}
    peer.joined=true;peer.id=authenticatedId||resumed?.id||randomUUID();peer.name=name;peer.classId=classId;
    // Authenticated character data never accepts client-owned positions.
    peer.mode=peer.accountId&&repository?"input_v1":msg.movement_protocol==="input_v1"?"input_v1":"legacy";
    const token=canResume&&!authenticatedId?issueGuest({id:peer.id,name,classId,now},signingKey):null;
    const welcome={type:"welcome",id:peer.id,capacity:CAPACITY,players:[summary(peer),...occupants(peer)],
      features:["presence","input_movement_v1","nearby_presence_v1","world_chat_v1","party_chat_v1","shared_encounter_v1","encounter_hit_events_v1","parties_v1","shared_progression_v1","shared_skill_cast_v1","world_interactables_v1",...(oidcVerifier?["oidc_identity_v1"]:[]),...(repository?["character_storage_v1"]:[])],
      movement_protocol:peer.mode,spawn:{x:peer.x,z:peer.z}};
    if(token)welcome.guest_session=token;
    emit(ws,welcome);
    // Only nearby players are announced, and never their private session.
    syncAOI(ws,peer);
    if(activeWorld(peer)){
     social.onJoin(ws,peer);
     encounter.onJoin(ws);
     interactables.onJoin(ws);
    }
    progression.onJoin(ws,peer);
    if(peer.accountId && repository){
      try {emit(ws,{type:"account_ready",characters:await repository.listCharacters(peer.accountId)})}
      catch {emit(ws,{type:"error",code:"account_storage_unavailable"})}
    }
    return;
    } finally {peer.joining=false;}
   }
   if(peer.accountId&&repository&&!peer.characterId&&
      ["input","position","encounter_strike","encounter_skill","world_interact","chat","party_invite","party_accept"].includes(msg.type)){
    emit(ws,{type:"error",code:"character_selection_required"});return;
   }
   if(["chat","chat_mute","chat_report"].includes(msg.type) && social.handle(ws,peer,msg))return;
   if(["encounter_strike","encounter_skill"].includes(msg.type) && encounter.handle(ws,peer,msg))return;
   if(msg.type==="world_interact" && interactables.handle(ws,peer,msg))return;
   if(["party_invite","party_accept","party_leave"].includes(msg.type) && parties.handle(ws,peer,msg))return;
   if(msg.type==="character_create" || msg.type==="character_select"){
    if(!repository || !peer.accountId){emit(ws,{type:"error",code:"account_required"});return}
    if(peer.pendingCharacter)return;
    peer.pendingCharacter=true;
    try {
      if(msg.type==="character_create"){
       const char=await repository.createCharacter(peer.accountId,msg.handle,msg.calling);
       emit(ws,{type:"character_created",character:char});
       emit(ws,{type:"account_ready",characters:await repository.listCharacters(peer.accountId)});
      }else{
       const char=await repository.characterForAccount(peer.accountId,msg.character_id);
       if(!char){emit(ws,{type:"error",code:"character_not_found"});return}
       const {BOUNDS,blocked,WORLD_BLOCKERS}=require("./world_movement");
       const savedX=Number(char.pos_x),savedZ=Number(char.pos_z);
       if(char.region_id!=="chimecross"||!Number.isFinite(savedX)||!Number.isFinite(savedZ)||
          savedX<BOUNDS.minX||savedX>BOUNDS.maxX||savedZ<BOUNDS.minZ||savedZ>BOUNDS.maxZ||
          blocked(savedX,savedZ,WORLD_BLOCKERS)){
        emit(ws,{type:"error",code:"character_region_unavailable"});return;
       }
       if(ws.readyState!==WebSocket.OPEN||!peers.has(ws))return;
       const previouslySelected=Boolean(peer.characterId);
       interactables.onCharacterSwitch(peer);
       encounter.onCharacterSwitch(peer);
       peer.characterId=char.character_id;peer.name=char.handle;peer.classId=char.calling;
       peer.mode="input_v1";peer.x=savedX;peer.z=savedZ;
       peer.dx=0;peer.dz=0;peer.seq=-1;peer.lastIntentAt=0;peer.lastSaved=Date.now();
       peer.lastAckSeq=null;peer.lastAckAt=0;
       emit(ws,{type:"character_selected",character:char});
       await progression.onCharacterSelected(ws,peer);
       social.onJoin(ws,peer);
       encounter.onJoin(ws);
       interactables.onJoin(ws);
       moveNotice(ws,peer);
       // Existing viewers need an avatar refresh only when switching characters;
       // initial selection already generated player_join in syncAOI().
       if(previouslySelected)for(const [otherWs,other] of peers)if(other!==peer && activeWorld(other) && other.visible.has(peer.id)){
        emit(otherWs,{type:"player_leave",id:peer.id});
        emit(otherWs,{type:"player_join",player:summary(peer)});
       }
      }
    }catch(err){emit(ws,{type:"error",code:["character_limit","invalid_character","handle_taken"].includes(err.message)?err.message:"character_storage_unavailable"})}
    finally{peer.pendingCharacter=false}
    return;
   }
   if(peer.mode==="input_v1"){
    if(msg.type==="position"){emit(ws,{type:"error",code:"input_required"});return}
    if(msg.type==="input"){
     const input=normalizeIntent(msg);
     if(!input){emit(ws,{type:"error",code:"invalid_input"});return}
     if(input.seq<=peer.seq)return;
     peer.seq=input.seq;peer.dx=input.dx;peer.dz=input.dz;peer.lastIntentAt=now;
    }
    return;
   }
   if(msg.type==="position"){
    if(now-peer.lastMessage<90)return;
    peer.lastMessage=now;
    if(!validCoord(msg.x)||!validCoord(msg.z))return;
    if(peer.lastMove){
     const distance=Math.hypot(msg.x-peer.x,msg.z-peer.z);
     if(distance>MAX_SPEED*Math.max(.1,(now-peer.lastMove)/1000)+2){
      emit(ws,{type:"error",code:"movement_out_of_bounds"});return;
     }
    }
    peer.x=msg.x;peer.z=msg.z;peer.lastMove=now;moveNotice(ws,peer);
   }
  });
  ws.on("close",()=>{
   parties.onDisconnect(ws,peer);
   interactables.onDisconnect(ws,peer);
   encounter.onDisconnect(peer);
   clearTimeout(timeout);peers.delete(ws);
   if(peer.joined)for(const [otherWs,other]of peers)if(other.visible.delete(peer.id))
    emit(otherWs,{type:"player_leave",id:peer.id});
  });
  ws.on("error",()=>{});
 });
 return {wss,close:async()=>{clearInterval(ticker);for(const ws of wss.clients)ws.terminate();await new Promise(resolve=>wss.close(resolve))}};
}
module.exports={startWorldPresence,normalizeName};
