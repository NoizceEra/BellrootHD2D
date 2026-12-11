"use strict";
// LW15 recovery preflight: read-only deterministic escrow conservation checks.
// Audit rows must come from an authenticated operator's consistent database snapshot.
// Never repair balances automatically, award items, or expose private identifiers to clients.
const STATUSES=new Set(["open","return_pending","returned","sold"]);
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const ITEMS=new Set(["root_fibre","iron_bloom"]);
const validNumber=(n,min,max)=>Number.isSafeInteger(n)&&n>=min&&n<=max;
function auditEscrow(rows,{now=Date.now(),limit=5000}={}){
 if(!Array.isArray(rows)||!validNumber(now,0,Number.MAX_SAFE_INTEGER)||!validNumber(limit,1,5000)||rows.length>limit)throw Error("market_audit_input");
 const issues=[],counts={open:0,return_pending:0,returned:0,sold:0},reserved=Object.create(null);
 const seen=new Set();
 for(let i=0;i<rows.length;i++){
  const r=rows[i],bad=[];
  if(!r||typeof r!=="object"||Array.isArray(r)){issues.push({row:i,code:"invalid_row"});continue}
  if(typeof r.listing_id!=="string"||!UUID.test(r.listing_id)||seen.has(r.listing_id.toLowerCase()))bad.push("listing_identity");
  else seen.add(r.listing_id.toLowerCase());
  if(typeof r.seller_id!=="string"||!UUID.test(r.seller_id))bad.push("seller_identity");
  if(!STATUSES.has(r.status))bad.push("invalid_status");
  if(!ITEMS.has(r.item_id))bad.push("invalid_item");
  if(!validNumber(r.quantity,1,99))bad.push("invalid_quantity");
  if(!validNumber(r.unit_price,1,10000))bad.push("invalid_price");
  if(!validNumber(r.created_ms,0,Number.MAX_SAFE_INTEGER-86400000)||!validNumber(r.expires_ms,86400000,Number.MAX_SAFE_INTEGER)||r.expires_ms!==r.created_ms+86400000)bad.push("invalid_expiry");
  const buyerValid=typeof r.buyer_id==="string"&&UUID.test(r.buyer_id);
  if(r.status==="sold"?!buyerValid||r.buyer_id.toLowerCase()===String(r.seller_id).toLowerCase():r.buyer_id!==null&&r.buyer_id!==undefined)bad.push("buyer_status");
  if(bad.length){for(const code of bad)issues.push({row:i,code});continue}
  counts[r.status]++;
  if(r.status==="open"||r.status==="return_pending"){
   reserved[r.item_id]=(reserved[r.item_id]||0)+r.quantity;
   if(r.status==="open"&&r.expires_ms<=now)issues.push({row:i,code:"expired_open"});
  }
 }
 return {ok:issues.length===0,counts,escrow_reserved:reserved,examined:rows.length,issues};
}
module.exports={auditEscrow};
