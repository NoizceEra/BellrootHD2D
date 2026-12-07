"use strict";
// Provider-neutral OIDC access/ID-token verification foundation.
// This module creates no accounts. Enable only with a configured issuer,
// audience and HTTPS JWKS endpoint from an approved identity provider.
const { createPublicKey, verify }=require("node:crypto");
const VALID64=/^[A-Za-z0-9_-]+$/;
const MAX_TOKEN_BYTES=8192, MAX_JWKS_BYTES=65536;
function decodeSegment(s){
 if(typeof s!=="string"||s.length===0||s.length>MAX_TOKEN_BYTES||!VALID64.test(s))throw Error("invalid_token");
 let json;try{json=JSON.parse(Buffer.from(s,"base64url").toString("utf8"))}catch{throw Error("invalid_token")}
 if(!json||typeof json!=="object"||Array.isArray(json))throw Error("invalid_token");
 return json;
}
function validConfig({issuer,audience,jwksUrl}){
 if(typeof issuer!=="string"||typeof audience!=="string"||typeof jwksUrl!=="string"
  ||!issuer||!audience||!jwksUrl||issuer.length>300||audience.length>250)return false;
 try{
  const is=new URL(issuer),ks=new URL(jwksUrl);
  return is.protocol==="https:"&&ks.protocol==="https:"&&!is.username&&!is.password
   &&!ks.username&&!ks.password&&!is.search&&!is.hash&&ks.hash===""
   &&issuer.replace(/\/$/,"")===issuer && ks.pathname.length>1;
 }catch{return false}
}
function createOidcVerifier({issuer,audience,jwksUrl,fetcher=fetch,clock=()=>Date.now()}){
 if(!validConfig({issuer,audience,jwksUrl}))throw Error("Invalid pinned OIDC configuration");
 let keys=[],expires=0,loading=null;
 async function refresh(){
  if(loading)return loading;
  loading=(async()=>{
   const controller=new AbortController();
   const timeout=setTimeout(()=>controller.abort(),4000);
   try{
    const response=await fetcher(jwksUrl,{signal:controller.signal,redirect:"error",
      headers:{"accept":"application/json"}});
    if(!response.ok)throw Error("jwks_unavailable");
    const body=await response.text();
    if(body.length>MAX_JWKS_BYTES)throw Error("jwks_too_large");
    const parsed=JSON.parse(body);
    if(!parsed||!Array.isArray(parsed.keys)||parsed.keys.length>64)throw Error("invalid_jwks");
    keys=parsed.keys.filter(k=>k&&k.kty==="RSA" && typeof k.kid==="string"
      && k.kid.length<=128 && (!k.use||k.use==="sig") && (!k.alg||k.alg==="RS256"));
    expires=clock()+300000;
    return keys;
   }catch{throw Error("jwks_unavailable")}finally{clearTimeout(timeout)}
  })();
  try{return await loading}finally{loading=null}
 }
 async function verifyToken(token){
  if(typeof token!=="string"||token.length>MAX_TOKEN_BYTES||token.length<40)throw Error("invalid_token");
  const parts=token.split(".");
  if(parts.length!==3||!parts.every(s=>VALID64.test(s)))throw Error("invalid_token");
  const [header,payload,signature]=parts;
  const h=decodeSegment(header);
  if(h.alg!=="RS256"||typeof h.kid!=="string"||h.kid.length>128||!h.kid||h.crit||h.jku||h.jwk)
   throw Error("invalid_token");
  if(clock()>=expires)await refresh();
  let jwk=keys.find(k=>k.kid===h.kid);
  if(!jwk){await refresh();jwk=keys.find(k=>k.kid===h.kid)}
  if(!jwk)throw Error("unknown_key");
  let ok=false;
  try{ok=verify("RSA-SHA256",Buffer.from(header+"."+payload),createPublicKey({key:jwk,format:"jwk"}),Buffer.from(signature,"base64url"))}
  catch{throw Error("invalid_token")}
  if(!ok)throw Error("invalid_token");
  const c=decodeSegment(payload),now=Math.floor(clock()/1000),skew=60;
  if(c.iss!==issuer||!(c.aud===audience||(Array.isArray(c.aud)&&c.aud.includes(audience)))||
   typeof c.sub!=="string"||c.sub.length<1||c.sub.length>256||
   !Number.isSafeInteger(c.exp)||c.exp<=now-skew||
   !Number.isSafeInteger(c.iat)||c.iat>now+skew||
   (c.nbf!==undefined&&(!Number.isSafeInteger(c.nbf)||c.nbf>now+skew))||
   (Array.isArray(c.aud)&&c.aud.length>1&&c.azp!==audience))
   throw Error("invalid_claims");
  return Object.freeze({issuer:c.iss,subject:c.sub,expiresAt:c.exp});
 }
 return {verifyToken,refresh};
}
module.exports={createOidcVerifier,validConfig};
