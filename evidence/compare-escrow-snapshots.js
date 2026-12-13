// Compare two snapshots made by private-network/fetch-mainnet-escrows.js: which escrows are gone,
// which are new, and the totals of the newer one.
// Usage: node compare-escrow-snapshots.js <older.json> <newer.json>
const fs=require('fs');const [a,b]=[process.argv[2],process.argv[3]].map(f=>JSON.parse(fs.readFileSync(f,'utf8')));
const E=946684800;const d=t=>new Date((t+E)*1000).toISOString().slice(0,10);
console.log('old ledger',a.ledger_index,a.close_time_human,'total_coins',a.total_coins);
console.log('new ledger',b.ledger_index,b.close_time_human,'total_coins',b.total_coins);
const idx=j=>new Map(j.wallets.flatMap(w=>w.escrows.map(o=>[o.index,{n:w.n,...o}])));
const A=idx(a),B=idx(b);
console.log('gone:');for(const [k,o] of A) if(!B.has(k)) console.log(' #'+o.n,Number(BigInt(o.Amount)/1000000n),'FinishAfter',d(o.FinishAfter),'dest==owner',o.Destination===o.Account,k.slice(0,16));
console.log('new:');for(const [k,o] of B) if(!A.has(k)) console.log(' #'+o.n,Number(BigInt(o.Amount)/1000000n),'FinishAfter',d(o.FinishAfter),'dest==owner',o.Destination===o.Account,'cond',!!o.Condition,'cancel',o.CancelAfter||'-','tx',o.PreviousTxnID,'lgr',o.PreviousTxnLgrSeq);
let c=0,t=0n;for(const w of b.wallets){const s=w.escrows.reduce((x,o)=>x+BigInt(o.Amount),0n);c+=w.escrows.length;t+=s;if(w.escrows.length){const f=w.escrows.map(o=>o.FinishAfter).sort((x,y)=>x-y);console.log('#'+w.n,w.address,w.escrows.length,String(s/1000000n),d(f[0]),d(f[f.length-1]),'bal',Number(BigInt(w.balance)/1000000n))}}
console.log('total',c,String(t/1000000n),'drops',String(t));
const all=b.wallets.flatMap(w=>w.escrows);console.log('self-dest',all.filter(o=>o.Destination===o.Account).length,'cond',all.filter(o=>o.Condition).length,'cancelAfter',all.filter(o=>o.CancelAfter).length,'fields',[...new Set(all.flatMap(o=>Object.keys(o)))].join(','));
const by={};for(const o of all){const m=d(o.FinishAfter).slice(0,7);by[m]=(by[m]||0n)+BigInt(o.Amount)}; console.log(Object.entries(by).sort().map(([m,v])=>m+':'+String(v/1000000000000n)+'M').join(' '));
console.log('balances total XRP', String(b.wallets.reduce((x,w)=>x+BigInt(w.balance),0n)/1000000n), 'old', String(a.wallets.reduce((x,w)=>x+BigInt(w.balance),0n)/1000000n));
