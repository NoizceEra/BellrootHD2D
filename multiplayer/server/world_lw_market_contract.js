"use strict";
// LW09 preflight rules only. No endpoint, DB grant, escrow mutation or live listing.
// Escrow must debit and credit in a single authoritative transaction before use.
const {createHash}=require("node:crypto");
const {items,active,MAX_COINS}=require("./world_economy_catalog");
const RULES=Object.freeze({maxQuantity:99,maxUnitPrice:10000,maxTotal:990000,durationMs:24*60*60*1000,feePercent:5});
const allowed=id=>typeof id==="string"&&Object.hasOwn(items,id)&&active(items[id])&&items[id].kind==="material"&&!items[id].provision&&Number.isSafeInteger(items[id].buy)&&items[id].buy>0&&Number.isSafeInteger(items[id].sell)&&items[id].sell>0;
const integer=(v,min,max)=>Number.isSafeInteger(v)&&v>=min&&v<=max;
function listingTerms(input,now){
 if(!input||typeof input!=="object"||Array.isArray(input)||!allowed(input.item_id)||!integer(input.quantity,1,RULES.maxQuantity)||!integer(input.unit_price,1,RULES.maxUnitPrice)||!integer(now,0,Number.MAX_SAFE_INTEGER-RULES.durationMs))throw Error("market_listing_invalid");
 const total=input.quantity*input.unit_price;
 if(total>RULES.maxTotal)throw Error("market_listing_invalid");
 const fee=Math.min(total,Math.ceil(total*RULES.feePercent/100));
 return Object.freeze({item_id:input.item_id,quantity:input.quantity,unit_price:input.unit_price,total,fee,seller_credit:total-fee,expires_at:now+RULES.durationMs,
 fingerprint:createHash("sha256").update(JSON.stringify([input.item_id,input.quantity,input.unit_price])).digest("hex")});
}
function purchasePreflight(terms,{buyerBalance,sellerBalance,now}={}){
 if(!terms||!integer(terms.expires_at,0,Number.MAX_SAFE_INTEGER)||!integer(now,0,terms.expires_at-1)||!integer(terms.total,1,RULES.maxTotal)||!integer(terms.seller_credit,0,terms.total)||!integer(terms.fee,0,terms.total)||terms.seller_credit+terms.fee!==terms.total||!integer(buyerBalance,terms.total,MAX_COINS)||!integer(sellerBalance,0,MAX_COINS-terms.seller_credit))throw Error("market_purchase_invalid");
 return Object.freeze({buyer_debit:terms.total,seller_credit:terms.seller_credit,fee:terms.fee});
}
module.exports={RULES,allowed,listingTerms,purchasePreflight};
