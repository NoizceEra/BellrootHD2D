"use strict";
// SW07: Non-destructive public release verification. No privileged credentials needed.
// node tools/sw07_release_audit.js [--json=path] [--server=https://...] [--site=https://...]
const fs = require("node:fs");
const path = require("node:path");
const crypto = require("node:crypto");
const { WebSocket } = require("../multiplayer/server/node_modules/ws");

const opts = Object.fromEntries(process.argv.slice(2).filter(x=>x.startsWith("--") && x.includes("=")).map(x=>{const n=x.indexOf("=");return [x.slice(2,n),x.slice(n+1)]}));
const site = new URL(opts.site || "https://www.bellroot.fun");
const server = new URL(opts.server || "https://bellroot-coop-alpha.onrender.com");
const origin = site.origin;
const socketURL = new URL("/world",server);
socketURL.protocol = server.protocol === "https:" ? "wss:" : "ws:";
const checks=[];
function errorMessage(e) { return String(e?.message || e).replace(/postgres(?:ql)?:\/\/[^\s]+/gi,"[REDACTED_DATABASE_URL]").slice(0,240); }
async function check(name,fn) {
 const start=Date.now();
 try {const detail=await fn();checks.push({name,status:"pass",ms:Date.now()-start,...(detail||{})});console.log("PASS",name);}
 catch(e){checks.push({name,status:"fail",ms:Date.now()-start,error:errorMessage(e)});console.error("FAIL",name, errorMessage(e));}
}
async function request(url,timeout=18000) {
 const response=await fetch(url,{signal:AbortSignal.timeout(timeout),redirect:"follow",headers:{"User-Agent":"Bellroot-SW07-Release-Audit/1.0"}});
 const text=await response.text();
 if (!response.ok) throw Error("HTTP "+response.status+" at "+new URL(url).pathname);
 return {response,text};
}
function openSocket(url,originValue) {
 return new Promise((resolve,reject)=>{
  const ws = new WebSocket(url,{origin:originValue,handshakeTimeout:18000});
  const timer=setTimeout(()=>{ws.terminate();reject(Error("WebSocket handshake timed out"));},20000);
  ws.once("open",()=>{clearTimeout(timer);resolve(ws)});
  ws.once("unexpected-response",(_req,res)=>{clearTimeout(timer);ws.terminate();reject(Error("WebSocket rejected with HTTP "+res.statusCode))});
  ws.once("error",e=>{clearTimeout(timer);reject(e)});
 });
}
function messages(ws){
 const received=[];
 ws.on("message",raw=>{try{const packet=JSON.parse(String(raw));if(received.length<200)received.push(packet)}catch{}});
 return async (predicate,timeout=16000)=>{
  const start=Date.now();
  while(Date.now()-start<timeout){
   const packet=received.find(predicate);
   if(packet)return packet;
   if(ws.readyState!==WebSocket.OPEN)throw Error("Socket closed before expected packet");
   await new Promise(r=>setTimeout(r,40));
  }
  throw Error("Timed out awaiting expected server event");
 };
}
async function main(){
 if(site.protocol!=="https:"||server.protocol!=="https:")throw Error("Only HTTPS release targets are accepted");
 await check("backend_health",async()=>{
  const {response,text}=await request(new URL("/health",server));
  const value=JSON.parse(text);
  if(value.status!=="ok")throw Error("Backend did not report status ok");
  if(response.headers.get("cache-control")?.includes("no-store")!==true)throw Error("Health endpoint missing no-store");
  return {version:value.version};
 });
 await check("public_homepage",async()=>{
  const {text,response}=await request(site);
  if(!/Bellroot/i.test(text))throw Error("Homepage missing Bellroot branding");
  return {finalUrl:response.url.replace(/\?.*$/,"")};
 });
 await check("public_game_entry",async()=>{
  const {text}=await request(new URL("/",site));
  if(!/id="player-name"/.test(text) || !/--world-url=/.test(text))throw Error("Public play entry missing multiplayer bootstrap");
  if(/Join private co-op alpha/.test(text))throw Error("Legacy private-alpha copy leaked into production");
  return {entry:"/index.html (Godot custom HTML shell)"};
 });
 await check("client_server_target",async()=>{
  const {text}=await request(new URL("/",site));
  if(!text.includes(socketURL.toString()))throw Error("Published game is not configured for audited backend URL");
 });
 await check("world_origin_rejection",async()=>{
  let ws;
  try {ws=await openSocket(socketURL,"https://unauthorized.invalid");throw Error("World accepts unauthorized origin");}
  catch(e){if(/^WebSocket rejected with HTTP 403$/.test(errorMessage(e)))return {rejectedHttp:403};throw e;}
  finally {if(ws)ws.terminate();}
 });
 await check("two_guest_world_presence",async()=>{
  const token=crypto.randomBytes(5).toString("hex");
  let a,b;
  try{
   a=await openSocket(socketURL,origin);
   const wa=messages(a);
   a.send(JSON.stringify({type:"join",name:"SW07A_"+token,class_id:"bow",movement_protocol:"input_v1"}));
   const one=await wa(m=>m.type==="welcome");
   b=await openSocket(socketURL,origin);
   const wb=messages(b);
   b.send(JSON.stringify({type:"join",name:"SW07B_"+token,class_id:"hammer",movement_protocol:"input_v1"}));
   const two=await wb(m=>m.type==="welcome");
   if(!one.id||!two.id||one.id===two.id)throw Error("Server did not assign independent guest IDs");
   if(!one.players.some(p=>p.id===two.id))await wa(m=>m.type==="player_join"&&m.player?.id===two.id);
   if(!two.players.some(p=>p.id===one.id))await wb(m=>m.type==="player_join"&&m.player?.id===one.id);
   return {peers:2,visibleEachOther:true,instanceIds:[one.instance_id,two.instance_id].filter(Boolean)};
  } finally {for(const ws of [a,b])if(ws)ws.terminate();}
 });
 await check("release_manifest",async()=>{
  const url=new URL("/release.json",site);
  const {text}=await request(url);
  const release=JSON.parse(text);
  const sha=release.commit||release.sha||release.gitSha||release.git_sha||release.commitSha||release.commit_sha;
  if(!sha||!/^[a-f\d]{7,40}$/i.test(sha))throw Error("release.json has no recognizable git commit SHA");
  if (opts.expected && sha !== opts.expected) throw Error("Frontend release SHA differs from expected commit"); return {sha};
 });
 const report={milestone:"SW07",checkedAt:new Date().toISOString(),site:origin,backend:server.origin,passed:checks.filter(c=>c.status==="pass").length,failed:checks.filter(c=>c.status==="fail").length,checks};
 if(opts.json){const target=path.resolve(opts.json);fs.mkdirSync(path.dirname(target),{recursive:true});fs.writeFileSync(target,JSON.stringify(report,null,2)+"\n");console.log("REPORT",target);}
 console.log("SW07_RELEASE_AUDIT",report.failed?"FAIL":"PASS",report.passed+"/"+checks.length);
 if(report.failed)process.exitCode=1;
}
main().catch(e=>{console.error("SW07_AUDIT_FATAL",errorMessage(e));process.exitCode=1;});
