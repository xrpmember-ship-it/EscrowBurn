// Read every escrow and every signer list in one validated ledger of the main network.
//
// Answers two questions that an account-by-account check cannot:
//   - Which accounts own XRP escrows at all, and how much?
//   - Which accounts are controlled by any of the eight signers of the Ripple escrow wallets?
//
// The servers filter by entry type but still walk the whole ledger, so this takes roughly
// 20,000 requests, and public servers throttle them: expect a few hours. Progress is saved
// after every slice of the key space, so the script can be stopped and started again.
//
// Usage: node scan-ledger.js <output.json> <ledger_index>
const fs = require('fs');

const SERVERS = ['https://xrplcluster.com/', 'https://xrpl.ws/', 'https://s1.ripple.com:51234/', 'https://s2.ripple.com:51234/'];
const SIGNERS = `r3vw3FnkXn2L7St45tzpySZsXVgG75seNk r4N8Xujz5XBCri9PP8pztkCtwusQLySy57 rBGX6A1Toy2zKaH1sknT24RFuptDsRbHeZ rEHBvynZRPxiAHs1ghZmvNrJYHxDAzL7jc rJ4wmkgK8n93UjtaqQTaj1vxBwQWdLrBjP rLW75SfEdnGVsa3fTFkSaDTzXuFapwNYtf rMJRs8fZGgYxk9XZUHujcCninzBgEpMnir re3LGjhrCvthtWWwrfKbVJjXN9PYDeQDJ`.split(/\s+/);
const TYPES = ['escrow', 'signer_list'];
const SLICES = 256, WORKERS = 4;
const OUT = process.argv[2], LEDGER = Number(process.argv[3]);
const PARTIAL = OUT.replace(/\.json$/, '') + '.partial.jsonl';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let requests = 0, throttled = 0;
const started = Date.now();

async function rpc(method, params, pick) {
  for (let i = 0; ; i++) {
    const url = SERVERS[(pick + i) % SERVERS.length];
    try {
      const r = await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ method, params: [params] }), signal: AbortSignal.timeout(40000) });
      const res = (await r.json()).result;
      if (res && !res.error) { requests++; return res; }
      if (res && res.error === 'lgrNotFound' && i > 40) throw new Error('ledger no longer available');
    } catch (e) { if (String(e).includes('no longer available')) throw e; }
    throttled++;
    await sleep(Math.min(2000 + 1500 * i, 30000));
  }
}

const sliceStart = (i) => (i === 0 ? undefined : (BigInt(i) * (1n << 256n) / BigInt(SLICES)).toString(16).toUpperCase().padStart(64, '0'));

(async () => {
  if (!OUT || !LEDGER) { console.error('usage: node scan-ledger.js <output.json> <ledger_index>'); process.exit(2); }
  const head = (await rpc('ledger', { ledger_index: LEDGER }, 0)).ledger;
  console.log(`ledger ${LEDGER}, closed ${head.close_time_human}, total coins ${head.total_coins}`);

  // Each line of the partial file is one finished slice: {type, slice, entries}.
  const found = { escrow: new Map(), signer_list: new Map() };
  const finished = new Set();
  if (fs.existsSync(PARTIAL)) for (const line of fs.readFileSync(PARTIAL, 'utf8').split('\n')) {
    if (!line.trim()) continue;
    const s = JSON.parse(line);
    if (s.ledger !== LEDGER) continue;
    finished.add(`${s.type}:${s.slice}`);
    for (const o of s.entries) found[s.type].set(o.index, o);
  }
  const todo = [];
  for (let i = 0; i < SLICES; i++) for (const type of TYPES) if (!finished.has(`${type}:${i}`)) todo.push([type, i]);
  console.log(`${finished.size} slices already done, ${todo.length} to go`);
  const progress = setInterval(() => console.log(`  ${new Date().toISOString().slice(11, 19)} slices left ${todo.length + 0}, escrows ${found.escrow.size}, signer lists ${found.signer_list.size}, requests ${requests}, throttled ${throttled}, ${Math.round((Date.now() - started) / 60000)} min`), 120000);

  async function worker(w) {
    for (;;) {
      const job = todo.shift();
      if (!job) return;
      const [type, i] = job;
      const end = i + 1 < SLICES ? sliceStart(i + 1) : null;
      const entries = [];
      let marker = sliceStart(i);
      for (;;) {
        const r = await rpc('ledger_data', { ledger_index: LEDGER, type, binary: false, limit: 2048, marker }, w);
        for (const o of r.state) if (!end || o.index < end) entries.push(o);
        marker = r.marker;
        if (!marker || (end && marker >= end)) break;
      }
      for (const o of entries) found[type].set(o.index, o);
      fs.appendFileSync(PARTIAL, JSON.stringify({ ledger: LEDGER, type, slice: i, entries }) + '\n');
    }
  }
  await Promise.all(Array.from({ length: WORKERS }, (_, w) => worker(w)));
  clearInterval(progress);

  const escrows = found.escrow, lists = found.signer_list;
  const xrpEscrows = [...escrows.values()].filter((e) => typeof e.Amount === 'string');
  const owners = {};
  let total = 0n;
  for (const e of xrpEscrows) { const o = (owners[e.Account] = owners[e.Account] || { count: 0, drops: 0n }); o.count++; o.drops += BigInt(e.Amount); total += BigInt(e.Amount); }
  const ranked = Object.entries(owners).sort((a, b) => (b[1].drops > a[1].drops ? 1 : -1));

  // A SignerList entry does not name its owner. The owner is the sender of the SignerListSet
  // transaction that last wrote the entry.
  const related = [...lists.values()].filter((l) => l.SignerEntries.some((s) => SIGNERS.includes(s.SignerEntry.Account)));
  for (const l of related) {
    const t = await rpc('tx', { transaction: l.PreviousTxnID }, 0);
    l.owner = (t.tx_json || t).Account;
  }
  const want = [...SIGNERS].sort().join(',');
  const out = {
    ledger: LEDGER, closeTime: head.close_time_human, totalCoins: head.total_coins, requests,
    escrowEntries: escrows.size, xrpEscrowCount: xrpEscrows.length, xrpEscrowDrops: String(total),
    owners: ranked.map(([account, v]) => ({ account, count: v.count, drops: String(v.drops) })),
    escrows: xrpEscrows.map((e) => ({ index: e.index, owner: e.Account, destination: e.Destination, amount: e.Amount, finishAfter: e.FinishAfter, cancelAfter: e.CancelAfter, condition: Boolean(e.Condition) })),
    signerLists: lists.size,
    listsWithRippleEscrowSigners: related.map((l) => ({ owner: l.owner, index: l.index, quorum: l.SignerQuorum, previousTxn: l.PreviousTxnID,
      signers: l.SignerEntries.map((s) => s.SignerEntry.Account).sort(),
      identical: l.SignerEntries.map((s) => s.SignerEntry.Account).sort().join(',') === want,
      shared: l.SignerEntries.filter((s) => SIGNERS.includes(s.SignerEntry.Account)).length })),
  };
  fs.writeFileSync(OUT, JSON.stringify(out, null, 1));
  const x = (d) => (BigInt(d) / 1000000n).toLocaleString('en-US');
  console.log(`\nescrow entries: ${escrows.size}; XRP escrows: ${xrpEscrows.length} holding ${x(total)} XRP, owned by ${ranked.length} accounts`);
  console.log('largest owners:');
  for (const [a, v] of ranked.slice(0, 40)) console.log(`  ${a} ${v.count} escrows ${x(v.drops)} XRP`);
  console.log(`signer lists: ${lists.size}; containing any of the eight signers: ${related.length}; identical: ${out.listsWithRippleEscrowSigners.filter((l) => l.identical).length}`);
  for (const l of out.listsWithRippleEscrowSigners) console.log(`  ${l.owner} quorum ${l.quorum} of ${l.signers.length}, shares ${l.shared}${l.identical ? ' (identical)' : ''}`);
  console.log(`requests ${requests}. written ${OUT}`);
})().catch((e) => { console.error('FAILED', e); process.exit(1); });
