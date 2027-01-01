"use strict";
// One bounded movement snapshot per recipient per tick. Legacy clients retain
// individual packets. Critical state is never silently discarded.
//
// Load rules (2026-12-18, ahead of always-on auto-connect):
// - Identical rounded coordinates are not re-sent to a recipient. This makes
//   the 2.5s full-movement resync in world_presence free while peers are
//   idle, instead of a full visible-set packet per client per resync.
// - A coordinate counts as "sent" only when it actually leaves on the
//   socket, so an update dropped under congestion is still recovered by
//   the next resync (dedupe never suppresses an undelivered position).
// - A congested recipient retains the latest position of each queued actor,
//   including updates received while soft-congested. Returning to the last
//   delivered position cancels an undelivered excursion.
// - Actor leave/join is a critical visibility boundary: never flush old
//   coordinates after a leave or dedupe against the previous actor lifetime.
// - Byte counters feed ops_metrics so stream load and paid-scale triggers
//   are measured, not guessed.
const {WebSocket}=require("ws");
const SOFT=65536,HARD=262144;
const MOVEMENT_BATCH_MAX=60;
const LAST_SENT_MAX=480;
// Encounter hit/pulse/support/tactic events are ephemeral: the critical
// encounter_state packet that precedes them carries HP/defeat, so shedding
// the event line under congestion beats terminating a slow client over a
// fight it may not even be near (AOI in world_encounter bounds the rest).
const EPHEMERAL=new Set(["living_state","living_encounter_state","position_ack","player_move","home_state",
 "encounter_hit","encounter_pulse","encounter_support_event","encounter_tactic",
 "living_encounter_hit","living_encounter_pulse","living_encounter_support_event","living_encounter_tactic"]);
const round3=v=>Math.round(v*1000)/1000;
function createTransport(){
 const batches=new Map();
 const lastSent=new Map(); // ws -> Map(id -> "x,z") last delivered coords
 const counters={movement_batches:0,movement_entries:0,movement_dropped:0,movement_deduped:0,movement_bytes:0,critical_bytes:0,slow_disconnects:0,critical_packets:0};
 function forget(ws){batches.delete(ws);lastSent.delete(ws)}
 function writable(ws,ephemeral=false){
  if(ws.readyState!==WebSocket.OPEN)return false;
  if(ws.bufferedAmount>=HARD){
   counters.slow_disconnects++;ws.terminate();forget(ws);return false;
  }
  if(ephemeral&&ws.bufferedAmount>=SOFT){counters.movement_dropped++;return false}
  return true;
 }
 function delivered(ws,id,key){
  let seen=lastSent.get(ws);if(!seen){seen=new Map();lastSent.set(ws,seen)}
  if(seen.size>=LAST_SENT_MAX&&!seen.has(id))seen.clear();
  seen.set(id,key);
 }
 function forgetActor(ws,id){
  const queue=batches.get(ws);
  if(queue){queue.delete(id);if(!queue.size)batches.delete(ws)}
  const seen=lastSent.get(ws);
  if(seen){seen.delete(id);if(!seen.size)lastSent.delete(ws)}
 }
 function send(ws,msg){
  // Visibility transitions are ordered critical packets. An older pending
  // movement for that actor must not outlive either transition.
  if(msg.type==="player_leave")forgetActor(ws,msg.id);
  else if(msg.type==="player_join")forgetActor(ws,msg.player?.id);
  const ephemeral=EPHEMERAL.has(msg.type);
  if(!writable(ws,ephemeral))return;
  const body=JSON.stringify(msg);
  try{ws.send(body);if(ephemeral)counters.movement_bytes+=body.length;else{counters.critical_packets++;counters.critical_bytes+=body.length}}catch{ws.terminate()}
 }
 function movement(ws,peer,packet,serialized){
  const x=round3(packet.x),z=round3(packet.z),key=x+","+z;
  if(lastSent.get(ws)?.get(packet.id)===key){
   // If A was delivered, B was queued, then A is the newest observation
   // again, sending the pending B would cause a visible backwards snap.
   const queue=batches.get(ws);
   if(queue){queue.delete(packet.id);if(!queue.size)batches.delete(ws)}
   counters.movement_deduped++;return;
  }
  // Hard congestion still disconnects. Legacy packets remain disposable
  // under SOFT; batched recipients instead update their bounded latest-only
  // map and flush only once the buffer returns below the soft threshold.
  if(!writable(ws,!peer.batchMovement))return;
  if(!peer.batchMovement){
   try{ws.send(serialized);counters.movement_bytes+=serialized.length;delivered(ws,packet.id,key)}catch{ws.terminate()}
   return;
  }
  let queue=batches.get(ws);if(!queue){queue=new Map();batches.set(ws,queue)}
  if(queue.size>=MOVEMENT_BATCH_MAX&&!queue.has(packet.id)){counters.movement_dropped++;return}
  queue.set(packet.id,[packet.id,x,z]);
 }
 function flush(){
  for(const [ws,entries] of [...batches]){
   if(!entries.size){batches.delete(ws);continue}
   if(ws.readyState!==WebSocket.OPEN){forget(ws);continue}
   if(ws.bufferedAmount>=HARD){writable(ws,true);continue}
   if(ws.bufferedAmount>=SOFT)continue; // retain freshest-per-actor; retry next tick
   const players=[...entries.values()],body=JSON.stringify({type:"player_moves",players});
   try{
    ws.send(body);counters.movement_batches++;counters.movement_entries+=players.length;counters.movement_bytes+=body.length;
    for(const [id,x,z] of players)delivered(ws,id,x+","+z);
    batches.delete(ws);
   }catch{ws.terminate();forget(ws)}
  }
 }
 return {send,movement,flush,remove:forget,stats:()=>({...counters})};
}
// Negotiated permessage-deflate, threshold-gated: movement batches and
// living/welcome state compress ~58% at level 1, while ~90B acks/moves stay
// raw (no CPU where it cannot pay). No-context-takeover bounds per-socket
// zlib memory on the free Render instance. Clients that do not offer the
// extension are unaffected.
const PER_MESSAGE_DEFLATE={threshold:256,serverNoContextTakeover:true,clientNoContextTakeover:true,zlibDeflateOptions:{level:1}};
module.exports={createTransport,SOFT,HARD,MOVEMENT_BATCH_MAX,PER_MESSAGE_DEFLATE};
