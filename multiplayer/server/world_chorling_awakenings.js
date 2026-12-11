"use strict";
// LW06: read-only, server-derived preview. No unlock, debit, or combat change.
// Mastery comes from the existing authoritative quest ledger, not local bond data.
const FORMS=Object.freeze({
 mossbell:Object.freeze({id:"mossbell_bloom",name:"Bloomkeeper",role:"Party healer",tint:"#e6ca85"}),
 lilychime:Object.freeze({id:"lilychime_echo",name:"Lilyglass Echo",role:"Resource support",tint:"#a9e5e3"})
});
function preview(id,{verified=false,owned=false,mastery=0}={}){
 if(typeof id!=="string"||!Object.hasOwn(FORMS,id))return null;
 const eligible=verified===true&&owned===true&&Number.isSafeInteger(mastery)&&mastery===2;
 return {...FORMS[id],scope:"verified_character",status:eligible?"eligible_preview":"locked",available:false,required_mastery:2};
}
module.exports={FORMS,preview};
