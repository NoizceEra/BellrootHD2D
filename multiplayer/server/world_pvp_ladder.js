 "use strict";
function createLadder({limit=10000,receiptLimit=50000}={}){
 const rows=new Map(),receipts=new Set();
 const key=p=>JSON.stringify([p.accountId,p.characterId]);
 const row=p=>rows.get(key(p))||{name:p.name,rating:1000,wins:0,losses:0};
 function record(id,a,b,winner){
  if(typeof id!=="string"||!id||receipts.has(id)||receipts.size>=receiptLimit||!a.accountId||!b.accountId||!a.characterId||!b.characterId||a.accountId===b.accountId||![a,b].includes(winner))return false;
  if(rows.size+Number(!rows.has(key(a)))+Number(!rows.has(key(b)))>limit)return false;
  const x={...row(a),name:a.name},y={...row(b),name:b.name};
  const expected=1/(1+10**((y.rating-x.rating)/400)),score=winner===a?1:0;
  const delta=Math.round(24*(score-expected));
  x.rating=Math.max(0,x.rating+delta);y.rating=Math.max(0,y.rating-delta);
  x.wins+=score;x.losses+=1-score;y.wins+=1-score;y.losses+=score;
  rows.set(key(a),x);rows.set(key(b),y);receipts.add(id);return true;
 }
 return {record,rating:p=>row(p).rating,personal:p=>({...row(p)}),top:()=>[...rows.values()].sort((a,b)=>b.rating-a.rating||b.wins-a.wins||a.name.localeCompare(b.name)).slice(0,20).map(r=>({...r}))};
}
module.exports={createLadder};
