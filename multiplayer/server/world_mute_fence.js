"use strict";
// Strict realm only. The stable peer-id moderation response deliberately
// remains immediate and uniform (including hidden/fabricated targets).
// Track genuine account-keyed writes separately so a reconnect cannot load
// pre-acknowledgement policy while a durable mutation is waiting in storage.
function createMuteFence(write){
 const accounts=new Map();
 function attempt(account,target,targets,state,prior=null){
  const task=Promise.resolve(prior).then(()=>write(account,target,state.want)).then(ok=>ok===true,()=>false);
  state.promise=task;
  task.then(ok=>{
   if(targets.get(target)!==state)return;
   if(ok){targets.delete(target);if(!targets.size&&accounts.get(account)===targets)accounts.delete(account)}
   else state.promise=null; // Keep the last acknowledged intent; retry at next selection.
  });
  return task;
 }
 function queue(account,target,want){
  let targets=accounts.get(account);
  if(!targets)accounts.set(account,targets=new Map());
  const previous=targets.get(target),state={want,promise:null};
  targets.set(target,state);
  // An earlier INSERT/DELETE for this pair must finish before its replacement.
  return attempt(account,target,targets,state,previous?.promise);
 }
 async function settle(account){
  for(;;){
   const targets=accounts.get(account);
   if(!targets?.size)return true;
   const snapshot=[...targets.entries()];
   const results=await Promise.all(snapshot.map(([target,state])=>state.promise||attempt(account,target,targets,state)));
   // Do not admit on an unresolved failed intent. A later selection can
   // retry after recovery. A newer opposite intent supersedes an older failure.
   if(results.some((ok,i)=>!ok&&targets.get(snapshot[i][0])===snapshot[i][1]))return false;
  }
 }
 return {queue,settle};
}
module.exports={createMuteFence};
