// Trace the full transaction history of the escrow wallets and everything tied to them.
//
//   1. Every transaction of the account that created them, and every account it funded.
//   2. Every transaction of each wallet since it was created: escrows made, finished and
//      cancelled, and every XRP payment in or out.
//   3. Every outside account that moved 1,000,000 XRP or more to or from the wallets: its
//      signer list, the escrows it owns today, and its explorer label.
//
// Usage: node trace-accounts.js <output.json>
// Needs Node 18 or later. Reads public servers only.
const fs = require('fs');

const DECLARED = `r9NpyVfLfUG8hatuCCHKzosyDtKnBdsEN3 r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5 rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o rNASJdZjY9dToHnNURi3HAUku3duPwbtD1 rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T rfWPPQBYqYmoFMdVnjzXCagJbz5uajSBXL rh2EsAe2xVE71ZBjx7oEL2zpD4zmSs3sY9 rhEwsCWDCVxDiKxGJAKM6VuXC8EFtJP5gQ rncKvRcdDq9hVJpdLdTcKoxsS3NSkXsvfM rp6aTJmW3nq1aKt3Jmuz4DPRxksT5PBjpH rsjFB8mPWqiZgPUaVh8XYqdfa59PE2d5LG rw2hzLZgiQ9q62KCuaTWuFHWfiX7JWg3wY rDqGA2GfveHypDguQ1KXrJzYymFZmKxEsF rGKHDyj4L6pc7DzRB6LWCR4YfZfzXj2Bdh rHGfmgv54kpc3QCZGRXEQKUhLPndbasbQr rMhkqz3DeU7GUUJKGZofusbrTwZe6bDyb1`.split(/\s+/);
const UNDECLARED = ['rMQ98K56yXJbDGv49ZSmW51sLn94Xe1mu1', 'rKveEyR1SrkWbJX214xcfH43ZsoGMb3PEv'];
const CREATOR = 'rGSxFjoqmWz54PycrgQBQ5dB6e7TUpMxzq';
const SIGNERS = `r3vw3FnkXn2L7St45tzpySZsXVgG75seNk r4N8Xujz5XBCri9PP8pztkCtwusQLySy57 rBGX6A1Toy2zKaH1sknT24RFuptDsRbHeZ rEHBvynZRPxiAHs1ghZmvNrJYHxDAzL7jc rJ4wmkgK8n93UjtaqQTaj1vxBwQWdLrBjP rLW75SfEdnGVsa3fTFkSaDTzXuFapwNYtf rMJRs8fZGgYxk9XZUHujcCninzBgEpMnir re3LGjhrCvthtWWwrfKbVJjXN9PYDeQDJ`.split(/\s+/);
const SERVERS = ['https://xrplcluster.com/', 'https://xrpl.ws/', 'https://s2.ripple.com:51234/'];
const EPOCH = 946684800;
const BIG = 1000000n * 1000000n; // 1,000,000 XRP in drops
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const day = (t) => (t === undefined ? null : new Date((t + EPOCH) * 1000).toISOString().slice(0, 10));
const xrp = (d) => (BigInt(d) / 1000000n).toLocaleString('en-US');

async function rpc(method, params) {
  for (let i = 0; i < 12; i++) {
    const url = SERVERS[i % SERVERS.length];
    try {
      const r = await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ method, params: [params] }) });
      const j = await r.json();
      const res = j.result;
      if (!res || res.error === 'slowDown' || res.error === 'tooBusy' || res.error === 'noNetwork') { await sleep(1500 * (i + 1)); continue; }
      return res;
    } catch (e) { await sleep(1500 * (i + 1)); }
  }
  throw new Error(`no answer for ${method} ${JSON.stringify(params).slice(0, 120)}`);
}

async function history(account) {
  const out = [];
  let marker;
  do {
    const r = await rpc('account_tx', { account, ledger_index_min: -1, ledger_index_max: -1, forward: true, limit: 400, marker });
    if (r.error) throw new Error(`${account}: ${r.error}`);
    for (const t of r.transactions) {
      const tx = t.tx || t.tx_json, m = t.meta;
      const delivered = m && typeof m.delivered_amount === 'string' ? m.delivered_amount : null;
      out.push({
        hash: tx.hash || t.hash, ledger: tx.ledger_index || t.ledger_index, date: day(tx.date), type: tx.TransactionType,
        result: m && m.TransactionResult, account: tx.Account, destination: tx.Destination, owner: tx.Owner,
        offerSequence: tx.OfferSequence, sequence: tx.Sequence, ticket: tx.TicketSequence,
        amount: typeof tx.Amount === 'string' ? tx.Amount : tx.Amount ? 'token' : undefined, delivered,
        finishAfter: day(tx.FinishAfter), cancelAfter: day(tx.CancelAfter), condition: tx.Condition ? true : undefined,
        signers: tx.Signers ? tx.Signers.map((s) => s.Signer.Account) : undefined,
      });
    }
    marker = r.marker;
  } while (marker);
  return out;
}

async function profile(account) {
  const info = await rpc('account_info', { account, ledger_index: 'validated', signer_lists: true });
  if (info.error) return { error: info.error };
  const d = info.account_data;
  const lists = (d.signer_lists || info.signer_lists || []);
  const signers = lists.length ? lists[0].SignerEntries.map((e) => e.SignerEntry.Account).sort() : [];
  let escrows = 0, drops = 0n, marker;
  do {
    const r = await rpc('account_objects', { account, type: 'escrow', ledger_index: 'validated', limit: 400, marker });
    for (const o of r.account_objects || []) if (o.Account === account && typeof o.Amount === 'string') { escrows++; drops += BigInt(o.Amount); }
    marker = r.marker;
  } while (marker);
  let label = null;
  try {
    const r = await fetch(`https://api.xrpscan.com/api/v1/account/${account}`, { headers: { 'User-Agent': 'account-survey/1.0', Accept: 'application/json' } });
    if (r.ok) { const j = await r.json(); label = j.accountName ? j.accountName.name : null; }
  } catch (e) { /* label stays null */ }
  return {
    balance: d.Balance, masterDisabled: Boolean(d.Flags & 0x00100000), quorum: lists.length ? lists[0].SignerQuorum : null, signers,
    sameSignerList: signers.length === SIGNERS.length && signers.every((s, i) => s === [...SIGNERS].sort()[i]),
    sharedSigners: signers.filter((s) => SIGNERS.includes(s)).length, escrowsOwned: escrows, escrowDrops: String(drops), label,
  };
}

(async () => {
  const out = { collected: new Date().toISOString(), servers: SERVERS };
  out.ledger = (await rpc('ledger', { ledger_index: 'validated' })).ledger_index;

  // 1. The creator.
  const creatorTx = await history(CREATOR);
  out.creator = { account: CREATOR, transactions: creatorTx };
  const funded = [...new Set(creatorTx.filter((t) => t.type === 'Payment' && t.account === CREATOR && t.result === 'tesSUCCESS').map((t) => t.destination))];
  const created = [];
  for (const a of funded) {
    const first = (await rpc('account_tx', { account: a, ledger_index_min: -1, ledger_index_max: -1, forward: true, limit: 1 })).transactions[0];
    const tx = first.tx || first.tx_json;
    if (tx.Account === CREATOR && tx.TransactionType === 'Payment') created.push(a);
  }
  out.creator.funded = funded;
  out.creator.created = created;
  console.log(`creator ${CREATOR}: ${creatorTx.length} transactions, ${creatorTx[0].date} to ${creatorTx[creatorTx.length - 1].date}`);
  console.log(`  first transaction: ${creatorTx[0].type} from ${creatorTx[0].account}, ${creatorTx[0].delivered ? xrp(creatorTx[0].delivered) + ' XRP' : ''}`);
  const types = {}; for (const t of creatorTx) types[t.type + (t.account === CREATOR ? ' (sent)' : ' (received)')] = (types[t.type + (t.account === CREATOR ? ' (sent)' : ' (received)')] || 0) + 1;
  console.log('  by type:', JSON.stringify(types));
  console.log(`  accounts it paid: ${funded.length}; accounts it created: ${created.length}`);
  const known = new Set([...DECLARED, ...UNDECLARED]);
  console.log(`  created and declared by Ripple: ${created.filter((a) => DECLARED.includes(a)).length} of ${DECLARED.length}`);
  console.log(`  created, the two undeclared: ${created.filter((a) => UNDECLARED.includes(a)).length} of 2`);
  console.log('  created, not in either group:', JSON.stringify(created.filter((a) => !known.has(a))));
  console.log('  paid but not created by it:', JSON.stringify(funded.filter((a) => !created.includes(a))));
  console.log('  declared but NOT created by it:', JSON.stringify(DECLARED.filter((a) => !created.includes(a))));

  // 2. Every wallet's history.
  const family = [...new Set([...DECLARED, ...UNDECLARED, ...created])];
  out.family = family;
  out.wallets = {};
  const flowsOut = {}, flowsIn = {};
  const made = new Map(); // "owner:sequence" -> escrow
  let foreignEscrows = [];
  for (const a of family) {
    const txs = await history(a);
    out.wallets[a] = txs;
    const ok = txs.filter((t) => t.result === 'tesSUCCESS');
    const count = {}; for (const t of ok) count[t.type] = (count[t.type] || 0) + 1;
    for (const t of ok) {
      if (t.type === 'EscrowCreate' && t.account === a) made.set(`${a}:${t.ticket || t.sequence}`, { owner: a, seq: t.ticket || t.sequence, amount: t.amount, destination: t.destination, finishAfter: t.finishAfter, cancelAfter: t.cancelAfter, condition: t.condition, created: t.date, state: 'open' });
      if (t.type === 'EscrowCreate' && t.account !== a) foreignEscrows.push(t);
      if (t.type === 'Payment' && t.delivered) {
        if (t.account === a && t.destination !== a) flowsOut[t.destination] = (flowsOut[t.destination] || 0n) + BigInt(t.delivered);
        if (t.destination === a && t.account !== a) flowsIn[t.account] = (flowsIn[t.account] || 0n) + BigInt(t.delivered);
      }
    }
    const tag = DECLARED.includes(a) ? `#${String(DECLARED.indexOf(a) + 1).padStart(2, '0')}` : UNDECLARED.includes(a) ? 'undeclared' : 'OTHER';
    console.log(`${tag} ${a}: ${txs.length} tx, ${txs.length ? txs[0].date : ''} to ${txs.length ? txs[txs.length - 1].date : ''} ${JSON.stringify(count)}`);
  }
  // Settle each escrow against the finishes and cancels seen anywhere in the family's history.
  const finishers = {};
  for (const a of family) for (const t of out.wallets[a]) {
    if (t.result !== 'tesSUCCESS' || (t.type !== 'EscrowFinish' && t.type !== 'EscrowCancel')) continue;
    const e = made.get(`${t.owner}:${t.offerSequence}`);
    if (!e || e.state !== 'open') continue;
    e.state = t.type === 'EscrowFinish' ? 'finished' : 'cancelled'; e.closed = t.date; e.closedBy = t.account;
    finishers[t.account] = (finishers[t.account] || 0) + 1;
  }
  const escrows = [...made.values()];
  out.escrows = escrows;
  const sum = (list) => list.reduce((s, e) => s + (e.amount === 'token' ? 0n : BigInt(e.amount)), 0n);
  const open = escrows.filter((e) => e.state === 'open');
  console.log(`\nescrows ever created by the family: ${escrows.length}, ${xrp(sum(escrows))} XRP`);
  for (const s of ['finished', 'cancelled', 'open']) { const l = escrows.filter((e) => e.state === s); console.log(`  ${s}: ${l.length}, ${xrp(sum(l))} XRP`); }
  console.log(`  open escrows by owner: ${JSON.stringify(open.reduce((m, e) => { m[e.owner] = (m[e.owner] || 0) + 1; return m; }, {}))}`);
  console.log(`  created by an account outside the declared 20: ${escrows.filter((e) => !DECLARED.includes(e.owner)).length}`);
  console.log(`  destination differs from owner: ${escrows.filter((e) => e.destination && e.destination !== e.owner).length}`);
  console.log(`  destinations outside the family: ${JSON.stringify([...new Set(escrows.filter((e) => e.destination && !family.includes(e.destination)).map((e) => e.destination))])}`);
  console.log(`  with a cancel time: ${escrows.filter((e) => e.cancelAfter).length}; with a condition: ${escrows.filter((e) => e.condition).length}; token escrows: ${escrows.filter((e) => e.amount === 'token').length}`);
  const years = {}; for (const e of escrows) { const y = e.created.slice(0, 4); years[y] = years[y] || [0, 0n]; years[y][0]++; years[y][1] += BigInt(e.amount === 'token' ? 0 : e.amount); }
  console.log('  created per year:', Object.keys(years).sort().map((y) => `${y}: ${years[y][0]} / ${xrp(years[y][1])}`).join('; '));
  console.log('  who submitted the finishes and cancels:', JSON.stringify(finishers));
  console.log(`  escrows created by outsiders that touch the family: ${foreignEscrows.length} ${JSON.stringify(foreignEscrows.slice(0, 5).map((t) => [t.account, t.destination, t.amount, t.date]))}`);

  // 3. Outside accounts that moved large amounts.
  const others = [...new Set([...Object.keys(flowsOut), ...Object.keys(flowsIn)])].filter((a) => !family.includes(a));
  const large = others.filter((a) => (flowsOut[a] || 0n) >= BIG || (flowsIn[a] || 0n) >= BIG);
  console.log(`\noutside accounts with XRP payments to or from the family: ${others.length}; with 1,000,000 XRP or more: ${large.length}`);
  out.counterparties = {};
  for (const a of large.sort((x, y) => Number((flowsOut[y] || 0n) + (flowsIn[y] || 0n) - (flowsOut[x] || 0n) - (flowsIn[x] || 0n)))) {
    const p = await profile(a);
    out.counterparties[a] = { receivedFromFamily: String(flowsOut[a] || 0n), sentToFamily: String(flowsIn[a] || 0n), ...p };
    console.log(`  ${a} received ${xrp(flowsOut[a] || 0n)}, sent ${xrp(flowsIn[a] || 0n)}; label ${p.label}; signers shared ${p.sharedSigners}/8${p.sameSignerList ? ' (IDENTICAL LIST)' : ''}; escrows owned ${p.escrowsOwned} (${xrp(p.escrowDrops || 0)} XRP); balance ${p.balance ? xrp(p.balance) : '?'}`);
  }
  out.smallCounterparties = others.filter((a) => !large.includes(a)).map((a) => ({ account: a, received: String(flowsOut[a] || 0n), sent: String(flowsIn[a] || 0n) }));
  fs.writeFileSync(process.argv[2], JSON.stringify(out, null, 1));
  console.log('\nwritten', process.argv[2]);
})().catch((e) => { console.error('FAILED', e); process.exit(1); });
