"use strict";
// Explicit individual consent; guild membership comes from a server resolver.
function createGuildQueue({valid,guildFor,blocked,start,send,clock=Date.now,max=24}){
 const entries=new Map(),pending=new Map();let draining=false,dirty=false;
 const status=(e,message,queued=false)=>send(e.ws,{type:"duel_queue_state",mode:"guild2",message,queued});
 const current=e=>entries.get(e.p)===e&&clock()<e.expires&&valid(e.ws,e.p)&&e.p.accountId===e.account&&e.p.characterId===e.character&&e.p.inst===e.inst;
 function leave(p,message="Guild queue left."){
  pending.delete(p);const e=entries.get(p);if(!e)return false;
  entries.delete(p);status(e,message);return true;
 }
 function tick(){for(const e of entries.values())if(!current(e))leave(e.p,"Guild queue unavailable.")}
 async function drain(){
  if(draining){dirty=true;return}draining=true;
  try{
   do{
    dirty=false;tick();
    const groups=new Map();
    for(const e of entries.values()){
     if(!groups.has(e.inst))groups.set(e.inst,new Map());
     const g=groups.get(e.inst);if(!g.has(e.guild))g.set(e.guild,[]);g.get(e.guild).push(e);
    }
    for(const g of groups.values()){
     const pairs=[...g.values()].map(es=>es.filter(current)).filter(es=>es.length>=2);
     for(let i=0;i<pairs.length;i++)for(let j=i+1;j<pairs.length;j++){
      const a=pairs[i].filter(current).slice(0,2),b=pairs[j].filter(current).slice(0,2);
      if(a.length!==2||b.length!==2)continue;
      const chosen=[a[0],b[0],a[1],b[1]];
      if(new Set(chosen.map(e=>e.account)).size!==4)continue;
      let okay=true;
      try{
       for(const e of chosen){if(await guildFor(e.p)!==e.guild){leave(e.p,"Guild membership changed.");okay=false;}}
       for(let x=0;x<chosen.length&&okay;x++)for(let y=x+1;y<chosen.length&&okay;y++)if(await blocked(chosen[x].p,chosen[y].p))okay=false;
      }catch{okay=false}
      if(!okay||!chosen.every(current))continue;
      for(const e of chosen)entries.delete(e.p);
      if(!start("guild2",chosen))for(const e of chosen)status(e,"Match no longer available.");
     }
    }
   }while(dirty)
  }finally{draining=false}
 }
 async function join(ws,p){
  tick();if(!valid(ws,p)||entries.has(p)||pending.has(p)||entries.size>=max)return false;
  const token={};pending.set(p,token);const account=p.accountId,character=p.characterId,inst=p.inst;
  let guild;try{guild=await guildFor(p)}catch{if(pending.get(p)===token)pending.delete(p);return false}
  if(pending.get(p)!==token)return false;pending.delete(p);
  if(!guild||!valid(ws,p)||p.accountId!==account||p.characterId!==character||p.inst!==inst||entries.size>=max||[...entries.values()].some(e=>e.account===account))return false;
  const e={ws,p,account,character,inst,guild,expires:clock()+60000};entries.set(p,e);status(e,"Queued for guild 2v2.",true);await drain();return true;
 }
 return {join,leave,tick,has:p=>entries.has(p)||pending.has(p),stats:()=>entries.size};
}
module.exports={createGuildQueue};
