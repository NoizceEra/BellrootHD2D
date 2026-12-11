"use strict";
// One bounded movement snapshot per recipient per tick. Legacy clients retain
// individual packets. Critical state is never silently discarded.
const {WebSocket}=require("ws");
const SOFT=65536,HARD=262144;
const MOVEMENT_BATCH_MAX=60;
const EPHEMERAL=new Set(["living_state","living_encounter_state","position_ack","player_move","home_state"]);
function createTransport(){
 const batches=new Map();
 const counters={movement_batches:0,movement_entries:0,movement_dropped:0,slow_disconnects:0,critical_packets:0};
 function writable(ws,ephemeral=false){
  if(ws.readyState!==WebSocket.OPEN)return false;
  if(ws.bufferedAmount>=HARD){
   counters.slow_disconnects++;ws.terminate();batches.delete(ws);return false;
  }
  if(ephemeral&&ws.bufferedAmount>=SOFT){counters.movement_dropped++;return false}
  return true;
 }
 function send(ws,msg){
  const ephemeral=EPHEMERAL.has(msg.type);
  if(!writable(ws,ephemeral))return;
  try{ws.send(JSON.stringify(msg));if(!ephemeral)counters.critical_packets++}catch{ws.terminate()}
 }
 function movement(ws,peer,packet,serialized){
  if(!writable(ws,true))return;
  if(!peer.batchMovement){try{ws.send(serialized)}catch{ws.terminate()}return}
  let queue=batches.get(ws);if(!queue){queue=new Map();batches.set(ws,queue)}
  if(queue.size>=MOVEMENT_BATCH_MAX&&!queue.has(packet.id)){counters.movement_dropped++;return}
  queue.set(packet.id,[packet.id,Math.round(packet.x*1000)/1000,Math.round(packet.z*1000)/1000]);
 }
 function flush(){
  for(const [ws,entries] of batches){
   if(!entries.size||!writable(ws,true))continue;
   const players=[...entries.values()];try{ws.send(JSON.stringify({type:"player_moves",players}));counters.movement_batches++;counters.movement_entries+=players.length}catch{ws.terminate()}
  }
  batches.clear();
 }
 return {send,movement,flush,remove:ws=>batches.delete(ws),stats:()=>({...counters})};
}
module.exports={createTransport,SOFT,HARD,MOVEMENT_BATCH_MAX};
