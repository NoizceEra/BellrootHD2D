"use strict";
// LW15: opt-in bounded expiry maintenance. Never opens an extra pool, never
// issues a client command, and never overlaps batches within a process.
function createMarketMaintenance({market,enabled=false,clock=Date.now,intervalMs=60000,batchSize=20}={}){
 if(!Number.isSafeInteger(intervalMs)||intervalMs<1000||!Number.isSafeInteger(batchSize)||batchSize<1||batchSize>20)throw Error("market_maintenance_config");
 let pending=null,stopped=false,lastStart=-Infinity;
 const counters={runs:0,not_ready:0,failures:0,examined:0,returned:0,pending_returns:0,skipped:0};
 function tick(){
  if(stopped||enabled!==true||!market||pending||clock()-lastStart<intervalMs)return false;
  lastStart=clock();counters.runs++;
  pending=(async()=>{
   try{
    if(!await market.ready()){counters.not_ready++;return}
    if(stopped)return;
    const result=await market.expireBatch(batchSize);
    counters.examined+=result.examined;counters.returned+=result.returned;counters.pending_returns+=result.pending;
    counters.skipped+=result.skipped;counters.failures+=result.failed;
   }catch{counters.failures++}
  })().finally(()=>{pending=null});
  return true;
 }
 async function stop(){stopped=true;await pending}
 return {tick,stop,stats:()=>({...counters,enabled:enabled===true&&!!market,busy:!!pending})};
}
module.exports={createMarketMaintenance};
