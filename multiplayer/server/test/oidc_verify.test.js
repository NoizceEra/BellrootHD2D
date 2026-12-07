"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {generateKeyPairSync,sign}=require("node:crypto");
const {createOidcVerifier,validConfig}=require("../oidc_verify");
const issuer="https://auth.example.test",audience="bellroot-world";
const jwksUrl="https://auth.example.test/.well-known/jwks.json";
const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"test-rsa",alg:"RS256",use:"sig"};
const clock=()=>Date.UTC(2026,11,7,21);
function jwt(claims,header={alg:"RS256",kid:"test-rsa",typ:"JWT"}){
 const encode=value=>Buffer.from(JSON.stringify(value)).toString("base64url");
 const data=encode(header)+"."+encode(claims);
 return data+"."+sign("RSA-SHA256",Buffer.from(data),privateKey).toString("base64url");
}
const now=Math.floor(clock()/1000),base={iss:issuer,aud:audience,sub:"user-123",iat:now,exp:now+1800};
function verifier(){
 let calls=0;
 const instance=createOidcVerifier({issuer,audience,jwksUrl,clock,
  fetcher:async()=>{calls++;return {ok:true,text:async()=>JSON.stringify({keys:[jwk]})}}});
 return {instance,getCalls:()=>calls};
}
test("only explicitly pinned HTTPS identity provider config is accepted",()=>{
 assert(validConfig({issuer,audience,jwksUrl}));
 assert(!validConfig({issuer:"http://auth.example.test",audience,jwksUrl}));
 assert(!validConfig({issuer,audience,jwksUrl:"http://127.0.0.1/jwks"}));
 assert(!validConfig({issuer,audience:"",jwksUrl}));
});
test("OIDC RS256 validates signature, issuer, audience, expiry and caches keys",async()=>{
 const {instance,getCalls}=verifier();
 const result=await instance.verifyToken(jwt(base));
 assert.deepEqual(result,{issuer,subject:"user-123",expiresAt:base.exp});
 await instance.verifyToken(jwt({...base,sub:"user-456"}));
 assert.equal(getCalls(),1);
 await assert.rejects(instance.verifyToken(jwt({...base,iss:"https://evil.example"})),/invalid_claims/);
 await assert.rejects(instance.verifyToken(jwt({...base,aud:"another-app"})),/invalid_claims/);
 await assert.rejects(instance.verifyToken(jwt({...base,exp:now-100})),/invalid_claims/);
 await assert.rejects(instance.verifyToken(jwt({...base,iat:now+300})),/invalid_claims/);
 await assert.rejects(instance.verifyToken(jwt({...base,aud:["bellroot-world","other-app"],azp:"other-app"})),/invalid_claims/);
 await assert.rejects(instance.verifyToken(jwt(base,{alg:"none",kid:"test-rsa"})),/invalid_token/);
 await assert.rejects(instance.verifyToken(jwt(base,{alg:"RS256",kid:"wrong"})),/unknown_key/);
 const signed=jwt(base).split(".");
 const changedSig=(signed[2][0]==="A"?"B":"A")+signed[2].slice(1);
 await assert.rejects(instance.verifyToken(signed[0]+"."+signed[1]+"."+changedSig),/invalid_token/);
});
test("JWKS errors reject authentication without falling back to unsigned token",async()=>{
 const v=createOidcVerifier({issuer,audience,jwksUrl,clock,fetcher:async()=>({ok:false,status:503})});
 await assert.rejects(v.verifyToken(jwt(base)),/jwks_unavailable/);
});
