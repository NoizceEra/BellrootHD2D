"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const {auditEscrow}=require("../world_lw_market_recovery_audit");
const seller=randomUUID(),buyer=randomUUID();
const row=(status="open",overrides={})=>({listing_id:randomUUID(),seller_id:seller,buyer_id:status==="sold"?buyer:null,item_id:"root_fibre",quantity:4,unit_price:15,created_ms:1000,expires_ms:86401000,status,...overrides});
test("LW15 recovery audit conserves escrow outstanding materials without mutating records",()=>{
 const input=[row("open"),row("return_pending",{item_id:"iron_bloom",quantity:3}),row("sold"),row("returned")],frozen=JSON.stringify(input);
 const out=auditEscrow(input,{now:2000});
 assert.equal(out.ok,true);assert.deepEqual({...out.escrow_reserved},{root_fibre:4,iron_bloom:3});
 assert.deepEqual(out.counts,{open:1,return_pending:1,returned:1,sold:1});assert.equal(JSON.stringify(input),frozen);
});
test("LW15 recovery detects expired, malformed, duplicate and inconsistent escrow safely",()=>{
 const duplicate=row("open"),out=auditEscrow([duplicate,{...duplicate},row("sold",{buyer_id:null}),row("returned",{buyer_id:buyer}),row("open",{quantity:0}),row("open",{expires_ms:999}),row("open")],{now:86402000});
 assert.equal(out.ok,false);
 for(const name of ["listing_identity","buyer_status","invalid_quantity","invalid_expiry","expired_open"])assert(out.issues.some(i=>i.code===name),name);
 assert.equal(out.issues.some(i=>Object.hasOwn(i,"seller_id")),false);
});
test("LW15 recovery rejects unbounded or non-array snapshots and invalid identities",()=>{
 assert.throws(()=>auditEscrow({},{}),/market_audit_input/);
 assert.throws(()=>auditEscrow([row()],{limit:0}),/market_audit_input/);
 assert.throws(()=>auditEscrow([row()],{now:-1}),/market_audit_input/);
 assert.throws(()=>auditEscrow(Array(5001).fill(null)),/market_audit_input/);
 const out=auditEscrow([row("open",{seller_id:"invalid"}),row("sold",{buyer_id:seller})],{now:1000});
 assert.equal(out.ok,false);
 assert(out.issues.some(i=>i.code==="seller_identity"));
 assert(out.issues.some(i=>i.code==="buyer_status"));
});
