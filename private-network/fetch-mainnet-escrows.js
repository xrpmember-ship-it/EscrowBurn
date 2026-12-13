// Download the XRP escrows currently owned by Ripple's 20 declared escrow wallets on the main
// network, so the private network can start from a copy of them.
// Usage: node fetch-mainnet-escrows.js <ripple-xrp-ledger.toml> <output.json>
const fs = require('fs');
const toml = fs.readFileSync(process.argv[2], 'utf8');
const re = /\[\[ACCOUNTS\]\]\s*address\s*=\s*"([^"]+)"\s*desc\s*=\s*"Ripple Escrow Wallet #(\d+)"/g;
const wallets = [];
for (let m; (m = re.exec(toml)); ) wallets.push({ n: Number(m[2]), address: m[1] });
wallets.sort((a, b) => a.n - b.n);
const RPC = 'https://xrplcluster.com/';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function rpc(method, params) {
  for (let i = 0; i < 5; i++) {
    try {
      const r = await fetch(RPC, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ method, params: [params] }) });
      const j = await r.json();
      if (j.result && j.result.error === 'slowDown') { await sleep(1500); continue; }
      return j.result;
    } catch (e) { await sleep(1500); }
  }
  throw new Error('unreachable');
}
(async () => {
  const led = await rpc('ledger', { ledger_index: 'validated' });
  const out = { source: RPC, ledger_index: led.ledger_index, close_time_human: led.ledger.close_time_human, total_coins: led.ledger.total_coins, wallets: [] };
  for (const w of wallets) {
    const info = await rpc('account_info', { account: w.address, ledger_index: out.ledger_index });
    const escrows = [];
    let marker;
    do {
      const res = await rpc('account_objects', { account: w.address, type: 'escrow', ledger_index: out.ledger_index, limit: 400, marker });
      for (const o of res.account_objects) if (o.Account === w.address && typeof o.Amount === 'string') escrows.push(o);
      marker = res.marker;
    } while (marker);
    out.wallets.push({ n: w.n, address: w.address, balance: info.account_data.Balance, flags: info.account_data.Flags, escrows });
    console.log('#' + String(w.n).padStart(2, '0'), w.address, 'balance', info.account_data.Balance, 'escrows', escrows.length);
    await sleep(300);
  }
  fs.writeFileSync(process.argv[3], JSON.stringify(out, null, 1));
  const all = out.wallets.flatMap((w) => w.escrows);
  console.log('ledger', out.ledger_index, 'escrows', all.length, 'XRP', Number(all.reduce((s, o) => s + BigInt(o.Amount), 0n) / 1000000n));
  console.log('sample', JSON.stringify(all[0]));
})();
