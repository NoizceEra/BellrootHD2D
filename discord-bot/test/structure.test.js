"use strict";
const {test}=require("node:test");const assert=require("node:assert/strict");
const {body}=require("../commands");const {categories,roleNames,plan}=require("../community");const {APP_ID,GUILD_ID}=require("../config");
test("application and guild IDs match",()=>{assert.equal(APP_ID,"1579562926279229550");assert.equal(GUILD_ID,"1579553199591915670")});
test("registered slash commands have unique names",()=>{assert.equal(body.length,6);assert.equal(new Set(body.map(c=>c.name)).size,6)});
test("community setup has private staff area and idempotent planned channels",()=>{
 const all=categories.flatMap(c=>[c.name,...c.channels.map(x=>x[0])]);
 assert.equal(plan(all).length,0);assert(plan([]).length>17);
 assert.equal(categories.find(c=>c.name.endsWith("STAFF")).private,true);assert(roleNames.includes("Moderator"));
});
