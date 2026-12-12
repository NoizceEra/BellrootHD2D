"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {spawn}=require("node:child_process"),http=require("node:http");
const {generateKeyPairSync,sign}=require("node:crypto");
const fs=require("node:fs"),path=require("node:path"),{tmpdir}=require("node:os");
const {newDb,DataType}=require("pg-mem"),{WebSocket}=require("ws");
const {startWorldPresence}=require("../world_presence");
const {createWorldRepository}=require("../world_repository");
const {createOidcVerifier}=require("../oidc_verify");
const {createUnderrootCandidateAdapter,createUnderrootCandidateController}=require("../underroot_presence_candidate");
const {PROTOCOL}=require("../underroot_travel_candidate");
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
const socket=process.env.UR_QA_SOCKET,user=process.env.UR_QA_USER;
const enabled=typeof socket==="string"&&/^\/tmp\/bellroot-ur24\.[a-zA-Z0-9]+\/socket$/.test(socket)&&/^[a-zA-Z0-9_-]+$/.test(user||"");
const literal=v=>"convert_from(decode('"+Buffer.from(String(v)).toString("hex")+"','hex'),'UTF8')";
function psql(statement,worker=true){
 if(!enabled)throw Error("isolated socket required");
 return new Promise((resolve,reject)=>{
  const child=spawn("wsl.exe",["-d","Ubuntu","--exec","/usr/lib/postgresql/16/bin/psql","-X","-qAt","-v","ON_ERROR_STOP=1","-h",socket,"-p","55521","-U",user,"-d","postgres"],{windowsHide:true});
  let out="",err="";
  const timeout=setTimeout(()=>{child.kill();reject(Error("fixture query timeout"))},12000);
  child.stdout.on("data",x=>out+=x);child.stderr.on("data",x=>err+=x);
  child.once("error",e=>{clearTimeout(timeout);reject(e)});
  child.once("close",code=>{clearTimeout(timeout);if(code===0)resolve(out.trim());else reject(Error("fixture SQL failed: "+err.slice(0,300)))});
  child.stdin.end((worker?"SET ROLE travel_worker;\n":"")+statement+"\n");
 });
}
// A deliberately narrow test-only bridge; all values hex-encoded and fixed casts.
// Production candidate adapter uses ordinary parameterized pg queries.
const bridge={async query(sql,args){
 const calls={
  "SELECT travel_qa.snapshot($1,$2) AS result":["snapshot",["text","text"]],
  "SELECT travel_qa.travel($1,$2,$3,$4,$5::jsonb) AS result":["travel",["text","text","text","text","jsonb"]],
  "SELECT travel_qa.step($1,$2,$3,$4,$5,$6,$7) AS result":["step",["text","text","text","bigint","float8","float8","integer"]]
 };
 const call=calls[sql];if(!call||args.length!==call[1].length)throw Error("unexpected fixture query");
 const values=args.map((x,i)=>literal(x)+"::"+call[1][i]);
 return {rows:[{result:JSON.parse(await psql("SELECT travel_qa."+call[0]+"("+values.join(",")+");"))}]};
}};
function repository(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.none(fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,""));
 const {Pool}=db.adapters.createPg();return createWorldRepository(new Pool());
}
function auth(){
 const issuer="https://underroot-qa.invalid",audience="bellroot-qa";
 const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048});
 const jwk={...publicKey.export({format:"jwk"}),kid:"fixture",alg:"RS256",use:"sig"};
 let time=Date.now();
 const verifier=createOidcVerifier({issuer,audience,jwksUrl:issuer+"/jwks",clock:()=>time,fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
 const token=(sub,ttl=300)=>{
  const encode=o=>Buffer.from(JSON.stringify(o)).toString("base64url");
  const body=encode({alg:"RS256",kid:"fixture",typ:"JWT"})+"."+encode({iss:issuer,aud:audience,sub,iat:Math.floor(time/1000)-180,exp:Math.floor(time/1000)+ttl});
  return body+"."+sign("RSA-SHA256",Buffer.from(body),privateKey).toString("base64url");
 };
 return {issuer,verifier,token,now:()=>time,advance:ms=>time+=ms};
}
async function connection(url){
 const ws=new WebSocket(url),messages=[];
 ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 await new Promise((r,j)=>{ws.once("open",r);ws.once("error",j)});
 async function wait(pred){
  const deadline=Date.now()+18000;
  while(Date.now()<deadline){const i=messages.findIndex(pred);if(i>=0)return messages.splice(i,1)[0];await sleep(15)}
  throw Error("missing fixture event: "+JSON.stringify(messages.slice(-5)));
 }
 const send=msg=>ws.send(JSON.stringify(msg));
 const request=async msg=>{send(msg);return wait(x=>x.type==="underroot_result"&&x.action===msg.type)};
 return {ws,send,wait,request,messages};
}
test("selected-world account binds real PostgreSQL expedition state, movement and reconnect",{skip:!enabled,timeout:process.env.UR_QA_COMPANION_PAIR==="1"||process.env.UR_QA_VAULT_NATIVE==="1"?240000:150000},async()=>{
 const pooled=process.env.UR_QA_POOLED==="1";
 const pool=pooled?new (require("pg").Pool)({host:"127.0.0.1",port:55521,user:"ur_fixture",password:process.env.UR_POOL_PASSWORD,database:"postgres",max:6,connectionTimeoutMillis:5000,statement_timeout:12000}):null;
 const repo=pool?createWorldRepository(pool):repository(),idp=auth(),adapter=createUnderrootCandidateAdapter(pool||bridge,{exchange:pooled,economy:pooled,companions:pooled&&process.env.UR_QA_COMPANION_PAIR==="1",vault:pooled&&process.env.UR_QA_VAULT_PAIR==="1"});
 const controller=createUnderrootCandidateController(adapter,{now:idp.now});
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository:repo,oidcVerifier:idp.verifier,signingKey:"isolated-wave24-world-test-signing-key",underrootCandidate:controller});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 const clients=[];
 let checks=0;
 function check(label,condition){a.ok(condition,label);checks++;console.log("PASS "+label)}
 async function connect(){const c=await connection("ws://127.0.0.1:"+server.address().port+"/world");clients.push(c);return c}
 const snap={type:"underroot_snapshot",protocol:PROTOCOL};
 const travel=(target,revision,requestId)=>({type:"underroot_travel",target,revision,requestId});
 async function login(c,sub,cap=true){
  c.send({type:"join",name:"TestFrog",class_id:"bow",movement_protocol:"input_v1",oidc_token:idp.token(sub),...(cap?{underroot_qa:PROTOCOL}:{})});
  const welcome=await c.wait(m=>m.type==="welcome");await c.wait(m=>m.type==="account_ready");return welcome;
 }
 async function create(c,handle){
  c.send({type:"character_create",handle,calling:"bow"});
  return (await c.wait(m=>m.type==="character_created")).character;
 }
 async function select(c,id){
  c.send({type:"character_select",character_id:id});
  return c.wait(m=>m.type==="character_selected"&&m.character.character_id===id);
 }
 async function seed(account,char,instance,memory){
  await psql("INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter,memory) VALUES("+[char,account,instance].map(literal).join(",")+",0,'underroot_archive',966,400,true,"+literal(JSON.stringify(memory))+"::jsonb);",false);
 }
  async function runNative(subject,character,expectedPeer=null,barter=false,mode=null){
   const dir=fs.mkdtempSync(path.join(tmpdir(),"bellroot-pg-world-native-"));
   try{
    const file=path.join(dir,"fixture.json");
    const config={url:"ws://127.0.0.1:"+server.address().port+"/world",token:idp.token(subject),character};
    if(expectedPeer)config.peer=expectedPeer;if(mode)config.mode=mode;
    fs.writeFileSync(file,JSON.stringify(config));
   const out=await new Promise((resolve,reject)=>{
    const child=spawn(process.env.GODOT_QA_BIN,["--headless",...(["refuge-pair","companion-pair","vault-pair"].includes(mode)?["--max-fps","30"]:[]),"--path",path.resolve(__dirname,"../../.."),"--script",mode==="vault-pair"?"res://tools/underroot_vault_pair.gd":mode==="companion-pair"?"res://tools/underroot_companion_pair.gd":mode==="refuge-pair"?"res://tools/underroot_refuge_pair.gd":mode?"res://tools/underroot_pg_economy_native.gd":barter?"res://tools/underroot_pg_barter_native.gd":"res://tools/underroot_pg_world_native.gd","--quit-after","7200","--","--qa-underroot-charter","--qa-underroot-routes","--qa-underroot-live-client"],{env:{...process.env,BELLROOT_QA_FIXTURE:file,BELLROOT_QA_SAVE_ROOT:dir,BELLROOT_WORLD_URL:""},windowsHide:true});
    let log="";
    child.stdout.on("data",x=>log+=x);child.stderr.on("data",x=>log+=x);
    const timer=setTimeout(()=>{console.log(log.trim());child.kill();reject(Error("native probe timeout"))},mode==="vault-pair"?155000:mode==="companion-pair"?210000:mode==="refuge-pair"?125000:mode==="forge"?75000:45000);
    child.once("error",e=>{clearTimeout(timer);reject(e)});
    child.once("close",code=>{clearTimeout(timer);resolve({code,log})});
   });
    console.log(out.log.trim());
    return out.code===0&&(mode==="vault-pair"?/NATIVE_VAULT_PAIR [0-9]+ checks, 0 failures/:mode==="companion-pair"?/NATIVE_COMPANION_PAIR [0-9]+ checks, 0 failures/:mode==="refuge-pair"?/NATIVE_REFUGE_PAIR 31 checks, 0 failures/:mode?/NATIVE_PG_ECONOMY (8|14) checks, 0 failures/:barter?/NATIVE_PG_BARTER 24 checks, 0 failures/:/NATIVE_PG_WORLD_PRESENCE 13 checks, 0 failures/).test(out.log);
   }finally{fs.rmSync(dir,{recursive:true,force:true})}
  }
  async function exerciseEconomy(aid){
   const spec=JSON.parse(fs.readFileSync(path.join(__dirname,"../content/underroot_economy_candidate.json"),"utf8"));
   const ga=await repo.ensureAccount(idp.issuer,"economy"),gc=await repo.createCharacter(ga,"EconomyNative","bow");
   await seed(ga,gc.character_id,"world-economy",[]);
   const place=async(region,site,char=gc.character_id)=>{
    const [x,z]=spec.sites[region][site];
    await psql("UPDATE travel_qa.characters SET region="+literal(region)+",x="+x+",z="+z+" WHERE character_id="+literal(char)+";",false);
   };
   const action=(revision,action,target,requestId="e"+revision,account=ga,character=gc.character_id,instance="world-economy")=>adapter.economy(account,character,instance,{revision,action,target,requestId});
   await place("underroot_accord","forge");
   check("craft before lantern quest denied",(await action(0,"craft","ratchet_bow")).code==="quest_required");
   check("forge before witnesses denied",(await action(0,"visit","forge")).code==="unavailable");
   await place("underroot_accord","marl");
   check("first witnessed quest",(await action(0,"visit","marl")).economy.done.includes("accord_witness"));
   check("same visit receipt replay",(await action(0,"visit","marl")).replayed===true);
   await place("underroot_accord","rook");
   check("second witnessed quest",(await action(1,"visit","rook")).economy.done.includes("rat_testimony"));
   await place("underroot_lumenwater","spring");
   if(process.env.UR_QA_SQL_ONLY==="1"||process.env.UR_QA_FORGE_ONLY==="1"){
    const out=await action(2,"visit","spring");
    check("database spring yield and quest",out.ok&&out.supplies.reed_fibre===3&&out.supplies.lantern_resin===2&&out.economy.done.includes("lumen_sample"));
   }else check("actual native gathers at spring",await runNative("economy",gc.character_id,null,false,"gather"));
   await place("underroot_archive","salvage");
   const salvage=await action(3,"visit","salvage");
   check("actual catalog salvage yields",salvage.ok&&salvage.supplies.brass_fragment===3&&salvage.supplies.spring_coil===2);
   check("no salvage farming",(await action(4,"visit","salvage")).code==="unavailable");
   await place("underroot_accord","forge");
   if(process.env.UR_QA_SQL_ONLY==="1"){
    check("database quest lantern crafted",(await action(4,"visit","forge")).supplies.accord_lantern===1);
    check("database bow crafted",(await action(5,"craft","ratchet_bow")).supplies.ratchet_bow===1);
    check("database bow equipped",(await action(6,"equip","ratchet_bow")).economy.equipped.weapon==="ratchet_bow");
    check("database bow unequipped",Object.keys((await action(7,"unequip","weapon")).economy.equipped).length===0);
   }else check("actual native workbench crafts and equips",await runNative("economy",gc.character_id,null,false,"forge"));
   const crafted=await adapter.snapshot(ga,gc.character_id);
   check("both crafted items persist",crafted.revision===8&&crafted.supplies.ratchet_bow===1&&crafted.supplies.accord_lantern===1&&crafted.supplies.reed_fibre===0);
   check("duplicate craft denied",(await action(8,"craft","ratchet_bow")).code==="unavailable");
   check("remote site denied",(await action(8,"visit","salvage")).code==="out_of_range");
   check("other account denied",(await action(8,"equip","ratchet_bow","other",aid)).code==="unauthorized");
   check("other instance denied",(await action(8,"equip","ratchet_bow","other",ga,gc.character_id,"wrong")).code==="unauthorized");
   check("missing owned item denied",(await action(8,"equip","hollow_maul")).code==="unavailable");
   check("equip replay no duplication",(await action(8,"equip","ratchet_bow")).ok&&(await action(8,"equip","ratchet_bow")).replayed===true);
   await place("underroot_archive","machine");
   check("machine quest gated by crafted lantern",(await action(9,"visit","machine")).economy.done.includes("machine_record"));
   await place("underroot_accord","marl");
   check("six main survey quests complete",(await action(10,"visit","marl")).economy.done.length===6);
   check("no repeated quest",(await action(11,"visit","marl")).code==="unavailable");
   // Fixture-only ingredients test every original recipe, exact resource conservation and compatibility.
   const ca2=await repo.ensureAccount(idp.issuer,"recipes"),cc=await repo.createCharacter(ca2,"RecipeSurvey","bow");
   await seed(ca2,cc.character_id,"world-recipes",[]);
   await place("underroot_accord","forge",cc.character_id);
   await psql("INSERT INTO travel_qa.supplies(character_id,pearl,resin,rootglass,fibre,extra,done) VALUES("+literal(cc.character_id)+",100,100,100,100,"+literal(JSON.stringify({brass_fragment:100,memory_thread:100,bone_dust:100,spring_coil:100}))+"::jsonb,"+literal(JSON.stringify(["lantern_craft"]))+"::jsonb);",false);
   const act=(revision,action,target,requestId="recipe"+revision)=>adapter.economy(ca2,cc.character_id,"world-recipes",{revision,action,target,requestId});
   let rev=0;
   for(const [item,cost] of Object.entries(spec.recipes)){
    const before=await adapter.snapshot(ca2,cc.character_id);
    const out=await act(rev,"craft",item);
    check("exact recipe conservation "+item,out.ok&&out.revision===rev+1&&out.supplies[item]===1&&Object.entries(cost).every(([k,n])=>out.supplies[k]===before.supplies[k]-n));
    rev++;
   }
   check("every recipe recorded",(await adapter.snapshot(ca2,cc.character_id)).economy.crafted.length===13);
   check("wrong class equipment denied",(await act(rev,"equip","hollow_maul")).code==="unavailable");
   const race2=await Promise.all([act(rev,"equip","ratchet_bow","equipA"),act(rev,"equip","ratchet_bow","equipB")]);
   check("concurrent equipment CAS",race2.filter(x=>x.ok).length===1&&race2.filter(x=>x.code==="stale_revision").length===1);
   rev++;
   await psql("CREATE FUNCTION travel_qa.fail_economy() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'economy rollback'; END $$; CREATE TRIGGER fail_economy BEFORE INSERT ON travel_qa.economy_receipts FOR EACH ROW EXECUTE FUNCTION travel_qa.fail_economy();",false);
   await a.rejects(act(rev,"unequip","weapon"),/economy rollback/);
   const restored=await adapter.snapshot(ca2,cc.character_id);
   check("equipment transaction rollback",restored.revision===rev&&restored.economy.equipped.weapon==="ratchet_bow");
   await psql("DROP TRIGGER fail_economy ON travel_qa.economy_receipts;",false);
   check("retry equipment succeeds",(await act(rev,"unequip","weapon")).ok);
   await a.rejects(pool.query("UPDATE travel_qa.economy_contract SET spec='{}'"),/permission denied/);
   checks++;console.log("PASS contract immutable to worker");
   check("normal economy untouched by crafting",(await pool.query("SELECT count(*)::int AS n FROM public.character_inventory")).rows[0].n===0);
  }
 try{
  await new Promise(r=>server.listen(0,"127.0.0.1",r));
  if(process.env.UR_QA_VAULT_PAIR==="1"){
   a.ok(pool,"pooled mode required");
   const pair=[],memory=["boot","accord_ledger","memorial_register","annex_index"],instance="vault-pair";
   for(const [sub,handle] of [["vault_a","VaultAlpha"],["vault_b","VaultBeta"],["vault_c","VaultOutsider"]]){
    const account=await repo.ensureAccount(idp.issuer,sub),character=await repo.createCharacter(account,handle,"bow");
    await seed(account,character.character_id,sub==="vault_c"?"vault-other":instance,memory);
    await psql("UPDATE travel_qa.characters SET region='underroot_vault',x=1138,z=405 WHERE character_id="+literal(character.character_id)+";",false);
    pair.push({sub,account,character:character.character_id,revision:0});
   }
   await psql("INSERT INTO travel_qa.vault_runs(instance_id,expires_at) VALUES('vault-pair',now()+interval '1 hour'); INSERT INTO travel_qa.vault_members(instance_id,account_id,character_id) VALUES "+pair.slice(0,2).map(p=>"('vault-pair',"+literal(p.account)+","+literal(p.character)+")").join(",")+";",false);
   if(process.env.UR_QA_VAULT_NATIVE==="1"){
    const active=pair.slice(0,2);
    for(const p of active)await psql("UPDATE travel_qa.characters SET region='underroot_annex',x=1066,z=400 WHERE character_id="+literal(p.character)+";",false);
    const handles=["VaultAlpha","VaultBeta"];
    const results=await Promise.allSettled(active.map((p,i)=>runNative(p.sub,p.character,handles[1-i],false,"vault-pair")));
    console.log("NATIVE_VAULT_PAIR_RESULTS",JSON.stringify(results));
    check("both signed native clients walk entry combat reward return",results.every(r=>r.status==="fulfilled"&&r.value===true));
    for(const p of active){
     const state=await adapter.snapshot(p.account,p.character);
     check("actual server return "+p.sub,state.ok&&state.region==="underroot_annex"&&state.revision>10);
     const out=await adapter.vault(p.account,p.character,instance,{revision:state.revision,requestId:"after_return",operation:"state",target:""});
     check("durable contributed claim "+p.sub,out.ok&&out.vault_state.stage===3&&out.vault_state.claimed&&out.vault_state.contribution>0);
     check("exact one receipt "+p.sub,Number(await psql("SELECT count(*) FROM travel_qa.vault_claims WHERE character_id="+literal(p.character)+";",false))===1);
    }
    check("exact two rewards",await psql("SELECT count(*)||':'||sum(quantity) FROM travel_qa.vault_claims;",false)==="2:2");
    check("normal inventory untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_inventory")).rows[0].n===0);
    check("normal quests untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_quests WHERE quest_id LIKE 'underroot%'")).rows[0].n===0);
    console.log("PG_NATIVE_VAULT_PAIR "+checks+" checks, 0 failures");
    return;
   }
   let rid=0;
   async function join(p){
    p.client=await connect();
    p.client.send({type:"join",name:"VaultFrog",class_id:"bow",movement_protocol:"input_v1",oidc_token:idp.token(p.sub),underroot_qa:PROTOCOL,underroot_qa_exclusive:true});
    const w=await p.client.wait(m=>m.type==="welcome");
    check("negotiated private vault "+p.sub,w.features.includes("underroot_qa_vault_v1"));
    await p.client.wait(m=>m.type==="account_ready");
    await select(p.client,p.character);
    const out=await p.client.request(snap);
    check("authenticated snapshot "+p.sub,out.ok&&out.region==="underroot_vault");
    p.revision=out.revision;
   }
   async function act(p,operation,target="",packet=null){
    const msg=packet||{type:"underroot_vault",revision:p.revision,requestId:"v"+(++rid),operation,target};
    const out=await p.client.request(msg);
    if(out.ok)p.revision=out.revision;
    return out;
   }
   for(const p of pair)await join(p);
   const [A,B,C]=pair;
   check("outsider isolated",!(await act(C,"state")).ok);
   check("initial state",(await act(A,"state")).vault_state.hp===48);
   check("first consent",(await act(A,"consent")).vault_state.consented);
   check("solo strike denied",(await act(A,"strike","vault_listener")).code==="consent_required");
   check("second consent",(await act(B,"consent")).vault_state.ready);
   check("early claim denied",(await act(B,"claim")).code==="ineligible");
   const first={type:"underroot_vault",revision:A.revision,requestId:"first_strike",operation:"strike",target:"vault_listener"};
   let out=await act(A,"strike","vault_listener",first);
   check("real damage committed",out.ok&&out.vault_state.hp===38&&out.vault_state.contribution===1);
   out=await act(A,"strike","vault_listener",first);
   check("strike replay idempotent",out.replayed===true&&out.vault_state.hp===38);
   check("forged damage rejected",(await act(A,"strike","vault_listener",{...first,requestId:"forged",damage:999})).code==="invalid_request");
   const stageTargets=["vault_listener","vault_relay","vault_custodian"],pos=[[1138,405],[1150,405],[1162,396]];
   for(let stage=0;stage<3;stage++){
    for(const p of [A,B])await psql("UPDATE travel_qa.characters SET x="+pos[stage][0]+",z="+pos[stage][1]+" WHERE character_id="+literal(p.character)+";",false);
    let state=(await act(A,"state")).vault_state;
    for(let i=0;state.stage===stage&&i<20;i++){
     const p=i%2===0?B:A;
     await sleep(360);
     const hit=await act(p,"strike",stageTargets[stage]);
     if(!hit.ok){if(hit.code==="attack_cooldown")continue;throw Error(JSON.stringify(hit));}
     state=hit.vault_state;
    }
    check("durable stage "+stage,state.stage===stage+1);
    if(stage===0){A.client.ws.close();await sleep(150);await join(A);check("reconnect preserves stage",(await act(A,"state")).vault_state.stage===1);}
   }
   for(const p of [A,B]){
    const claim=await act(p,"claim");
    check("eligible reward "+p.sub,claim.ok&&claim.vault_state.claimed);
    check("duplicate payout denied "+p.sub,(await act(p,"claim")).code==="already_claimed");
   }
   check("exact two durable rewards",await psql("SELECT count(*)||':'||sum(quantity) FROM travel_qa.vault_claims;",false)==="2:2");
   check("normal inventory untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_inventory")).rows[0].n===0);
   await psql("UPDATE travel_qa.vault_runs SET expires_at=now()-interval '1 second' WHERE instance_id='vault-pair';",false);
   check("expired state survives",(await act(A,"state")).vault_state.expired);
   check("expired mutation denied",(await act(A,"claim")).code==="expired");
   console.log("PG_VAULT_PAIR "+checks+" checks, 0 failures");
   return;
  }
  if(process.env.UR_QA_COMPANION_PAIR==="1"){
   a.ok(pool,"pooled mode required");
   const pair=[];
   for(const [subject,handle,eligible] of [["companion_a","CompanionA",true],["companion_b","CompanionB",false]]){
    const account=await repo.ensureAccount(idp.issuer,subject),character=await repo.createCharacter(account,handle,"bow");
    await seed(account,character.character_id,"world-companion-pair",[]);
    await psql("UPDATE travel_qa.characters SET region='underroot_lumenwater',x="+(eligible?750:755)+",z="+(eligible?400:409)+" WHERE character_id="+literal(character.character_id)+";",false);
    pair.push({subject,handle,account,character:character.character_id,eligible});
   }
   const results=await Promise.allSettled(pair.map(p=>runNative(p.subject,p.character,p.eligible?"eligible":"ineligible",false,"companion-pair")));
   console.log("COMPANION_PAIR_RESULTS",JSON.stringify(results));
   check("both signed native clients complete actual discovery journey",results.every(r=>r.status==="fulfilled"&&r.value===true));
   for(const c of pair){
    const snap=await adapter.snapshot(c.account,c.character);
    const out=await adapter.companion(c.account,c.character,"world-companion-pair",{revision:snap.revision,requestId:"reconnect",operation:"state",target:""});
    check("durable account-scoped receipt "+c.handle,out.ok&&out.companion_state.owned.length===(c.eligible?2:0)&&out.companion_state.observations.length===(c.eligible?10:1));
    check("movement really committed "+c.handle,c.eligible?snap.revision>12:snap.revision===1);
    const receiptCount=Number(await psql("SELECT count(*) FROM travel_qa.companion_receipts WHERE character_id="+literal(c.character)+";",false));
    check("exact mutation receipts "+c.handle,receiptCount===(c.eligible?12:1));
   }
   check("normal inventory untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_inventory")).rows[0].n===0);
   check("normal quest ownership untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_quests WHERE quest_id LIKE 'underroot%'")).rows[0].n===0);
   console.log("PG_COMPANION_PAIR "+checks+" checks, 0 failures");
   return;
  }
  if(process.env.UR_QA_REFUGE_PAIR==="1"){
   a.ok(pool,"pooled mode required");
   const pair=[];
   for(const [subject,handle] of [["refuge_a","RefugeA"],["refuge_b","RefugeB"]]){
    const account=await repo.ensureAccount(idp.issuer,subject),character=await repo.createCharacter(account,handle,"bow");
    await seed(account,character.character_id,"world-refuge-pair",[]);
    await psql("UPDATE travel_qa.characters SET region='underroot_landing',x=666,z=300 WHERE character_id="+literal(character.character_id)+"; INSERT INTO travel_qa.supplies(character_id,pearl,rootglass) VALUES("+literal(character.character_id)+",2,1);",false);
    pair.push({subject,handle,account,character:character.character_id});
   }
   const results=await Promise.allSettled(pair.map((p,i)=>runNative(p.subject,p.character,pair[1-i].handle,false,"refuge-pair")));
   console.log("REFUGE_PAIR_RESULTS",JSON.stringify(results));
   check("both actual native clients finish supported Refuge journey",results.every(r=>r.status==="fulfilled"&&r.value===true));
   for(const c of pair){
    const out=await adapter.snapshot(c.account,c.character);
    check("returned authoritative landing "+c.handle,out.ok&&out.region==="underroot_landing"&&out.revision>2);
    check("exact persistent resupply "+c.handle,out.supplies.silt_pearl===1&&out.supplies.lantern_resin===1&&out.supplies.rootglass===0&&out.supplies.reed_fibre===1);
    check("stale route revision rejected after later movement "+c.handle,(await adapter.travel(c.account,c.character,"world-refuge-pair",travel("underroot_refuge",0,"new-stale"))).code==="stale_revision");
    const receipt=JSON.parse(await psql("SELECT jsonb_build_object('requestId',request_id,'revision',expected_revision)::text FROM travel_qa.receipts WHERE character_id="+literal(c.character)+" AND target='underroot_landing' ORDER BY expected_revision DESC LIMIT 1;",false));
    const request=travel("underroot_landing",receipt.revision,receipt.requestId);
    const replay=await adapter.travel(c.account,c.character,"world-refuge-pair",request);
    check("actual return receipt replay is idempotent "+c.handle,replay.ok&&replay.replayed===true&&replay.revision===out.revision&&replay.region===out.region&&replay.supplies.silt_pearl===1);
    check("altered return receipt denied "+c.handle,(await adapter.travel(c.account,c.character,"world-refuge-pair",{...request,target:"underroot_refuge"})).code==="request_id_conflict");
   }
   check("normal inventory untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_inventory")).rows[0].n===0);
   console.log("PG_REFUGE_PAIR "+checks+" checks, 0 failures");
   return;
  }
  if(process.env.UR_QA_REFUGE_ONLY==="1"){
   a.ok(pool,"pooled mode required");
   const ea=await repo.ensureAccount(idp.issuer,"refuge"),ec=await repo.createCharacter(ea,"BarterNative","bow");
   await seed(ea,ec.character_id,"world-refuge",[]);
   await psql("UPDATE travel_qa.characters SET region='underroot_refuge',x=750,z=296.7 WHERE character_id="+literal(ec.character_id)+"; INSERT INTO travel_qa.supplies(character_id,pearl,rootglass) VALUES("+literal(ec.character_id)+",2,1);",false);
   check("actual native Refuge services and both barter offers",await runNative("refuge",ec.character_id,null,true));
   const after=await adapter.snapshot(ea,ec.character_id);
   check("persistent exact supply balances",after.ok&&after.revision===2&&after.supplies.silt_pearl===1&&after.supplies.lantern_resin===1&&after.supplies.rootglass===0&&after.supplies.reed_fibre===1);
   check("repeat exchange denied",(await adapter.exchange(ea,ec.character_id,"world-refuge",{revision:2,requestId:"repeat",offer:"resin"})).code==="unavailable");
   check("wrong instance denied",(await adapter.exchange(ea,ec.character_id,"other",{revision:2,requestId:"foreign",offer:"resin"})).code==="unauthorized");
   const outsider=await repo.ensureAccount(idp.issuer,"refuge-outsider");
   check("wrong owner denied",(await adapter.exchange(outsider,ec.character_id,"world-refuge",{revision:2,requestId:"foreign",offer:"fibre"})).code==="unauthorized");
   await psql("UPDATE travel_qa.characters SET x=734,z=300 WHERE character_id="+literal(ec.character_id)+";",false);
   check("remote exchange denied",(await adapter.exchange(ea,ec.character_id,"world-refuge",{revision:2,requestId:"remote",offer:"fibre"})).code==="out_of_range");
   check("normal inventory untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_inventory")).rows[0].n===0);
   console.log("PG_REFUGE_FOCUSED "+checks+" checks, 0 failures");
   return;
  }
  if(process.env.UR_QA_ECONOMY_ONLY==="1"){
   a.ok(pool,"pooled mode required");
   const outsider=await repo.ensureAccount(idp.issuer,"economy-outsider");
   await exerciseEconomy(outsider);
   console.log((process.env.UR_QA_SQL_ONLY==="1"?"PG_ECONOMY_SQL_ONLY ":process.env.UR_QA_FORGE_ONLY==="1"?"PG_ECONOMY_FORGE_ONLY ":"PG_ECONOMY_FOCUSED ")+checks+" checks, 0 failures");
   return;
  }
  const A=await connect(),B=await connect(),guest=await connect(),bad=await connect();
  guest.send({type:"join",name:"GuestFrog",class_id:"bow",underroot_qa:PROTOCOL});
  check("guest capability absent",!(await guest.wait(m=>m.type==="welcome")).features.includes("underroot_qa_sidecar_v1"));
  check("guest denied",(await guest.request(snap)).code==="unauthorized");
  bad.send({type:"join",name:"FakeFrog",class_id:"bow",oidc_token:"forged",underroot_qa:PROTOCOL});
  check("forged OIDC denied",(await bad.wait(m=>m.type==="error")).code==="unauthorized");
  check("signed A capability",(await login(A,"a")).features.includes("underroot_qa_sidecar_v1"));
  await login(B,"b");
  check("unselected denied",(await A.request(snap)).code==="unauthorized");
  const ca=await create(A,"SurveyA"),cb=await create(B,"SurveyB");
  const aid=await repo.ensureAccount(idp.issuer,"a"),bid=await repo.ensureAccount(idp.issuer,"b");
  await seed(aid,ca.character_id,"world-A",["boot","accord_ledger","memorial_register","annex_index"]);
  await seed(bid,cb.character_id,"world-B",["boot"]);
  B.send({type:"character_select",character_id:ca.character_id});
  check("cross account selection denied",(await B.wait(m=>m.type==="error"&&m.code==="character_not_found")).code==="character_not_found");
  await select(A,ca.character_id);await select(B,cb.character_id);
  await sleep(150);
  check("snapshot required",(await A.request(travel("underroot_annex",0,"early"))).code==="snapshot_required");
  const [sa,sb]=await Promise.all([A.request(snap),B.request(snap)]);
  const aview=await A.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_archive");
  const bview=await B.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_archive");
  check("different instances never share actors",aview.players.length===0&&bview.players.length===0);
  check("bound selected A",sa.ok&&sa.characterId===ca.character_id&&sa.instanceId==="world-A");
  check("bound selected B",sb.ok&&sb.characterId===cb.character_id&&sb.instanceId==="world-B");
  check("spoof fields rejected",(await A.request({...travel("underroot_annex",0,"forged"),characterId:cb.character_id})).code==="invalid_request");
  const qa=travel("underroot_annex",0,"a1"),qb=travel("underroot_annex",0,"b1");
  const [ra,rb]=await Promise.all([A.request(qa),B.request(qb)]);
  await B.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_annex");
  check("concurrent A transition",ra.ok&&ra.region==="underroot_annex"&&ra.revision===1&&ra.position.x===1034);
  check("concurrent B transition",rb.ok&&rb.region==="underroot_annex"&&rb.instanceId==="world-B");
  check("current replay",(await A.request(qa)).replayed===true);
  await psql("UPDATE travel_qa.characters SET charter=false WHERE character_id="+literal(ca.character_id)+";",false);
  check("revoked charter cannot replay travel receipt",(await adapter.travel(aid,ca.character_id,"world-A",qa)).code==="locked_destination");
  await psql("UPDATE travel_qa.characters SET charter=true WHERE character_id="+literal(ca.character_id)+";",false);
  check("locked vault",(await B.request(travel("underroot_vault",1,"locked"))).code==="locked_destination");
  check("client coordinate denied",(await A.request({type:"underroot_input",revision:1,seq:1,dx:1,dz:0,x:1140})).code==="invalid_input");
  await sleep(250);
  const move=await A.request({type:"underroot_input",revision:1,seq:1,dx:1,dz:0});
  check("bounded server step",move.ok&&move.revision===2&&move.position.x>1034&&move.position.x<=1034.801);
  check("replayed movement denied",(await A.request({type:"underroot_input",revision:2,seq:1,dx:1,dz:0})).code==="stale_input");
  check("snapshot preserves movement sequence",(await A.request(snap)).revision===2);
  check("snapshot cannot reset replay sequence",(await A.request({type:"underroot_input",revision:2,seq:1,dx:1,dz:0})).code==="stale_input");
  check("old travel receipt denied after movement",(await A.request(qa)).code==="stale_revision");
  const bstate=await B.request(snap);check("B state unaffected",bstate.revision===1&&bstate.position.x===1034);
  // Sidecar is not actual world movement. Mainland coordinates remain bounded.
  const ack=await A.wait(m=>m.type==="position_ack");
  check("mainland unaffected",Math.abs(ack.x)<34&&Math.abs(ack.z)<34);
  await new Promise(r=>{A.ws.once("close",r);A.ws.close()});await sleep(200);
  const again=await connect();await login(again,"a");await select(again,ca.character_id);await sleep(150);
  const resumed=await again.request(snap);
  check("real PostgreSQL reconnect",resumed.ok&&resumed.revision===2&&resumed.position.x===move.position.x);
  check("stale revision rejected",(await again.request(travel("underroot_archive",1,"stale"))).code==="stale_revision");
  const back=await again.request(travel("underroot_archive",2,"back"));check("return",back.ok&&back.revision===3&&back.region==="underroot_archive");
  const other=await create(again,"SurveyAlt");await select(again,other.character_id);await sleep(150);
  check("switch cannot use old charter",(await again.request(snap)).code==="unauthorized");
  await select(again,ca.character_id);await sleep(150);
  check("selection epoch requires snapshot",(await again.request(travel("underroot_annex",3,"switch"))).code==="snapshot_required");
  check("reselect correct persistent state",(await again.request(snap)).revision===3);
  const C=await connect();await login(C,"c");
  const cc=await create(C,"SurveyPeer"),cid=await repo.ensureAccount(idp.issuer,"c");
  await seed(cid,cc.character_id,"world-B",["boot"]);
  await select(C,cc.character_id);await sleep(150);
  await C.request(snap);
  check("same instance different region hidden",(await C.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_archive")).players.length===0);
  const cgo=await C.request(travel("underroot_annex",0,"c1"));
  check("peer enters shared region",cgo.ok&&cgo.revision===1);
  const bnear=await B.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyPeer"));
  const cnear=await C.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyB"));
  check("mutual nearby avatars",bnear.players.length===1&&cnear.players.length===1);
  check("public avatar packet excludes account and character IDs",Object.keys(bnear.players[0]).sort().join(",")==="class_id,id,name,revision,x,z");
  await sleep(250);
  const cstep=await C.request({type:"underroot_input",revision:1,seq:1,dx:1,dz:0});
  const bmove=await B.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyPeer"&&p.revision===2));
  check("committed motion visible remotely",cstep.ok&&bmove.players[0].x===cstep.position.x);
  await C.request(travel("underroot_archive",2,"c2"));
  check("region departure removes avatar",(await B.wait(m=>m.type==="underroot_presence"&&m.players.length===0)).players.length===0);
  await C.request(travel("underroot_annex",3,"c3"));
  await B.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyPeer"));
  await new Promise(r=>{C.ws.once("close",r);C.ws.close()});
  check("disconnect removes actor",(await B.wait(m=>m.type==="underroot_presence"&&m.players.length===0)).players.length===0);
  const nativeAccount=await repo.ensureAccount(idp.issuer,"native");
  const nativeChar=await repo.createCharacter(nativeAccount,"NativeSurvey","bow");
  await seed(nativeAccount,nativeChar.character_id,"world-B",["boot"]);
  const nativeBefore=await repo.characterForAccount(nativeAccount,nativeChar.character_id);
  a.ok(process.env.GODOT_QA_BIN,"native executable required for rehearsal");
  check("native Godot via real world server and PostgreSQL",await runNative("native",nativeChar.character_id));
  check("native persisted movement",(await adapter.snapshot(nativeAccount,nativeChar.character_id)).revision===2);
  const nativeAfter=await repo.characterForAccount(nativeAccount,nativeChar.character_id);
  check("exclusive client does not overwrite mainland checkpoint",nativeAfter.pos_x===nativeBefore.pos_x&&nativeAfter.pos_z===nativeBefore.pos_z&&nativeAfter.region_id===nativeBefore.region_id);
  check("exclusive client never appears to mainland guest",!guest.messages.some(m=>m.type==="player_join"&&m.player.name==="NativeSurvey"));
  await psql("UPDATE travel_qa.characters SET charter=false WHERE character_id="+literal(nativeChar.character_id)+";",false);
  check("revoked charter denies snapshot",!(await adapter.snapshot(nativeAccount,nativeChar.character_id)).ok);
  await psql("UPDATE travel_qa.characters SET charter=true WHERE character_id="+literal(nativeChar.character_id)+";",false);
  check("database rejects oversized step",(await adapter.step(nativeAccount,nativeChar.character_id,"world-B",2,1,0,201)).code==="invalid_input");
  check("database rejects wrong owner",(await adapter.step(aid,nativeChar.character_id,"world-B",2,1,0,50)).code==="unauthorized");
  check("database rejects stale motion",(await adapter.step(nativeAccount,nativeChar.character_id,"world-B",1,1,0,50)).code==="stale_revision");
  // Place synthetic fixture just inside an authored wall, then request motion into it.
  await psql("UPDATE travel_qa.characters SET region='underroot_archive',x=969.45,z=400 WHERE character_id="+literal(nativeChar.character_id)+";",false);
  const wall=await adapter.step(nativeAccount,nativeChar.character_id,"world-B",2,1,0,200);
  check("authored wall blocks motion",wall.ok&&wall.position.x<=969.5&&wall.revision===2);
  for(const role of ["anon","authenticated"]){
   await a.rejects(psql("SET ROLE "+role+"; SELECT travel_qa.snapshot('a','b');",false),/fixture SQL failed/);checks++;console.log("PASS restricted snapshot "+role);
   await a.rejects(psql("SET ROLE "+role+"; SELECT travel_qa.step('a','b','c',0,1,0,50);",false),/fixture SQL failed/);checks++;console.log("PASS restricted step "+role);
  }
  const pair=[];
  for(const [subject,handle] of [["pair_a","PairSurveyA"],["pair_b","PairSurveyB"]]){
   const account=await repo.ensureAccount(idp.issuer,subject);
   const character=await repo.createCharacter(account,handle,"bow");
   await seed(account,character.character_id,"world-pair",["boot"]);
   pair.push({subject,handle,account,character:character.character_id});
  }
  const results=await Promise.allSettled(pair.map((p,i)=>runNative(p.subject,p.character,pair[1-i].handle)));
  check("two actual native gameplay clients share expedition",results.every(r=>r.status==="fulfilled"&&r.value===true));
  const persistent=await Promise.all(pair.map(p=>adapter.snapshot(p.account,p.character)));
  check("both real player movements persisted",persistent.every(r=>r.ok&&r.region==="underroot_annex"&&r.revision>=2&&r.position.x>1034));
  check("both real players excluded from mainland",!guest.messages.some(m=>m.type==="player_join"&&pair.some(p=>p.handle===m.player.name)));
  if(pool){
   check("real persisted account repository",(await pool.query("SELECT count(*)::int AS n FROM public.player_accounts")).rows[0].n>=5);
   const replayAccount=await repo.ensureAccount(idp.issuer,"a");
   check("persistent identity stable",replayAccount===aid);
   const ids=await Promise.all([repo.ensureAccount(idp.issuer,"concurrent"),repo.ensureAccount(idp.issuer,"concurrent")]);
   check("real PG account creation concurrency",ids[0]===ids[1]);
   check("wrong account denied by bound DB authority",!(await adapter.snapshot(bid,ca.character_id)).ok);
   await psql("UPDATE public.player_accounts SET status='suspended' WHERE account_id="+literal(aid)+"::uuid;",false);
   check("suspended account denied on existing socket",(await again.request(snap)).code==="unauthorized");
   check("suspended account denied at direct mutation boundary",(await adapter.travel(aid,ca.character_id,"world-A",travel("underroot_annex",3,"suspended"))).code==="unauthorized");
   await psql("UPDATE public.player_accounts SET status='active' WHERE account_id="+literal(aid)+"::uuid;",false);
   check("restored account retains prior revision",(await adapter.snapshot(aid,ca.character_id)).revision===3);
   await a.rejects(pool.query("SELECT travel_qa.snapshot_inner($1,$2)",[aid,ca.character_id]),/permission denied/);
   checks++;console.log("PASS internal SQL bypass denied");
   await a.rejects(pool.query("UPDATE travel_qa.characters SET revision=0"),/permission denied/);
   checks++;console.log("PASS direct expedition writes denied");
   check("nonexclusive exchange denied",(await again.request({type:"underroot_exchange",revision:3,requestId:"x",offer:"resin"})).code==="unauthorized");
   const ea=await repo.ensureAccount(idp.issuer,"barter"),ec=await repo.createCharacter(ea,"BarterNative","bow");
   await seed(ea,ec.character_id,"world-barter",["boot"]);
   await psql("UPDATE travel_qa.characters SET region='underroot_refuge',x=750,z=296.7 WHERE character_id="+literal(ec.character_id)+"; INSERT INTO travel_qa.supplies(character_id,pearl,rootglass) VALUES("+literal(ec.character_id)+",2,1);",false);
   check("actual native provision window completes both exchanges",await runNative("barter",ec.character_id,null,true));
   const after=await adapter.snapshot(ea,ec.character_id);
   check("real supply conservation",after.ok&&after.revision===2&&after.supplies.silt_pearl===1&&after.supplies.lantern_resin===1&&after.supplies.rootglass===0&&after.supplies.reed_fibre===1);
   check("no duplicate exchange", (await adapter.exchange(ea,ec.character_id,"world-barter",{revision:2,requestId:"new",offer:"resin"})).code==="unavailable");
   check("wrong owner exchange denied",(await adapter.exchange(aid,ec.character_id,"world-barter",{revision:2,requestId:"foreign",offer:"resin"})).code==="unauthorized");
   check("wrong instance exchange denied",(await adapter.exchange(ea,ec.character_id,"world-other",{revision:2,requestId:"foreign",offer:"resin"})).code==="unauthorized");
   const fa=await repo.ensureAccount(idp.issuer,"fault"),fc=await repo.createCharacter(fa,"FaultSurvey","bow");
   await seed(fa,fc.character_id,"world-fault",["boot"]);
   await psql("UPDATE travel_qa.characters SET region='underroot_refuge',x=750,z=296.7 WHERE character_id="+literal(fc.character_id)+"; INSERT INTO travel_qa.supplies(character_id,pearl,rootglass) VALUES("+literal(fc.character_id)+",2,1);",false);
   const q={revision:0,requestId:"same",offer:"resin"};
   const race=await Promise.all([adapter.exchange(fa,fc.character_id,"world-fault",q),adapter.exchange(fa,fc.character_id,"world-fault",{...q,requestId:"different"})]);
   check("two PG transactions serialize exchange",race.filter(r=>r.ok).length===1&&race.filter(r=>r.code==="stale_revision").length===1);
   const winner=race[0].ok?q:{...q,requestId:"different"};
   check("current receipt replays without duplicate",(await adapter.exchange(fa,fc.character_id,"world-fault",winner)).replayed===true);
   check("altered receipt denied",(await adapter.exchange(fa,fc.character_id,"world-fault",{...winner,offer:"fibre"})).code==="request_id_conflict");
   await psql("CREATE FUNCTION travel_qa.fail_exchange() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'fixture rollback'; END $$; CREATE TRIGGER fail_exchange BEFORE INSERT ON travel_qa.exchange_receipts FOR EACH ROW EXECUTE FUNCTION travel_qa.fail_exchange();",false);
   const fq={revision:1,requestId:"fault",offer:"fibre"};
   await a.rejects(adapter.exchange(fa,fc.character_id,"world-fault",fq),/fixture rollback/);
   const rolled=await adapter.snapshot(fa,fc.character_id);
   check("receipt failure rolls back supplies and revision",rolled.revision===1&&rolled.supplies.rootglass===1&&rolled.supplies.reed_fibre===0);
   await psql("DROP TRIGGER fail_exchange ON travel_qa.exchange_receipts;",false);
   check("retry after rollback",(await adapter.exchange(fa,fc.character_id,"world-fault",fq)).revision===2);
   check("old exchange receipt cannot rewind",(await adapter.exchange(fa,fc.character_id,"world-fault",winner)).code==="stale_revision");
   await psql("UPDATE travel_qa.characters SET x=734,z=300 WHERE character_id="+literal(fc.character_id)+";",false);
   check("remote merchant action denied",(await adapter.exchange(fa,fc.character_id,"world-fault",{revision:2,requestId:"remote",offer:"fibre"})).code==="out_of_range");
   await a.rejects(pool.query("UPDATE travel_qa.supplies SET pearl=1000"),/permission denied/);
   checks++;console.log("PASS direct supply edits denied");
   check("normal character inventory untouched",(await pool.query("SELECT count(*)::int AS n FROM public.character_inventory")).rows[0].n===0);
   await exerciseEconomy(aid);
   console.log("POOLED_ACCOUNT_AUTHORITY_PASS");
  }
  idp.advance(301000);
  check("expired session denied",(await again.request(snap)).code==="unauthorized");
  console.log("PG_WORLD_PRESENCE "+checks+" checks, 0 failures");
 }finally{
  for(const c of clients)c.ws.terminate();
  await world.close();await new Promise(r=>server.close(r));await repo.close();
 }
});
