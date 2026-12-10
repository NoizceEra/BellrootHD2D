"use strict";
const test=require("node:test"),assert=require("node:assert/strict"),{createHash}=require("node:crypto"),fs=require("node:fs"),path=require("node:path");
const {matchesApplied,run}=require("../migrate_world");
const name="001_world_foundation.sql";
const hash=s=>createHash("sha256").update(s).digest("hex");
const lf=fs.readFileSync(path.join(__dirname,"../schema",name),"utf8").replace(/\r\n/g,"\n");
const a=hash(lf),b=hash(lf.replace(/\n/g,"\r\n"));
test("only exact historical foundation digests are equivalent",()=>{
 assert.equal(a,"869cdf52f1ad3e4ce2330a231f95e5cc49618a7fa251f7246fead77bcc97958d");
 assert.equal(b,"63ff1b7f3c051218b4622e2522ac55037b073d340b68064ba0c7513cad010951");
 assert.equal(matchesApplied({name,sha256:a},b),true);
 assert.equal(matchesApplied({name,sha256:b},a),true);
 assert.equal(matchesApplied({name,sha256:hash(lf+"-- edited")},b),false);
 assert.equal(matchesApplied({name:"002_character_saves.sql",sha256:a},b),false);
});
test("matching historic record is preserved, changed migration rolls back",async()=>{
 const queries=[];
 const client={query:async(sql,params)=>{queries.push([sql,params]);return {rows:sql.startsWith("SELECT sha256")?[{sha256:b}]:[]}}};
 await run({client,files:[{name,sha256:a,sql:"NEVER EXECUTE"}]});
 assert.ok(queries.some(([q])=>q==="COMMIT"));
 assert.ok(!queries.some(([q])=>q==="NEVER EXECUTE"||q.startsWith("INSERT INTO bellroot_schema_migrations")||q.startsWith("UPDATE")));
 queries.length=0;
 await assert.rejects(run({client,files:[{name,sha256:hash(lf+"-- changed"),sql:"NEVER EXECUTE"}]}),/Migration changed/);
 assert.equal(queries.at(-1)[0],"ROLLBACK");
 assert.ok(!queries.some(([q])=>q==="NEVER EXECUTE"));
});
