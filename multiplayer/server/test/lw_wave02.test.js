"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const Ch=require("../world_chorlings"),Aw=require("../world_chorling_awakenings"),Collections=require("../world_lw_collections"),Market=require("../world_lw_market_contract");
const Regional=require("../world_regional_market"),Boss=require("../world_colossus_schedule"),Season=require("../world_season_calendar");
const peer=(extra={})=>({accountId:"a",characterId:"c",progressionCharacterId:"c",progressionEpoch:0,mode:"input_v1",classId:"hammer",companionAuthority:true,companion:"mossbell",trialProgress:{quests:{reedmarsh_vigil:5,fen_sluice_vigil:5},inventory:{w_hammer1:2,a_heavy1:1}},...extra});
test("LW06 previews only on verified selected max-mastery characters, no ability mutation",()=>{
 const p=peer(),before=Ch.ability(p),r=Ch.state(p).roster;
 assert.equal(r.find(x=>x.id==="mossbell").awakening_preview.status,"eligible_preview");
 assert.equal(r.find(x=>x.id==="lilychime").awakening_preview.available,false);
 assert.deepEqual(Ch.ability(p),before);assert.equal(Aw.preview("constructor"),null);
 assert.equal(Ch.state(peer({accountId:null,characterId:null})).roster.find(x=>x.id==="mossbell").awakening_preview.status,"locked");
 assert.equal(Ch.state(peer({selectionEpoch:1})).roster.find(x=>x.id==="mossbell").awakening_preview.status,"locked");
 assert.equal(Aw.preview("mossbell",{verified:true,owned:true,mastery:3}).status,"locked");
});
test("LW08 current gear and companions are unique, private and selection scoped",()=>{
 const p=peer(),snapshot=Collections.collectionSnapshot(p);
 assert.equal(snapshot.ready,true);assert.deepEqual(snapshot.gear.map(g=>g.id),["a_heavy1","w_hammer1"]);
 assert(snapshot.companions.some(c=>c.id==="mossbell"));
 assert.deepEqual(Collections.collectionSnapshot(peer({selectionEpoch:1})).gear,[]);
 assert.deepEqual(Collections.collectionSnapshot(peer({accountId:null})).companions,[]);
 p.trialProgress.inventory.w_hammer1=0;p.trialProgress.inventory.a_heavy1="1";p.trialProgress.inventory.unknown=100;
 assert.deepEqual(Collections.collectionSnapshot(p).gear,[]);
});
test("LW09 listing preflight rejects gear, rewards, invalid quantities and expiry; arithmetic conserves Chimes",()=>{
 const terms=Market.listingTerms({item_id:"root_fibre",quantity:7,unit_price:11},1000);
 assert.equal(terms.total,77);assert.equal(terms.seller_credit+terms.fee,terms.total);
 const purchase=Market.purchasePreflight(terms,{buyerBalance:100,sellerBalance:3,now:1001});
 assert.equal(purchase.buyer_debit,purchase.seller_credit+purchase.fee);
 assert.throws(()=>Market.purchasePreflight(terms,{buyerBalance:76,sellerBalance:3,now:1001}),/invalid/);
 assert.throws(()=>Market.purchasePreflight(terms,{buyerBalance:100,sellerBalance:1000000000,now:1001}),/invalid/);
 assert.throws(()=>Market.purchasePreflight(terms,{buyerBalance:100,sellerBalance:3,now:terms.expires_at}),/invalid/);
 for(const item_id of ["w_hammer1","sentinel_leaf","constructor",["root_fibre"]])assert.throws(()=>Market.listingTerms({item_id,quantity:1,unit_price:2},1000),/invalid/);
 for(const quantity of [0,-1,1.2,100,"1"])assert.throws(()=>Market.listingTerms({item_id:"root_fibre",quantity,unit_price:2},1000),/invalid/);
 assert.equal(Market.listingTerms({item_id:"root_fibre",quantity:7,unit_price:11},2000).fingerprint,terms.fingerprint);
 assert.notEqual(Market.listingTerms({item_id:"root_fibre",quantity:6,unit_price:11},1000).fingerprint,terms.fingerprint);
});
test("Wave 1 hardening rejects coercive IDs, malformed geometry, and overflowing calendar windows",()=>{
 assert.throws(()=>Regional.quote(["garden"],"root_fibre",10,2000,1000,1),/invalid/);
 assert.throws(()=>Regional.quote("garden",["root_fibre"],10,2000,1000,1),/invalid/);
 assert.equal(Boss.hits({kind:"pulse"},0,0),false);
 assert.equal(Boss.hits({kind:"lane",center:{x:0,z:0},axis:"bad"},0,0),false);
 assert.throws(()=>Boss.windowAt(Number.MAX_SAFE_INTEGER),/invalid_clock/);
 assert.throws(()=>Boss.telegraph(600,0,Number.MAX_SAFE_INTEGER),/invalid_telegraph/);
 assert.throws(()=>Season.seasonWindow(Number.MAX_SAFE_INTEGER),/invalid_season_clock/);
});
