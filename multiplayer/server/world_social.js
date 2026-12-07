"use strict";
// Ephemeral moderated-by-design chat transport. No reward, persistence,
// rich text, file attachments, URLs, or staff impersonation.
const CHANNELS=new Set(["world","nearby"]);
const MAX_MESSAGE=180, HISTORY=30, COOLDOWN_MS=1800;
function sanitizeMessage(input){
 if(typeof input!=="string"||input.length>500)return null;
 // No control/zero-width characters or links. Avoid trusting client HTML.
 const content=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
 if(content.length<1||content.length>MAX_MESSAGE||/https?:\/\/|www\./i.test(content))return null;
 return content;
}
function createWorldSocial({send,peers,near,clock=Date.now}){
 const history=[];
 function handle(ws,peer,msg){
  if(!peer.joined||msg.type!=="chat")return false;
  const channel=msg.channel;
  const content=sanitizeMessage(msg.text);
  if(!CHANNELS.has(channel)||!content){send(ws,{type:"error",code:"invalid_chat"});return true}
  const now=clock();
  if(now-(peer.lastChatAt||0)<COOLDOWN_MS){send(ws,{type:"error",code:"chat_cooldown"});return true}
  peer.lastChatAt=now;
  const event={type:"chat",channel,id:peer.id,name:peer.name,text:content,at:now};
  if(channel==="world"){history.push(event);if(history.length>HISTORY)history.shift()}
  for(const [otherWs,other]of peers){
   if(!other.joined)continue;
   if(channel==="nearby"&&!near(peer,other,22))continue;
   send(otherWs,event);
  }
  return true;
 }
 function onJoin(ws){
  send(ws,{type:"chat_history",messages:history.slice(-15)});
 }
 return {handle,onJoin,sanitizeMessage};
}
module.exports={createWorldSocial,sanitizeMessage};
