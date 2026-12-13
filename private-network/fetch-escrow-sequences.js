// Add to each downloaded escrow the sequence number of the EscrowCreate that made it, which is
// what an EscrowFinish must quote as OfferSequence. Usage: node fetch-escrow-sequences.js <file.json>
const fs = require('fs');
const file = process.argv[2];
const data = JSON.parse(fs.readFileSync(file, 'utf8'));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function rpc(method, params) {
  for (let i = 0; i < 6; i++) {
    try {
      const r = await fetch(data.source, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ method, params: [params] }) });
      const j = await r.json();
      if (j.result && (j.result.error === 'slowDown' || j.result.error === 'txnNotFound')) { await sleep(1500); continue; }
      return j.result;
    } catch (e) { await sleep(1500); }
  }
  throw new Error('unreachable ' + JSON.stringify(params));
}
(async () => {
  let n = 0, tickets = 0;
  for (const w of data.wallets) for (const e of w.escrows) {
    const tx = await rpc('tx', { transaction: e.PreviousTxnID, binary: false });
    const t = tx.tx_json || tx;
    if (t.TransactionType !== 'EscrowCreate' || t.Account !== e.Account) throw new Error('unexpected creator for ' + e.index);
    e.CreateSequence = t.Sequence || t.TicketSequence;
    if (!t.Sequence) tickets++;
    n++;
    await sleep(120);
  }
  fs.writeFileSync(file, JSON.stringify(data, null, 1));
  console.log('sequences added:', n, 'created with tickets:', tickets);
})();
