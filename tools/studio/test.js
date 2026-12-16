"use strict";
// Run on an isolated source copy; never apply test edits to the real catalog.
const {test}=require("node:test"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),os=require("node:os");
const root=path.resolve(__dirname,"../.."),{content}=require("../../multiplayer/server/world_content");
test("Studio local security, draft validation, persistence, confirmed apply and reset",async()=>{
 const dir=fs.mkdtempSync(path.join(os.tmpdir(),"bellroot-studio-test-"));
 fs.writeFileSync(path.join(dir,"package.json"),JSON.stringify({type:"commonjs"}));
 const files=["content/narrative/renaissance.json","tools/studio/narrative_draft.js","tools/fixtures/willowmere_pilot.json","content/regions/silverwind_gardens.json","content/regions/willowmere_reedgate.json","content/regions/willowmere_lilyglass.json","tools/bellroot_content.js","tools/studio/server.js","tools/studio/region_draft.js","tools/studio/index.html","tools/studio/style.css","tools/studio/app.js","tools/studio/workbench.js","multiplayer/server/world_content.js","multiplayer/server/world_movement.js","multiplayer/server/lebellia_collision.json","multiplayer/server/chimecross_collision.json","multiplayer/server/cloudgrove_collision.json","multiplayer/server/reedmarsh_collision.json","multiplayer/server/willowmere_collision.json","multiplayer/server/settlement_collision.json","multiplayer/server/native_static_collision.json","multiplayer/server/content/world.json","multiplayer/server/content/compatibility.json","scripts/world_content_ids.gd"];
 for(const id of Object.keys(content.callings))files.push("art/heroes/"+id+".png");
 for(const id of new Set(["imp","golem","boss","wisp",...Object.values(content.regions).flatMap(r=>r.enemies.map(e=>e[2]))]))files.push("art/enemies/"+id+".png");
 for(const f of files){const dest=path.join(dir,f);fs.mkdirSync(path.dirname(dest),{recursive:true});fs.copyFileSync(path.join(root,f),dest)}
 const prev=process.env.BELLROOT_STUDIO_READONLY_DB;delete process.env.BELLROOT_STUDIO_READONLY_DB;
 const app=require(path.join(dir,"tools/studio/server")).createStudio(),url=await app.listen(),base=url+"/api/";
 try{
  assert.equal((await fetch(base+"state")).status,403);
  assert.equal((await fetch(base+"session",{headers:{origin:"https://unrelated.invalid"}})).status,403);
  const {token}=await (await fetch(base+"session")).json();
  const headers={"x-studio-token":token,"Content-Type":"application/json",Origin:url};
  const get=async r=>(await fetch(base+r,{headers})).json();
  const post=async(r,body,h=headers)=>{const res=await fetch(base+r,{method:"POST",headers:h,body:JSON.stringify(body)});return {status:res.status,body:await res.json()}};
  const before=await get("state"),draft=structuredClone(before.draft);
  assert.deepEqual((await get("performance")).reports,{});
  const modules=await get("region-modules");assert.equal(modules.readOnly,true);assert.equal(modules.modules[0].id,"silverwind_gardens");assert.equal(modules.pilot.id,"willowmere_pilot");assert.equal(modules.pilot.objects.length,32);assert.equal((await fetch(base+"region-modules")).status,403);
  assert.deepEqual(modules.editableRegions,["willowmere_reedgate","willowmere_lilyglass"]);
  for(const id of modules.editableRegions){
   const original=await get("region-edit?id="+id),draft=structuredClone(original);
   const i=draft.layout.objects.findIndex(r=>r.kind==="label");draft.layout.objects[i].text+=" QA";
   const bad=structuredClone(draft);bad.layout.objects[0].position[0]+=.1;
   assert.equal((await post("region-validate",{id,draft:bad})).status,400);
   for(const text of ["","   ","line\nbreak","hidden\u202eoverride","x".repeat(81)]){
    const invalid=structuredClone(draft);invalid.layout.objects[i].text=text;
    assert.equal((await post("region-validate",{id,draft:invalid})).status,400);
   }
   for(const height of [-1,0,12.1,30]){
    const invalid=structuredClone(draft);invalid.layout.objects[i].position[1]=height;
    assert.equal((await post("region-validate",{id,draft:invalid})).status,400);
   }
   const v=await post("region-validate",{id,draft});assert.equal(v.status,200,JSON.stringify(v.body));
   assert.deepEqual(v.body.details,[{index:i+1,before:{text:original.layout.objects[i].text,position:original.layout.objects[i].position},after:{text:draft.layout.objects[i].text,position:draft.layout.objects[i].position}}]);
   assert.equal((await post("region-apply",{id,draft,revision:v.body.revision})).status,400);
   assert.equal((await post("region-apply",{id,draft,revision:v.body.revision,confirm:"APPLY REGION LOCALLY"})).status,200);
   assert.equal((await post("region-validate",{id,draft})).status,400);
   assert.equal((await post("region-rollback",{id,revision:v.body.revision,confirm:"ROLLBACK REGION LOCALLY"})).status,200);
   assert.deepEqual(await get("region-edit?id="+id),original);
  }
  const story=await get("narrative-edit"),storyDraft=structuredClone(story);
  storyDraft.content.npcs["lantern-keeper"]+=" QA";
  storyDraft.content.quests.m24_watch.ask+=" QA";
  const invalidStory=structuredClone(storyDraft);invalidStory.content.quests.m24_watch.reward=1000;
  assert.equal((await post("narrative-validate",{draft:invalidStory})).status,400);
  const missing=structuredClone(storyDraft);delete missing.content.npcs.osier;
  assert.equal((await post("narrative-validate",{draft:missing})).status,400);
  const control=structuredClone(storyDraft);control.content.npcs.osier="bad\nline";
  assert.equal((await post("narrative-validate",{draft:control})).status,400);
  const sv=await post("narrative-validate",{draft:storyDraft});assert.equal(sv.status,200);assert.equal(sv.body.details.length,2);
  assert.equal((await post("narrative-apply",{draft:storyDraft,revision:sv.body.revision})).status,400);
  assert.equal((await post("narrative-apply",{draft:storyDraft,revision:sv.body.revision,confirm:"APPLY NARRATIVE LOCALLY"})).status,200);
  assert.equal((await post("narrative-validate",{draft:storyDraft})).status,400);
  assert.equal((await post("narrative-rollback",{revision:sv.body.revision,confirm:"ROLLBACK NARRATIVE LOCALLY"})).status,200);
  assert.deepEqual(await get("narrative-edit"),story);
  const pd=await get("pilot-draft"),edited=structuredClone(pd.draft);
  edited.layout.objects[1].position[0]+=.1;
  const pv=await post("pilot-validate",{draft:edited});assert.equal(pv.status,200);assert.deepEqual(pv.body.changes,["placement 2"]);
  const outside=structuredClone(edited);outside.layout.objects[1].position[0]=999;
  assert.equal((await post("pilot-validate",{draft:outside})).status,400);
  assert.equal((await post("pilot-save",{draft:{...edited,baseRevision:"stale"}})).status,400);
  assert.equal((await post("pilot-save",{draft:edited})).status,200);
  assert.deepEqual((await get("pilot-draft")).draft,edited);
  assert.deepEqual((await get("region-modules")).pilot,modules.pilot);
  assert.equal(before.revision,content.revision);assert.equal((await get("database")).connected,false);
  assert.equal((await fetch(base+"sprite?kind=enemies&id=../private",{headers})).status,400);
  assert.equal((await fetch(base+"sprite?kind=enemies&id=mossbell",{headers})).status,200);
  draft.world.items.find(i=>i.id==="w_hammer3").status="retired";
  draft.world.regions.chimecross.disabledEnemies=["mossbell"];
  const v=await post("validate",{draft});assert.equal(v.status,200);assert.equal(v.body.changes.length,2);
  assert.equal((await post("save",{draft},{...headers,Origin:"https://unrelated.invalid"})).status,403);
  const invalid=structuredClone(draft);invalid.world.items.pop();
  assert.equal((await post("validate",{draft:invalid})).status,400);
  assert.equal((await post("save",{draft})).status,200);
  assert.equal((await get("state")).revision,before.revision);
  assert.equal((await get("state")).draft.world.items.find(i=>i.id==="w_hammer3").status,"retired");
  assert.equal((await post("apply",{draft,revision:v.body.revision})).status,400);
  const applied=await post("apply",{draft,revision:v.body.revision,confirm:"APPLY LOCALLY"});
  assert.equal(applied.status,200,JSON.stringify(applied.body));
  assert.equal(applied.body.revision,v.body.revision);
  assert.equal((await post("save",{draft})).status,400,"old draft rejected");
  assert.equal((await post("reset",{confirm:"RESET DRAFT"})).status,200);
  assert.equal(require(path.join(dir,"multiplayer/server/world_content")).compile(JSON.parse(fs.readFileSync(path.join(dir,"multiplayer/server/content/world.json")))).recipes.w_hammer3,undefined);
  assert.equal(require("../../multiplayer/server/world_content").content.revision,before.revision);
 }finally{await new Promise(r=>app.server.close(r));if(prev!==undefined)process.env.BELLROOT_STUDIO_READONLY_DB=prev;fs.rmSync(dir,{recursive:true,force:true})}
});
