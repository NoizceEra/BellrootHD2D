 "use strict";
const MODES=Object.freeze({ranked:2,team2:4,team3:6,tournament4:4});
function createQueue({valid,blocked,start,send,clock=Date.now,rating=()=>1000,max=100}){
 const entries=new Map();let draining=false,dirty=false;
 const status=(e,message,queued=false)=>send(e.ws,{type:"duel_queue_state",mode:e.mode,message,queued});
 function leave(p,message="Queue left."){
  const e=entries.get(p);if(!e)return false;entries.delete(p);status(e,message);return true;
 }
 function prune(){
  for(const e of entries.values())if(clock()>=e.expires||!valid(e.ws,e.p)||e.p.characterId!==e.character||e.p.accountId!==e.account||e.p.inst!==e.inst)leave(e.p,"Queue expired or unavailable.");
 }
 async function drain(){
  if(draining){dirty=true;return}draining=true;
  try{
   do{
    dirty=false;prune();
    const snapshot=[...entries.values()];
    for(const seed of snapshot){
     if(entries.get(seed.p)!==seed)continue;
     const pool=snapshot.filter(e=>e!==seed&&e.mode===seed.mode&&e.inst===seed.inst&&entries.get(e.p)===e);
     if(seed.mode==="ranked")pool.sort((a,b)=>Math.abs(rating(a.p)-rating(seed.p))-Math.abs(rating(b.p)-rating(seed.p)));
     const selected=[seed];
     for(const e of pool){
      if(selected.length===MODES[seed.mode])break;
      if(selected.some(x=>x.account===e.account))continue;
      let denied=false;
      for(const x of selected){try{if(await blocked(x.p,e.p)){denied=true;break}}catch{denied=true;break}}
      if(!denied)selected.push(e);
     }
     if(selected.length!==MODES[seed.mode]||!selected.every(e=>entries.get(e.p)===e&&clock()<e.expires&&valid(e.ws,e.p)&&e.p.characterId===e.character&&e.p.accountId===e.account&&e.p.inst===e.inst))continue;
     for(const e of selected)entries.delete(e.p);
     if(!start(seed.mode,selected))for(const e of selected)status(e,"Match no longer available. Rejoin to try again.");
    }
   }while(dirty);
  }finally{draining=false}
 }
 async function join(ws,p,mode){
  prune();
  if(!Object.hasOwn(MODES,mode)||!valid(ws,p)||entries.has(p)||[...entries.values()].some(e=>e.account===p.accountId)||entries.size>=max)return false;
  const e={ws,p,mode,character:p.characterId,account:p.accountId,inst:p.inst,expires:clock()+60000};entries.set(p,e);status(e,"Queued: "+mode+".",true);await drain();return true;
 }
 return {join,leave,has:p=>entries.has(p),tick:prune,stats:()=>entries.size};
}
module.exports={createQueue,MODES};
