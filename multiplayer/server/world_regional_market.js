"use strict";
// LW02 quote prototype. Pure server-owned inputs; not a purchase endpoint.
// Scarcity can raise buy prices by at most 25%; sale prices never change.
const {createHash}=require("node:crypto");
const {items,active}=require("./world_economy_catalog");
const PROFILES=Object.freeze({
 chimecross:Object.freeze({id:"chimecross",name:"Chimecross Trading Post",materials:Object.freeze(["root_fibre","iron_bloom"])}),
 garden:Object.freeze({id:"garden",name:"Resting Garden Counter",materials:Object.freeze(["root_fibre"])})
});
function quote(profile,itemId,remaining,restockAt,now,revision){
 const p=typeof profile==="string"&&Object.hasOwn(PROFILES,profile)?PROFILES[profile]:null,i=typeof itemId==="string"&&Object.hasOwn(items,itemId)?items[itemId]:null;
 if(!p||!p.materials.includes(itemId)||!active(i)||i.kind!=="material"||!Number.isSafeInteger(i.buy)||!Number.isSafeInteger(i.stock)||i.stock<=0||
 ![remaining,restockAt,now,revision].every(Number.isSafeInteger)||remaining<0||remaining>i.stock||restockAt<=now||revision<0)throw Error("regional_quote_invalid");
 const price=Math.max(i.sell+1,i.buy+Math.floor(i.buy*(i.stock-remaining)/(4*i.stock)));
 const token=createHash("sha256").update(JSON.stringify([profile,itemId,remaining,restockAt,revision,price])).digest("hex");
 return Object.freeze({profile,item_id:itemId,remaining,unit_price:price,sell_price:i.sell,expires_at:restockAt,revision,quote:token});
}
function validateQuote(current,request){
 if(!current||!request||current.quote!==request.quote||current.item_id!==request.item_id||current.profile!==request.profile||
 !Number.isSafeInteger(request.quantity)||request.quantity<1||request.quantity>10||request.quantity>current.remaining)throw Error("regional_quote_stale");
 return current.unit_price*request.quantity;
}
module.exports={PROFILES,quote,validateQuote};
