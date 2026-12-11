"use strict";
// Data-only catalog. Fail closed before opening a listener on invalid content.
const {createHash}=require("node:crypto");
const source=require("./content/world.json");
const baseline=require("./content/compatibility.json");
const {MAPS,standable}=require("./world_movement");
const idOk=s=>typeof s==="string"&&/^[a-z][a-z0-9_]{0,63}$/.test(s)&&!["constructor","prototype","__proto__"].includes(s);
const record=v=>v!==null&&typeof v==="object"&&!Array.isArray(v);
const number=(n,min,max)=>typeof n==="number"&&Number.isFinite(n)&&n>=min&&n<=max;
const integer=(n,min,max)=>Number.isSafeInteger(n)&&number(n,min,max);
const label=s=>typeof s==="string"&&s.trim().length>0&&s.length<=120;
const active=i=>!!i&&(i.status===undefined||i.status==="active");
const index=rows=>Object.fromEntries(rows.map(r=>[r.id,r]));
function freeze(v){if(v&&typeof v==="object"){for(const x of Object.values(v))freeze(x);Object.freeze(v)}return v}
function validate(raw,lock=baseline){
 const errors=[],check=(ok,msg)=>{if(!ok)errors.push(msg);return ok};
 if(!record(raw)||raw.version!==1)throw Error("content: expected schema version 1");
 for(const k of ["callings","regions","behaviours"])if(!record(raw[k]))errors.push(k+": object required");
 for(const k of ["items","recipes","quests"])if(!Array.isArray(raw[k]))errors.push(k+": array required");
 if(errors.length)throw Error(errors.join("\n"));
 const unique=(rows,what)=>{
  const out=Object.create(null);
  for(const r of rows){if(!check(record(r)&&idOk(r.id),what+": invalid id"))continue;
   if(check(!Object.hasOwn(out,r.id),what+": duplicate "+r.id))out[r.id]=r;
  }return out;
 };
 const items=unique(raw.items,"item"),recipes=unique(raw.recipes,"recipe"),quests=unique(raw.quests,"quest");
 const steps=Object.create(null),stepOwners=Object.create(null),enemies=new Map(),sites=new Map();
 for(const [id,i]of Object.entries(items)){
  check(label(i.name)&&["material","weapon","armour"].includes(i.kind),id+": invalid item name/kind");
  check(i.status===undefined||["active","disabled","retired"].includes(i.status),id+": invalid status");
  for(const key of ["buy","sell","stock"])if(i[key]!==undefined)check(integer(i[key],0,1000000),id+": invalid "+key);
  if(i.buy>0)check(integer(i.stock,1,1000000),id+": purchasable item requires stock");
  if(i.kind!=="material")check(idOk(i.style)&&integer(i.tier,0,4)&&id===""+(i.kind==="weapon"?"w_":"a_")+i.style+i.tier,id+": invalid gear identity");
  check(i.reward===undefined||typeof i.reward==="boolean",id+": invalid reward flag");
  check(i.provision===undefined||(i.provision===true&&i.kind==="material"&&!i.reward&&!i.buy),id+": invalid provision identity");
  if(i.reward===true)check(i.kind==="material"&&active(i),id+": reward must be active material");
 }
 for(const [id,c]of Object.entries(raw.callings)){
  if(!check(idOk(id)&&record(c)&&label(c.name)&&idOk(c.weapon)&&idOk(c.armour),"calling: invalid "+id))continue;
  for(const [prefix,kind,style]of [["w","weapon",c.weapon],["a","armour",c.armour]])for(let tier=0;tier<=2;tier++){
   const i=items[prefix+"_"+style+tier];check(i&&i.kind===kind&&active(i),"calling "+id+": missing/retired legacy kit "+prefix+"_"+style+tier);
  }
 }
 // New callings/maps need code/geometry/DB contract migrations, not data-only changes.
 check(Object.keys(raw.callings).sort().join(",")===lock.callings.slice().sort().join(","),"calling set requires explicit schema/client migration");
 check(Object.keys(raw.regions).sort().join(",")===Object.keys(MAPS).sort().join(","),"region set requires verified geometry/client integration");
 for(const [id,r]of Object.entries(recipes)){
  const output=items[r.output];
  const cooking=r.profession==="cooking";
  check(id===r.output&&output&&(cooking?output.provision===true:output.kind!=="material"&&output.tier>0)&&label(r.name)&&integer(r.coins,0,1000000),id+": invalid recipe output");
  check(cooking?integer(r.mastery,0,1000)&&integer(r.experience,1,5)&&["chimecross","willowmere_fen"].includes(r.station):r.profession===undefined&&r.mastery===undefined&&r.experience===undefined&&r.station===undefined,id+": invalid recipe profession");
  if(!check(record(r.materials)&&Object.keys(r.materials).length>0,id+": invalid ingredients"))continue;
  for(const [key,n]of Object.entries(r.materials))check(items[key]?.kind==="material"&&!items[key].provision&&active(items[key])&&integer(n,1,999),id+": invalid ingredient "+key);
 }
 for(const [id,q]of Object.entries(quests)){
  if(!check(label(q.name)&&Object.hasOwn(raw.regions,q.region)&&Array.isArray(q.steps)&&q.steps.length>0,id+": invalid quest"))continue;
  for(const s of q.steps){
   if(!check(record(s)&&idOk(s.id)&&label(s.name)&&integer(s.goal,1,5),id+": invalid step"))continue;
   check(!Object.hasOwn(steps,s.id),s.id+": duplicate objective");steps[s.id]=s;stepOwners[s.id]=id;
  }
 }
 // Shared combat balance is deliberately separate from solo RPG effects.
 const combat=raw.combat;
 if(check(record(combat)&&record(combat.callings)&&Array.isArray(combat.slots),"combat: missing contract")){
  check(integer(combat.energy,20,200)&&number(combat.regen,0.5,20)&&integer(combat.globalMs,500,5000),"combat: invalid resource budget");
  check(combat.slots.length===4,"combat: four slots required");
  for(const slot of combat.slots)check(record(slot)&&integer(slot.cost,0,combat.energy)&&number(slot.multiplier,.1,3),"combat: invalid slot");
  check(Object.keys(combat.callings).sort().join(",")===Object.keys(raw.callings).sort().join(","),"combat: calling coverage");
  for(const [id,c]of Object.entries(combat.callings)){
   if(!check(record(c)&&integer(c.damage,1,50)&&Array.isArray(c.names)&&Array.isArray(c.cooldowns)&&c.names.length===4&&c.cooldowns.length===4,id+": combat definition"))continue;
   for(let i=0;i<4;i++){
    check(c.names[i]===null?c.cooldowns[i]===null:label(c.names[i])&&integer(c.cooldowns[i],combat.globalMs,60000),id+": invalid attack slot "+i);
    check(lock.attackSlots?.[id]?.[i]===(c.names[i]!==null),id+": attack slot availability requires an engine contract change");
   }
   const effects={bellstaff:["ward",1,25],bow:["mark",5,35],blades:["combo",110,180],hammer:["delay",500,2000],windhook:["narrow",.2,1.2]};
   const spec=effects[id],t=c.tactic;
   if(spec)check(record(t)&&t.id==="tactic"&&t.effect===spec[0]&&label(t.name)&&integer(t.cost,8,combat.energy)&&integer(t.cooldown,Math.max(6000,combat.globalMs+1000),60000)&&(t.effect==="narrow"?number(t.strength,spec[1],spec[2]):integer(t.strength,spec[1],spec[2])),id+": invalid tactical art");
   else check(t===undefined,id+": unsupported tactical art");
   // Support effects remain implemented by the vitals engine; do not invent new IDs.
   const expected=["hammer","blades"].includes(id)?"guard":"mend";
   check(record(c.support)&&c.support.id===expected&&label(c.support.name)&&integer(c.support.cost,0,combat.energy)&&integer(c.support.cooldown,combat.globalMs,60000),id+": invalid support");
  }
  const r=combat.revive;check(record(r)&&r.id==="revive"&&label(r.name)&&integer(r.cost,0,combat.energy)&&integer(r.cooldown,combat.globalMs,60000),"combat: invalid revive");
 }
 const rewardItem=id=>items[id]?.reward===true&&active(items[id]);
 for(const id of lock.requiredRewards)check(rewardItem(id),id+": fixed server reward required");
 for(const id of lock.requiredSteps)check(Object.hasOwn(steps,id),id+": fixed server objective required");
 for(const [id,r]of Object.entries(raw.regions)){
  if(!check(record(r)&&label(r.name)&&label(r.event)&&Array.isArray(r.enemies)&&Array.isArray(r.sites),id+": invalid region"))continue;
  const cfg=MAPS[id];
  const safe=(x,z)=>{if(!cfg||!number(x,-5000,5000)||!number(z,-5000,5000))return false;
   for(let radius=0;radius<=5;radius+=.5)for(let angle=0;angle<8;angle++)if(standable(cfg,x+radius*Math.cos(angle*Math.PI/4),z+radius*Math.sin(angle*Math.PI/4),.5))return true;
   return false};
  check(r.route===null||(id==="chimecross"&&r.route==="reedmarsh")||(id==="reedmarsh"&&r.route==="chimecross"),id+": route requires client integration");
  check(r.sites.length>=2&&r.sites.length<=24&&r.enemies.length<=24,id+": invalid region capacity");
  for(const [key,rows]of [["disabledEnemies",r.enemies],["disabledSites",r.sites]]){
   const disabled=r[key]??[];
   check(Array.isArray(disabled)&&new Set(disabled).size===disabled.length&&disabled.every(x=>rows.some(row=>Array.isArray(row)&&row[0]===x)),id+": invalid "+key);
  }
  check(r.sites.length-(Array.isArray(r.disabledSites)?r.disabledSites.length:0)>=2,id+": event needs two active sites");
  check(record(r.eventReward)&&rewardItem(r.eventReward.item)&&(!r.eventReward.quest||Object.hasOwn(steps,r.eventReward.quest))&&integer(r.eventReward.xp,0,200)&&integer(r.eventReward.coins,0,50),id+": invalid event reward");
  check(integer(r.eventActiveMs,30000,300000),id+": invalid event active duration");
  const g=r.fieldGuide;
  check(record(g)&&label(g.theme)&&label(g.guide)&&label(g.lore)&&label(g.tip)&&Array.isArray(g.weather)&&g.weather.length===3&&g.weather.every(label),id+": invalid field guide");
  for(const e of r.enemies){
   if(!check(Array.isArray(e)&&e.length===6&&idOk(e[0])&&label(e[1])&&idOk(e[2])&&safe(e[3],e[4])&&integer(e[5],1,100000),id+": invalid enemy "+JSON.stringify(e)))continue;
   check(!enemies.has(e[0]),"duplicate enemy "+e[0]);enemies.set(e[0],id);
   check(Object.hasOwn(raw.behaviours,e[0]),e[0]+": missing behaviour");
  }
  for(const s of r.sites){
   if(!check(Array.isArray(s)&&s.length===5&&idOk(s[0])&&label(s[1])&&safe(s[2],s[3])&&rewardItem(s[4]),id+": invalid site "+JSON.stringify(s)))continue;
   check(!sites.has(s[0]),"duplicate site "+s[0]);sites.set(s[0],id);
  }
 }
 for(const [id,b]of Object.entries(raw.behaviours)){
  check(enemies.has(id),id+": orphan behaviour");
  if(!check(record(b)&&number(b.speed,.1,5)&&number(b.leash,1,20)&&idOk(b.pattern)&&record(b.pulse),id+": invalid behaviour"))continue;
  if(b.reward!==undefined){
   const r=b.reward;
   check(record(r)&&rewardItem(r.item)&&integer(r.xp,0,100)&&integer(r.coins,0,20)&&(!r.quest||Object.hasOwn(steps,r.quest)),id+": invalid creature reward");
  }
  const p=b.pulse;
  check(integer(p.windup,500,10000)&&number(p.radius,.5,10)&&integer(p.damage,0,100)&&integer(p.cost,0,100)&&integer(p.interval,1000,60000)&&p.interval>=p.windup,id+": invalid pulse");
 }
 for(const [kind,current]of [["items",items],["quests",quests],["steps",steps]])for(const id of lock[kind])check(Object.hasOwn(current,id),kind+": saved ID removed: "+id);
 // Old IDs may not be repurposed (names/prices can change, identity cannot).
 for(const [id,owner]of Object.entries(lock.enemyOwners||{}))check(enemies.get(id)===owner,id+": enemy identity removed or moved; disable instead");
 for(const [id,owner]of Object.entries(lock.siteOwners||{}))check(sites.get(id)===owner,id+": site identity removed or moved; disable instead");
 for(const [id,owner]of Object.entries(lock.stepOwners||{}))check(stepOwners[id]===owner,id+": objective owner changed");
 for(const [id,identity]of Object.entries(lock.callingIdentity||{})){
  const c=raw.callings[id];if(c)check(JSON.stringify([c.weapon,c.armour])===JSON.stringify(identity),id+": calling kit identity changed");
 }
 for(const [id,identity]of Object.entries(lock.itemIdentity||{})){
  const i=items[id];if(i)check(JSON.stringify([i.kind,i.style||null,i.tier??null])===JSON.stringify(identity),id+": persistent identity changed");
 }
 if(errors.length)throw Error("Content validation failed:\n"+errors.join("\n"));
 return {items,recipes,quests,steps};
}
function compile(raw,lock=baseline){
 const data=structuredClone(raw),v=validate(data,lock);
 const items=Object.create(null),recipes=Object.create(null);
 for(const [id,i]of Object.entries(v.items))items[id]=active(i)?i:{...i,buy:0,stock:0};
 for(const [id,r]of Object.entries(v.recipes))if(active(items[r.output]))recipes[id]=r;
 const regions=Object.fromEntries(Object.entries(data.regions).map(([id,r])=>[id,{...r,enemies:r.enemies.filter(e=>!(r.disabledEnemies||[]).includes(e[0])),sites:r.sites.filter(s=>!(r.disabledSites||[]).includes(s[0]))}]));
 return freeze({data,items,recipes,combat:data.combat,callings:data.callings,regions,behaviours:data.behaviours,quests:data.quests,
  rewardItems:Object.keys(items).filter(id=>items[id].reward===true&&active(items[id])),
  questSteps:Object.keys(v.steps),
  revision:createHash("sha256").update(JSON.stringify(data)).digest("hex").slice(0,16)});
}
const content=compile(source);
module.exports={content,compile,validate,active,idOk,baseline};
