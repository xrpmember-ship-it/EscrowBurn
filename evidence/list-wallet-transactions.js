// Transactions of a set of accounts between two validated ledgers of the main network.
// The accounts file is a snapshot of fetch-mainnet-escrows.js or any JSON with wallets: [{n, address}].
// Usage: node list-wallet-transactions.js <accounts.json> <ledger_min> <ledger_max> <out.json>
const fs=require('fs');const snap=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
const MIN=Number(process.argv[3]),MAX=Number(process.argv[4]);const RPC='https://xrplcluster.com/';const E=946684800;
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function rpc(method,params){for(let i=0;i<6;i++){try{const r=await fetch(RPC,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({method,params:[params]})});const j=await r.json();if(j.result&&j.result.error==='slowDown'){await sleep(1500);continue}return j.result}catch(e){await sleep(1500)}}throw new Error('unreachable')}
(async()=>{const seen=new Map();
for(const w of snap.wallets){let marker,n=0;do{const res=await rpc('account_tx',{account:w.address,ledger_index_min:MIN,ledger_index_max:MAX,limit:200,forward:true,marker});if(res.error)throw new Error(res.error+' '+w.address);for(const t of res.transactions){n++;const tx=t.tx||t.tx_json;const h=tx.hash||t.hash;if(!seen.has(h))seen.set(h,{hash:h,ledger:tx.ledger_index||t.ledger_index,date:new Date((tx.date+E)*1000).toISOString(),type:tx.TransactionType,account:tx.Account,owner:tx.Owner,destination:tx.Destination,amount:typeof tx.Amount==='string'?tx.Amount:(tx.DeliverMax||tx.Amount),result:t.meta.TransactionResult,delivered:t.meta.delivered_amount,finishAfter:tx.FinishAfter?new Date((tx.FinishAfter+E)*1000).toISOString().slice(0,10):undefined,offerSequence:tx.OfferSequence,signers:tx.Signers?tx.Signers.length:0})}marker=res.marker}while(marker);console.log('#'+w.n,w.address,'transactions',n);await sleep(250)}
const all=[...seen.values()].sort((a,b)=>a.ledger-b.ledger);fs.writeFileSync(process.argv[5],JSON.stringify({source:RPC,ledger_min:MIN,ledger_max:MAX,transactions:all},null,1));
const name=new Map(snap.wallets.map(w=>[w.address,'#'+String(w.n).padStart(2,'0')]));const nm=a=>name.get(a)||a;
for(const t of all)console.log(t.ledger,t.date,t.type,t.result,'by',nm(t.account),t.owner?'owner '+nm(t.owner):'',t.destination?'to '+nm(t.destination):'',typeof t.amount==='string'?Number(BigInt(t.amount)/1000000n)+' XRP':JSON.stringify(t.amount)||'',t.finishAfter||'','signers',t.signers);
const c={};for(const t of all)c[t.type+' '+t.result]=(c[t.type+' '+t.result]||0)+1;console.log(JSON.stringify(c))})();
