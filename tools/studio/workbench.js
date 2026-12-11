"use strict";
// Independent visual workspaces. All edits mutate the same in-memory draft.
const Workbench=(()=>{
 const svgNS="http://www.w3.org/2000/svg";
 let region="chimecross",mapSelection="",assetCache=null,soloCache=null;
 const svg=(tag,attrs={})=>{const n=document.createElementNS(svgNS,tag);for(const [k,v]of Object.entries(attrs))n.setAttribute(k,String(v));return n};
 function ingredients(parent,recipe,items,c){
  const wrap=c.el("div",undefined,"wide structured");parent.append(wrap);
  const available=()=>items.filter(i=>i.kind==="material"&&(!i.status||i.status==="active")).map(i=>i.id);
  for(const [id,qty]of Object.entries(recipe.materials)){
   const row=c.el("div",undefined,"structured-row");row.append(c.el("strong",items.find(i=>i.id===id)?.name||id));
   c.field(row,"Quantity",qty,n=>recipe.materials[id]=n,{number:true});
   row.append(c.button("Remove",()=>{delete recipe.materials[id];c.changed();c.rerender()},"quiet danger"));wrap.append(row);
  }
  const add=c.el("select");for(const id of available().filter(id=>!Object.hasOwn(recipe.materials,id))){const o=c.el("option",items.find(i=>i.id===id)?.name||id);o.value=id;add.append(o)}
  const line=c.el("div",undefined,"structured-row");line.append(add,c.button("Add ingredient",()=>{if(add.value){recipe.materials[add.value]=1;c.changed();c.rerender()}}));wrap.append(line);
 }
 function objectives(parent,quest,c){
  const wrap=c.el("div",undefined,"wide structured");parent.append(wrap);
  quest.steps.forEach((s,i)=>{const box=c.el("div",undefined,"objective-card");box.append(c.el("div","Objective "+(i+1)+" · "+s.id,"mono"));const g=c.el("div",undefined,"fields");c.field(g,"Objective name",s.name,v=>s.name=v);c.field(g,"Completion goal",s.goal,v=>s.goal=v,{number:true});box.append(g);wrap.append(box)});
  wrap.append(c.el("p","Stable objective IDs are protected. New objectives require a server-side producer; this editor does not create arbitrary game scripts.","help"));
 }
 function header(c,title,desc){const p=c.el("section",undefined,"panel section");p.append(c.el("h2",title),c.el("p",desc));return p}
 function worldMap(root,c,geometry){
  const w=c.draft.world;if(!Object.hasOwn(w.regions,region))region=Object.keys(w.regions)[0];
  const r=w.regions[region],cfg=geometry[region];root.replaceChildren();
  const controls=c.el("div",undefined,"map-toolbar"),pick=c.el("select");for(const id of Object.keys(w.regions)){const o=c.el("option",w.regions[id].name);o.value=id;pick.append(o)}pick.value=region;pick.onchange=()=>{region=pick.value;mapSelection="";worldMap(root,c,geometry)};
  controls.append(pick,c.el("span","Select an encounter or gathering site, then click safe ground to reposition it.","help"));root.append(controls);
  const markers=[...r.enemies.map(v=>({id:v[0],name:v[1],v,x:3,z:4,type:"creatures",disabled:(r.disabledEnemies||[]).includes(v[0])})),...r.sites.map(v=>({id:v[0],name:v[1],v,x:2,z:3,type:"sites",disabled:(r.disabledSites||[]).includes(v[0])}))];
  if(!markers.some(m=>m.id===mapSelection))mapSelection=markers[0]?.id||"";
  const all=cfg.walkable||cfg.blockers||[],bounds=cfg.bounds||{minX:Math.min(...all.map(b=>b.minX))-3,maxX:Math.max(...all.map(b=>b.maxX))+3,minZ:Math.min(...all.map(b=>b.minZ))-3,maxZ:Math.max(...all.map(b=>b.maxZ))+3};
  const spanX=bounds.maxX-bounds.minX,spanZ=bounds.maxZ-bounds.minZ,scale=Math.min(650/spanX,520/spanZ),left=(700-spanX*scale)/2,top=(570-spanZ*scale)/2;
  const X=x=>left+(x-bounds.minX)*scale,Z=z=>top+(z-bounds.minZ)*scale;
  const map=svg("svg",{viewBox:"0 0 700 570",role:"img","aria-label":"Server collision placement map",class:"world-map"});map.append(svg("rect",{x:0,y:0,width:700,height:570,fill:"#111b18"}));
  if(cfg.bounds)map.append(svg("rect",{x:left,y:top,width:spanX*scale,height:spanZ*scale,fill:"#32473a",stroke:"#70806a"}));
  for(const b of all)map.append(svg("rect",{x:X(b.minX),y:Z(b.minZ),width:(b.maxX-b.minX)*scale,height:(b.maxZ-b.minZ)*scale,fill:cfg.walkable?"#32473a":"#72564b",stroke:cfg.walkable?"#647d65":"#ab7963","stroke-width":.8}));
  if(cfg.walkable)for(const b of cfg.blockers||[])map.append(svg("rect",{x:X(b.minX),y:Z(b.minZ),width:(b.maxX-b.minX)*scale,height:(b.maxZ-b.minZ)*scale,fill:"#72564b",stroke:"#ab7963"}));
  for(const b of cfg.blockers||[])if(b.id){const label=svg("text",{x:X((b.minX+b.maxX)/2),y:Z(b.minZ)-4,fill:"#e8c89b","font-size":9,"text-anchor":"middle"});label.textContent=b.id.replaceAll("_"," ");map.append(label)}
  const spawn=svg("circle",{cx:X(cfg.spawn.x),cy:Z(cfg.spawn.z),r:7,fill:"#d7b977",stroke:"#fff4d2","stroke-width":2});map.append(spawn);
  const st=svg("text",{x:X(cfg.spawn.x)+10,y:Z(cfg.spawn.z)-10,fill:"#e7d3a0","font-size":11});st.textContent="Arrival";map.append(st);
  for(const m of markers){const dot=svg("circle",{cx:X(m.v[m.x]),cy:Z(m.v[m.z]),r:m.id===mapSelection?9:6,fill:m.disabled?"#829084":m.type==="creatures"?"#dd936e":"#9bd29a",stroke:m.id===mapSelection?"#fff5ca":"#14221a","stroke-width":2,tabindex:0,role:"button","aria-label":m.name});const t=svg("title");t.textContent=m.name;dot.append(t);const choose=e=>{e.stopPropagation();mapSelection=m.id;worldMap(root,c,geometry)};dot.addEventListener("click",choose);dot.addEventListener("keydown",e=>{if(e.key==="Enter"||e.key===" "){e.preventDefault();choose(e)}});map.append(dot)}
  function valid(x,z){const rad=.5;if(cfg.walkable){return !(cfg.blockers||[]).some(b=>x+rad>b.minX&&x-rad<b.maxX&&z+rad>b.minZ&&z-rad<b.maxZ)&&[-rad,rad].every(dx=>[-rad,rad].every(dz=>cfg.walkable.some(b=>x+dx>=b.minX&&x+dx<=b.maxX&&z+dz>=b.minZ&&z+dz<=b.maxZ)))}
   return x>=bounds.minX&&x<=bounds.maxX&&z>=bounds.minZ&&z<=bounds.maxZ&&!cfg.blockers.some(b=>x+rad>b.minX&&x-rad<b.maxX&&z+rad>b.minZ&&z-rad<b.maxZ)}
  map.addEventListener("click",e=>{const m=markers.find(m=>m.id===mapSelection);if(!m)return;const p=map.createSVGPoint();p.x=e.clientX;p.y=e.clientY;const v=p.matrixTransform(map.getScreenCTM().inverse());const x=Math.round((bounds.minX+(v.x-left)/scale)*10)/10,z=Math.round((bounds.minZ+(v.y-top)/scale)*10)/10;if(!valid(x,z)){c.notice("Blocked or unsupported ground. Choose a safe position.","error");return}m.v[m.x]=x;m.v[m.z]=z;c.changed();worldMap(root,c,geometry);c.notice("Placement updated in draft. Validate before applying.","success")});
  const layout=c.el("div",undefined,"map-layout"),canvas=c.el("div",undefined,"panel map-panel"),aside=c.el("div",undefined,"panel section");canvas.append(map,c.el("p","Gold: arrival · Orange: creature · Green: gathering · Grey: disabled · Brown: blockers","help"));
  aside.append(c.el("h2","Placement inspector"));const sel=c.el("select");for(const m of markers){const o=c.el("option",m.name+(m.disabled?" (disabled)":""));o.value=m.id;sel.append(o)}sel.value=mapSelection;sel.onchange=()=>{mapSelection=sel.value;worldMap(root,c,geometry)};aside.append(sel);
  const m=markers.find(m=>m.id===mapSelection);if(m){const g=c.el("div",undefined,"fields");c.field(g,"Position X",m.v[m.x],x=>{if(!valid(x,m.v[m.z]))throw Error("Blocked position");m.v[m.x]=x;worldMap(root,c,geometry)},{number:true});c.field(g,"Position Z",m.v[m.z],z=>{if(!valid(m.v[m.x],z))throw Error("Blocked position");m.v[m.z]=z;worldMap(root,c,geometry)},{number:true});aside.append(g,c.button("Open full record",()=>c.selectRecord(m.type,m.id)))}
  aside.append(c.el("p","This is the authoritative collision projection, not the complete Godot scene. Terrain and new maps still require native editor work.","help"));layout.append(canvas,aside);root.append(layout);
 }
 function abilities(root,c){const data=c.draft.world.combat;if(!data){root.append(header(c,"Draft requires migration","This saved draft predates the shared combat registry. Export it for review, then explicitly reset or reconcile."));return}const p=header(c,"Shared combat balance","Edit the shared server source's resource, damage and cooldown definitions in a draft. Solo ability effects and dungeon mechanics are separate.");root.append(p);const g=c.group(p,"Global resource rules");for(const [k,label]of [["energy","Max energy"],["regen","Energy per second"],["globalMs","Global cooldown (ms)"]])c.field(g,label,data[k],v=>data[k]=v,{number:true});
  const slots=c.group(p,"Attack slot budget");data.slots.forEach((s,i)=>{c.field(slots,"Slot "+(i+1)+" cost",s.cost,v=>s.cost=v,{number:true});c.field(slots,"Slot "+(i+1)+" multiplier",s.multiplier,v=>s.multiplier=v,{number:true})});
  const card=header(c,"Calling abilities","Names and cooldowns are editable. Null attack slots remain disabled; support action IDs remain engine-owned.");root.append(card);const sel=c.el("select");for(const id of Object.keys(data.callings)){const o=c.el("option",id);o.value=id;sel.append(o)}card.append(sel);const fields=c.el("div");card.append(fields);
  function update(){fields.replaceChildren();const a=data.callings[sel.value],g=c.group(fields,"Combat properties");c.field(g,"Base attack damage",a.damage,v=>a.damage=v,{number:true});a.names.forEach((name,i)=>{if(name===null){g.append(c.el("p","Slot "+(i+1)+" · disabled","help"));return}c.field(g,"Slot "+(i+1)+" name",name,v=>a.names[i]=v);c.field(g,"Slot "+(i+1)+" cooldown (ms)",a.cooldowns[i],v=>a.cooldowns[i]=v,{number:true})});const s=c.group(fields,"Support");c.field(s,"Action ID",a.support.id,null,{readonly:true});c.field(s,"Name",a.support.name,v=>a.support.name=v);c.field(s,"Energy",a.support.cost,v=>a.support.cost=v,{number:true});c.field(s,"Cooldown (ms)",a.support.cooldown,v=>a.support.cooldown=v,{number:true});if(a.tactic){const t=c.group(fields,"Tactical art");c.field(t,"Effect",a.tactic.effect,null,{readonly:true});c.field(t,"Name",a.tactic.name,v=>a.tactic.name=v);for(const k of ["cost","cooldown","strength"])c.field(t,k,a.tactic[k],v=>a.tactic[k]=v,{number:true})}}
  sel.onchange=update;update();const rev=c.group(p,"Rally ally");for(const k of ["cost","cooldown"])c.field(rev,k,data.revive[k],v=>data.revive[k]=v,{number:true});
 }
 function solo(root,c,report){root.replaceChildren();const p=header(c,"Solo ability reference","Read-only export from the actual Godot gameplay functions. Not synchronized with multiplayer effects.");root.append(p);if(!report.available){p.append(c.el("p","Run tools/studio/export_solo.gd with Godot to generate the library.","help"));return}
  p.append(c.el("p","Generated "+report.generatedAt,"mono"));const sel=c.el("select"),query=c.el("input");query.placeholder="Search ability names, kinds or IDs";for(const id of Object.keys(report.data.classes)){const o=c.el("option",id);o.value=id;sel.append(o)}const list=c.el("div",undefined,"ability-list");p.append(sel,query,list);function draw(){list.replaceChildren();const cls=report.data.classes[sel.value];for(const a of cls.abilities.filter(a=>JSON.stringify(a).toLowerCase().includes(query.value.toLowerCase()))){const d=c.el("details",undefined,"ability-entry");d.append(c.el("summary",a.definition.name+" · #"+a.id+" · Lv "+a.unlock_level),c.el("pre",JSON.stringify(a.definition,null,2)));list.append(d)}}sel.onchange=draw;query.oninput=draw;draw();const more=header(c,"Talents and advancement definitions","Inspectable original definitions, not editable overrides.");for(const [key,v]of [["Base talents",report.data.talents],["Branch mastery",report.data.branch_mastery],["Modifiers",report.data.modifiers]]){const detail=c.el("details");detail.append(c.el("summary",key),c.el("pre",JSON.stringify(v,null,2)));more.append(detail)}root.append(more)
 }
 async function assets(root,c){const p=header(c,"Project art library","Browse existing heroes, creatures, icons and effect PNGs. Read-only asset inspection; no files are deleted or imported.");root.append(p);if(!assetCache)assetCache=await c.api("assets");if(!root.isConnected||!p.isConnected)return;const toolbar=c.el("div",undefined,"map-toolbar"),kind=c.el("select"),q=c.el("input");q.placeholder="Search asset path";for(const id of ["all","heroes","enemies","icons","vfx","field_wardrobe"]){const o=c.el("option",id);o.value=id;kind.append(o)}const status=c.el("span",undefined,"muted"),grid=c.el("div",undefined,"asset-grid"),more=c.button("Show more",()=>{limit+=36;draw()});toolbar.append(kind,q,status);p.append(toolbar,grid,more);let limit=36,run=0;
  async function draw(){const batch=++run,rows=assetCache.filter(a=>(kind.value==="all"||a.kind===kind.value)&&a.id.toLowerCase().includes(q.value.toLowerCase()));grid.replaceChildren();status.textContent=rows.length+" files";more.hidden=rows.length<=limit;for(const a of rows.slice(0,limit)){const cell=c.el("div",undefined,"asset-card"),img=c.el("img");img.alt=a.id;cell.append(img,c.el("span",a.id,"mono"),c.el("small",Math.ceil(a.bytes/1024)+" KB","muted"));grid.append(cell);try{const r=await fetch("/api/asset?id="+encodeURIComponent(a.id),{headers:{"x-studio-token":session}});if(batch!==run||!cell.isConnected)return;if(r.ok){const u=URL.createObjectURL(await r.blob());img.onload=img.onerror=()=>URL.revokeObjectURL(u);img.src=u}}catch{}}}
  kind.onchange=q.oninput=()=>{limit=36;draw()};draw();
 }
 function economyLab(root,c){
  const p=header(c,"Crafting cost & resource planner","Calculate ingredient demand and currency sinks using the current draft. This is deterministic planning, not a forecast of player behavior or market prices.");root.append(p);
  const selector=c.el("select"),qty=c.el("input");qty.type="number";qty.min="1";qty.max="100";qty.value="1";
  for(const r of c.draft.world.recipes){const o=c.el("option",r.name);o.value=r.id;selector.append(o)}
  const g=c.el("div",undefined,"map-toolbar");g.append(selector,qty);p.append(g);const out=c.el("div");p.append(out);
  function draw(){out.replaceChildren();const n=Math.max(1,Math.min(100,Math.floor(Number(qty.value)||1))),r=c.draft.world.recipes.find(r=>r.id===selector.value);if(!r)return;
   const item=c.draft.world.items.find(i=>i.id===r.output);let cost=n*r.coins,value=0;
   out.append(c.el("h2",r.name+" ? "+n));const table=c.el("table"),head=c.el("tr");for(const h of ["Ingredient","Required","Merchant purchase cost"])head.append(c.el("th",h));table.append(head);
   let allBuyable=true;for(const [id,count]of Object.entries(r.materials)){const i=c.draft.world.items.find(x=>x.id===id),tr=c.el("tr"),buy=i?.buy>0&&(!i.status||i.status==="active")?i.buy*count*n:null;if(buy===null)allBuyable=false;else value+=buy;for(const x of [i?.name||id,count*n,buy===null?"Gather / earn":buy+" Bells"])tr.append(c.el("td",String(x)));table.append(tr)}out.append(table,c.el("p","Crafting fee: "+cost+" Bells"),c.el("p","Known ingredient purchase cost: "+value+" Bells"),c.el("p",allBuyable?"Total listed cost: "+(cost+value)+" Bells":"Some ingredients must be earned or traded; actual acquisition cost unknown."),c.el("p","Output merchant resale: "+((item?.sell||0)*n)+" Bells"),c.el("p","Does not reserve stock, grant items, or alter player data.","help"));
  }
  selector.onchange=qty.oninput=draw;draw();
 }
 function performanceLab(root,c){
  return c.act(async()=>{
   const data=await c.api("performance");
   if(document.getElementById("page-title").textContent!=="Performance lab")return;
   const p=header(c,"Regional streaming and release readiness",data.source);root.append(p);
   const r=data.reports.stream,e=data.reports.eager,pack=data.reports.pack,a=data.reports["release-audit"];
   if(r){
    const i=r.initial;
    for(const [name,value]of [["Captured",new Date(r.captured_unix*1000).toLocaleString()],["Active scenery patches",i.active_patches+" / "+i.registered_patches],["Active scenery instances",i.active_instances+" / "+i.total_instances],["Native startup through game setup",(r.startup_stages_usec.game_setup/1e6).toFixed(2)+" s"],["Revisit loads / unloads",r.returned.loads+" / "+r.returned.unloads],["Eager comparison",e?(e.startup_stages_usec.game_setup/1e6).toFixed(2)+" s":"Not captured"]])p.append(c.el("p",name+": "+value));
   }else p.append(c.el("p","No streaming report. Run tools/pseries_stream_smoke.gd."));
   const room=data.reports["rooms-stream"],oldRooms=data.reports["rooms-eager"],idx=data.reports.index;
   if(room){
    p.append(c.el("h3","Interior scene streaming"));
    for(const [name,value]of [["Initial rooms",room.initial_rooms.active_rooms+" / "+room.initial_rooms.registered_rooms],["Rooms tested",room.checked_rooms],["Cached after walkthrough",room.final_rooms.active_rooms],["Evictions",room.final_rooms.unloads],["Eager room nodes",oldRooms?oldRooms.initial_rooms.room_nodes:"Not captured"],["Peak room construction",(room.final_rooms.peak_build_usec/1000).toFixed(2)+" ms"]])p.append(c.el("p",name+": "+value));
   }
   if(idx)p.append(c.el("p","Indexed scenery candidates: "+idx.peak_candidates+" / "+idx.registered+" synthetic patches; exact query parity passed."));
   const region=data.reports["regions-stream"],eagerRegion=data.reports["regions-eager"];
   if(region){
    p.append(c.el("h3","Kingdom and dungeon streaming"));
    for(const [name,value]of [["Initial destinations",region.initial.active+" / "+region.initial.registered],["Transition checks",region.transition_checks],["Scene loads / unloads",region.final.loads+" / "+region.final.unloads],["Deferred scene children",eagerRegion?eagerRegion.initial.nodes:"Not captured"],["Peak construction",(region.final.peak_build_usec/1000).toFixed(2)+" ms"]])p.append(c.el("p",name+": "+value));
   }
   const prep=data.reports.prefetch,delivery=data.reports["pack-delivery"],browser=data.reports.browser;
   if(prep)p.append(c.el("p","Prepared kingdom transfer: "+(prep.prepared_transition_usec/1000).toFixed(2)+" ms; peak individual step "+(prep.peak_step_usec/1000).toFixed(2)+" ms."));
   if(delivery){
    p.append(c.el("h3","Downloadable content"));
    p.append(c.el("p","Base PCK: "+delivery.base_bytes.toLocaleString()+" bytes; optional packs: "+delivery.optional_bytes.toLocaleString()+" bytes."));
    p.append(c.el("p","Minimal Web runtime delivery test: "+(browser&&browser.both_ready&&browser.corrupt_rejected&&browser.cache_hit?"Passed":"Not verified")+"; not full-game browser QA."));
   }
   const registry=data.reports.registry;
   if(registry){
    p.append(c.el("h3","Destination registry"));
    p.append(c.el("p","Schema "+registry.schema+"; "+registry.cell_checks.toLocaleString()+" exact rail-cell checks; mainland remains resident."));
    for(const d of registry.destinations)p.append(c.el("p",d.name+" | "+d.kind+" | v"+d.version+" | "+d.residency+" | optional: "+(d.optional_packs.join(", ")||"none")));
   }
   const moduleResult=data.reports.module;
   const layouts=await c.api("region-modules");
   if(document.getElementById("page-title").textContent!=="Performance lab")return;
   p.append(c.el("h3","Region module inspector"));
   for(const d of layouts.modules){
    p.append(c.el("p",d.name+" | schema "+d.schema+" | "+d.objects.length+" authored objects | read-only"));
    const counts={};for(const r of d.objects)counts[r.kind]=(counts[r.kind]||0)+1;
    p.append(c.el("p",Object.entries(counts).map(([k,v])=>k+": "+v).join(" | ")));
   }
   for(const id of layouts.editableRegions||[]){
    const panel=c.el("div",undefined,"fields");
    panel.append(c.el("h3",id.replaceAll("_"," ")+" - landmark editor"));
    const status=c.el("p","Cosmetic labels only. Collision and dependencies are protected.");
    status.setAttribute("role","status");
    const preview=c.el("div",undefined,"objective-card");
    preview.setAttribute("aria-label","Validated landmark changes");
    const invalidate=()=>{revision=null;preview.replaceChildren()};
    const select=c.el("select"),label=c.el("input"),coords=["X","Y","Z"].map(axis=>{const input=c.el("input");input.type="number";input.step=".1";input.placeholder=axis;return input});
    label.maxLength=80;label.setAttribute("aria-label","Landmark text");select.setAttribute("aria-label","Landmark");
    coords.forEach((input,i)=>input.setAttribute("aria-label",["X","Y","Z"][i]));
    let draft=null,revision=null;
    function choose(){const r=draft.layout.objects[Number(select.value)];label.value=r.text;coords.forEach((x,i)=>x.value=r.position[i])}
    async function load(){draft=await c.api("region-edit?id="+id);invalidate();select.replaceChildren();draft.layout.objects.forEach((r,i)=>{if(r.kind==="label"){const o=c.el("option",r.text);o.value=String(i);select.append(o)}});choose()}
    select.onchange=choose;
    const edit=c.button("Update label",()=>{const r=draft.layout.objects[Number(select.value)],position=coords.map(x=>Number(x.value));if(coords.some(x=>x.value==="")||!position.every(Number.isFinite)||position[1]<.5||position[1]>12||!label.value.trim()){status.textContent="Enter valid coordinates (height 0.5–12) and readable label text.";return}r.text=label.value;r.position=position;select.options[select.selectedIndex].textContent=r.text;invalidate();status.textContent="Draft changed; validate before apply."});
    const validate=c.button("Validate",()=>c.act(async()=>{invalidate();const r=await c.api("region-validate",{id,draft});revision=r.revision;status.textContent=r.changes.length+" changed labels. Collision unchanged.";for(const d of r.details||[]){const row=c.el("div");row.append(c.el("p","Placement "+d.index+" — "+d.before.text+" → "+d.after.text),c.el("p",d.before.position.join(", ")+" → "+d.after.position.join(", "),"mono"));preview.append(row)}}));
    const apply=c.button("Apply locally",()=>c.act(async()=>{if(!revision||!window.confirm("Apply validated labels to local source?"))return;await c.api("region-apply",{id,draft,revision,confirm:"APPLY REGION LOCALLY"});await load();status.textContent="Applied to local source. Rebuild game to see changes."}));
    const rollback=c.button("Rollback last apply",()=>c.act(async()=>{if(!window.confirm("Restore the previous local layout?"))return;await c.api("region-rollback",{id,revision:draft.baseRevision,confirm:"ROLLBACK REGION LOCALLY"});await load();status.textContent="Previous layout restored."}));
    await load();panel.append(select,label,...coords,edit,validate,apply,rollback,status,preview);p.append(panel);
   }
   // Narrative copy editor uses its own revision and confirmation; no gameplay fields.
   const story=c.el("section",undefined,"panel section");
   story.append(c.el("h3","Narrative workshop"),c.el("p","Edit existing greetings and quest briefs. Stable IDs, objectives and rewards are protected."));
   p.append(story);
   let storyDraft=await c.api("narrative-edit"),storyRevision=null;
   const storyStatus=c.el("p","No validated narrative changes yet."),storyPreview=c.el("div",undefined,"objective-card"),storyFields=c.el("div",undefined,"fields");
   storyPreview.setAttribute("aria-label","Validated narrative changes");
   const invalidateStory=()=>{storyRevision=null;storyPreview.replaceChildren();storyStatus.textContent="Draft changed; validate before apply."};
   function storyInput(label,value,update,max){
    const wrap=c.el("label",label),input=c.el("textarea");
    input.value=value;input.maxLength=max;input.setAttribute("aria-label",label);
    input.oninput=()=>{update(input.value);invalidateStory()};wrap.append(input);storyFields.append(wrap);
   }
   function drawStory(){
    storyFields.replaceChildren();
    for(const [id,value] of Object.entries(storyDraft.content.npcs))storyInput("Greeting: "+id,value,v=>storyDraft.content.npcs[id]=v,300);
    for(const [id,record] of Object.entries(storyDraft.content.quests)){
     storyInput("Quest name: "+id,record.name,v=>record.name=v,80);
     storyInput("Quest brief: "+id,record.ask,v=>record.ask=v,400);
    }
   }
   drawStory();
   story.append(storyFields,c.button("Validate narrative",()=>c.act(async()=>{
    invalidateStory();const result=await c.api("narrative-validate",{draft:storyDraft});storyRevision=result.revision;
    storyStatus.textContent=result.details.length+" validated text changes";
    for(const d of result.details)storyPreview.append(c.el("p",d.kind+" / "+d.id+" / "+d.field),c.el("p",d.before+" ? "+d.after));
   })),c.button("Apply narrative locally",()=>c.act(async()=>{
    if(!storyRevision||!window.confirm("Apply validated narrative text to local source?"))return;
    storyDraft=await c.api("narrative-apply",{draft:storyDraft,revision:storyRevision,confirm:"APPLY NARRATIVE LOCALLY"});drawStory();invalidateStory();storyStatus.textContent="Narrative applied locally.";
   })),c.button("Rollback narrative",()=>c.act(async()=>{
    if(!window.confirm("Restore previous narrative text?"))return;
    storyDraft=await c.api("narrative-rollback",{revision:storyDraft.baseRevision,confirm:"ROLLBACK NARRATIVE LOCALLY"});drawStory();invalidateStory();storyStatus.textContent="Previous narrative restored.";
   })),storyStatus,storyPreview);
   if(layouts.pilot){
    const model=await c.api("pilot-draft");if(!root.isConnected)return;
    let draft=structuredClone(model.draft);
    const d=draft.layout,[x,z,w,h]=d.bounds;
    p.append(c.el("h3","Willowmere layout pilot"));
    p.append(c.el("p",d.objects.length+" placements | QA-only | Not a playable destination. Top-down object footprint preview."));
    const ns="http://www.w3.org/2000/svg",svg=document.createElementNS(ns,"svg");
    svg.setAttribute("viewBox",[x,z,w,h].join(" "));
    svg.setAttribute("role","img");svg.setAttribute("aria-label","Willowmere pilot layout");
    svg.style.cssText="display:block;width:100%;max-width:420px;aspect-ratio:1;background:#dce2c6;border:1px solid #5b755b;border-radius:8px";
    function shape(tag,attrs){const e=document.createElementNS(ns,tag);for(const [key,val] of Object.entries(attrs))e.setAttribute(key,String(val));svg.append(e);return e}
    const inspector=c.el("div",undefined,"fields"),select=c.el("select"),message=c.el("p","Select a placement to edit its position in a local draft.","help");
    d.objects.forEach((r,i)=>{const o=c.el("option",(i+1)+" ? "+r.kind+(r.text?" ? "+r.text:""));o.value=String(i);select.append(o)});
    const shapes=[];
    const coordinates=["X","Y","Z"].map(axis=>{const wrap=c.el("label",undefined,"field"),input=c.el("input");input.type="number";input.step=".1";wrap.append(c.el("span",axis),input);inspector.append(wrap);return input});
    function choose(i){select.value=String(i);coordinates.forEach((input,j)=>input.value=d.objects[i].position[j]);shapes.forEach((shape,k)=>{shape.setAttribute("opacity",k===i?1:.65);shape.setAttribute("stroke",k===i?"#f0a02e":d.objects[k].solid?"#4f3927":"none")})}
    for(const [i,r] of d.objects.entries()){
     const [px,,pz]=r.position;let e;
     if(r.kind==="label"){e=shape("text",{x:px,y:pz,"font-size":.7,"text-anchor":"middle",fill:"#223c2c"});e.textContent=r.text}
     else if(r.kind==="box"||r.kind==="prism"){
      const [a,,b]=r.size;
      e=shape("rect",{x:px-a/2,y:pz-b/2,width:a,height:b,fill:r.solid?"#855f41":r.kind==="prism"?"#8daab6":r.material==="wood"?"#b39a72":"#c2c3a1",opacity:r.kind==="prism"?.65:1,stroke:r.solid?"#4f3927":"none","stroke-width":.10});
     }else e=shape("circle",{cx:px,cy:pz,r:r.kind==="tree"?.65:.20,fill:r.kind==="tree"?"#4b8065":"#d8b45b"});
     shapes.push(e);e.style.cursor="pointer";e.addEventListener("click",()=>choose(i));
     if(r.kind!=="label"){const t=document.createElementNS(ns,"title");t.textContent=r.kind+" ? "+px+", "+pz+(r.solid?" ? solid":"");e.append(t)}
    }
    const toolbar=c.el("div",undefined,"map-toolbar");
    const edit=c.button("Update placement",()=>{const i=Number(select.value),r=d.objects[i],old=r.position.slice(),next=coordinates.map(input=>Number(input.value));if(coordinates.some(input=>input.value==="")||!next.every(Number.isFinite)||next[0]<x||next[0]>x+w||next[2]<z||next[2]>z+h||next[1]<-20||next[1]>30){message.textContent="Coordinates outside module bounds.";return}r.position=next;const shape=shapes[i];if(r.kind==="box"||r.kind==="prism"){shape.setAttribute("x",next[0]-r.size[0]/2);shape.setAttribute("y",next[2]-r.size[2]/2)}else if(r.kind==="label"){shape.setAttribute("x",next[0]);shape.setAttribute("y",next[2])}else{shape.setAttribute("cx",next[0]);shape.setAttribute("cy",next[2])}message.textContent="Placement updated in draft; validate before saving."});
    const validate=c.button("Validate draft",()=>c.act(async()=>{const result=await c.api("pilot-validate",{draft});message.textContent=result.objects+" placements; "+result.changes.join(", ")+"; dependencies: "+result.optionalPacks.join(", ")}));
    const save=c.button("Save local draft",()=>c.act(async()=>{const result=await c.api("pilot-save",{draft});message.textContent="Saved local draft: "+result.changes.length+" changes. Source untouched."}));
    select.onchange=()=>choose(Number(select.value));choose(0);toolbar.append(select,edit,validate,save);p.append(svg,toolbar,inspector,message);p.append(c.el("p","Brown outlines: solid obstacles ? green: trees ? gold: poles and fixtures. This is a schematic, not runtime collision certification.","help"));
   }
   if(moduleResult)p.append(c.el("p","Module QA: "+moduleResult.matching_scene_children+" matching scene children; "+moduleResult.invalid_cases_rejected+" invalid cases rejected. Willowmere is an isolated pilot only."));
   if(pack)p.append(c.el("p","Local pack prototype: "+pack.bytes.toLocaleString()+" bytes. Not a deployed download."));
   if(a)p.append(c.el("p","Last release audit: "+a.checks.filter(x=>x.pass).length+"/"+a.checks.length+" passed; "+a.checkedAt));
   p.append(c.el("p","No production deployment, real-user FPS or memory claim is inferred from these local snapshots.","help"));
  });
 }
 function render(tab,root,c){
  if(tab==="performance")return performanceLab(root,c);
  if(tab==="economy_lab")return economyLab(root,c);
  if(tab==="abilities")return abilities(root,c);
  if(tab==="map")return c.act(async()=>{const geometry=await c.api("geometry");if(root.isConnected&&document.getElementById("page-title").textContent==="World builder")worldMap(root,c,geometry)});
  if(tab==="solo")return c.act(async()=>{soloCache=await c.api("solo");if(document.getElementById("page-title").textContent==="Solo ability library")solo(root,c,soloCache)});
  if(tab==="assets")return c.act(()=>assets(root,c));
 }
 return {render,ingredients,objectives};
})();
