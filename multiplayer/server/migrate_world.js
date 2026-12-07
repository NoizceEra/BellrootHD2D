"use strict";
// Explicit and auditable schema migration for a verified, durable PostgreSQL.
// No automatic production migrations on web-server startup.
const fs=require("node:fs");
const path=require("node:path");
const {createHash}=require("node:crypto");
const {Client}=require("pg");
const DIR=path.join(__dirname,"schema");
function migrations(){
 return fs.readdirSync(DIR).filter(s=>/^\d{3}_.*\.sql$/.test(s)).sort().map(name=>{
  const contents=fs.readFileSync(path.join(DIR,name),"utf8");
  const sql=contents.replace(/^\s*BEGIN\s*;/im,"").replace(/^\s*COMMIT\s*;/im,"");
  return {name,sql,sha256:createHash("sha256").update(contents).digest("hex")};
 });
}
async function run({client,files=migrations()}){
 await client.query("BEGIN");
 try{
  await client.query("SELECT pg_advisory_xact_lock(70071109)");
  await client.query("CREATE TABLE IF NOT EXISTS bellroot_schema_migrations (name text PRIMARY KEY,sha256 text NOT NULL,applied_at timestamptz NOT NULL DEFAULT now())");
  for(const item of files){
   const existing=await client.query("SELECT sha256 FROM bellroot_schema_migrations WHERE name=$1",[item.name]);
   if(existing.rows[0]){
    if(existing.rows[0].sha256!==item.sha256)throw Error("Migration changed after application: "+item.name);
    continue;
   }
   await client.query(item.sql);
   await client.query("INSERT INTO bellroot_schema_migrations(name,sha256) VALUES($1,$2)",[item.name,item.sha256]);
  }
  await client.query("COMMIT");
  return files.length;
 }catch(e){try{await client.query("ROLLBACK")}catch{}throw e}
}
if(require.main===module){
 if(process.argv.includes("--dry-run")){
  for(const f of migrations())console.log(f.name,f.sha256.slice(0,16),"syntax staged; no DB connection");
 }else{
  const connectionString=process.env.BELLROOT_DATABASE_URL;
  if(!connectionString){console.error("BELLROOT_DATABASE_URL is required; no changes made");process.exitCode=1}
  else{
   const client=new Client({connectionString,connectionTimeoutMillis:5000});
   (async()=>{try{await client.connect();const count=await run({client});console.log("APPLIED_OR_VERIFIED",count,"migrations")}
    catch(err){console.error("MIGRATION_FAILED",err.message);process.exitCode=1}
    finally{await client.end()}})();
  }
 }
}
module.exports={migrations,run};
