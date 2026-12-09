"use strict";
// Explicit opt-in: creates a dedicated anonymous QA account and character in production.
// No tokens, account IDs, character IDs or save payloads are logged.
const fs = require("node:fs"), path = require("node:path"), assert = require("node:assert/strict");
const {WebSocket} = require("../multiplayer/server/node_modules/ws");
const origin = "https://www.bellroot.fun";
const endpoint = "wss://bellroot-coop-alpha.onrender.com/world";
const name = "QA29_" + Date.now().toString(36);
const sleep = ms => new Promise(r => setTimeout(r,ms));
let ws;
async function connect(token) {
  ws = new WebSocket(endpoint,{origin,handshakeTimeout:15000});
  const queue=[];
  ws.on("message",raw=>{try{queue.push(JSON.parse(String(raw)))}catch{}});
  await new Promise((resolve,reject)=>{ws.once("open",resolve);ws.once("error",reject)});
  const send = data => ws.send(JSON.stringify(data));
  const take = async type => {
    const deadline=Date.now()+15000;
    while(Date.now()<deadline){
      const i=queue.findIndex(m=>m.type===type||m.type==="error");
      if(i>=0){const m=queue.splice(i,1)[0];if(m.type==="error")throw Error("World rejected QA: "+m.code);return m}
      await sleep(30);
    }
    throw Error("Missing world event: "+type);
  };
  send({type:"join",name,class_id:"bow",oidc_token:token,map:"chimecross"});
  const welcome=await take("welcome");
  assert(welcome.features.includes("cloud_save_v1"),"cloud save unavailable");
  return {send,take,account:await take("account_ready")};
}
async function main(){
  if(!process.argv.includes("--allow-qa-account")) throw Error("Requires --allow-qa-account; leaves one isolated QA account and character");
  const html=fs.readFileSync(path.join(__dirname,"../web/playtest.html"),"utf8");
  const url=html.match(/const SB_URL = '([^']+)'/)?.[1];
  const key=html.match(/const SB_KEY = '([^']+)'/)?.[1];
  assert(url&&key&&key.startsWith("sb_publishable_"),"Public publishable configuration missing");
  const response=await fetch(url+"/auth/v1/signup",{method:"POST",headers:{apikey:key,"Content-Type":"application/json"},body:"{}",signal:AbortSignal.timeout(15000)});
  assert(response.ok,"Anonymous signup HTTP "+response.status);
  const {access_token:token}=await response.json();assert(token,"Anonymous token missing");
  console.log("PASS anonymous_auth");
  let client=await connect(token);console.log("PASS verified_account");
  client.send({type:"character_create",handle:name,calling:"bow"});
  const created=await client.take("character_created"), id=created.character.character_id;
  client.send({type:"character_select",character_id:id});await client.take("character_selected");
  console.log("PASS owned_character");
  client.send({type:"save_get"});const before=await client.take("save_state");assert.equal(before.revision,0);
  const data=JSON.stringify({class:"bow",level:1,xp:0,flags:{},pos:[0,0]});
  client.send({type:"save_put",data,base_revision:0});assert.equal((await client.take("save_ok")).revision,1);
  console.log("PASS cloud_save_write");
  await new Promise(resolve=>{ws.once("close",resolve);ws.close()});await sleep(400);
  client=await connect(token);client.send({type:"character_select",character_id:id});await client.take("character_selected");
  client.send({type:"save_get"});const after=await client.take("save_state");
  assert.equal(after.revision,1);assert.deepEqual(JSON.parse(after.data),JSON.parse(data));
  console.log("PASS cloud_save_reconnect");
  console.log("M29_ACCOUNT_QA_PASS",name);
}
main().catch(e=>{console.error("M29_ACCOUNT_QA_FAIL",String(e.message).slice(0,180));process.exitCode=1}).finally(()=>{if(ws)ws.terminate()});
