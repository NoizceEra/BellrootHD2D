"use strict";
// Deterministic corpus for comparing the JavaScript decision to the PostgreSQL candidate.
const {PROTOCOL,decide,port}=require("../multiplayer/server/underroot_travel_candidate");
const graph=require("../multiplayer/server/content/underroot_routes_candidate.json");
const fixtures=[];
const base=(region,side,over={})=>({authenticated:true,characterId:"fixture_"+fixtures.length,instanceId:"parity",protocol:PROTOCOL,charter:true,memory:["boot","accord_ledger","memorial_register","annex_index"],revision:0,alive:true,inCombat:false,region,position:port(region,side),...over});
function add(state,target,revision=0){
 const request={type:"underroot_travel",target,revision};
 fixtures.push({state,request:{...request,requestId:"parity"},expected:decide(state,request)});
}
for(const [region,links] of Object.entries(graph.links))for(const [side,target] of Object.entries(links))add(base(region,side),target);
for(const over of [{memory:[]},{memory:["boot","boot"]},{memory:["boot","unknown"]},{memory:"boot"},{charter:false},{alive:false},{inCombat:true},{position:{x:0,z:0}}])add(base("underroot_archive","east",over),"underroot_annex");
add(base("underroot_annex","east",{memory:"boot"}),"underroot_vault");
add(base("underroot_annex","east",{memory:["boot"]}),"underroot_vault");
add(base("underroot_archive","east"),"underroot_landing");
add(base("underroot_archive","east"),"underroot_annex",1);
process.stdout.write(JSON.stringify(fixtures));
