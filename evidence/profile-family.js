// Current state of every account created by the escrow wallets' creator: balance, signer list,
// escrows owned, explorer label. Reads the account list from the history trace.
// Usage: node profile-family.js <escrow-history.json> <output.json>
const fs = require('fs');
const trace = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const SIGNERS = `r3vw3FnkXn2L7St45tzpySZsXVgG75seNk r4N8Xujz5XBCri9PP8pztkCtwusQLySy57 rBGX6A1Toy2zKaH1sknT24RFuptDsRbHeZ rEHBvynZRPxiAHs1ghZmvNrJYHxDAzL7jc rJ4wmkgK8n93UjtaqQTaj1vxBwQWdLrBjP rLW75SfEdnGVsa3fTFkSaDTzXuFapwNYtf rMJRs8fZGgYxk9XZUHujcCninzBgEpMnir re3LGjhrCvthtWWwrfKbVJjXN9PYDeQDJ`.split(/\s+/);
const SERVERS = ['https://s1.ripple.com:51234/', 'https://s2.ripple.com:51234/', 'https://xrplcluster.com/'];
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const xrp = (d) => (BigInt(d) / 1000000n).toLocaleString('en-US');

async function rpc(method, params) {
  for (let i = 0; i < 15; i++) {
    try {
      const r = await fetch(SERVERS[i % SERVERS.length], { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ method, params: [params] }) });
      const res = (await r.json()).result;
      if (res && !['slowDown', 'tooBusy', 'noNetwork'].includes(res.error)) return res;
    } catch (e) { /* retry */ }
    await sleep(1500 * (i + 1));
  }
  throw new Error('no answer');
}

(async () => {
  const ledger = (await rpc('ledger', { ledger_index: 'validated' })).ledger_index;
  const out = { ledger, accounts: {} };
  const tagOf = (a, i) => (i < 20 ? `#${String(i + 1).padStart(2, '0')}` : i < 22 ? 'undeclared' : 'other');
  for (const [i, a] of trace.family.entries()) {
    const info = await rpc('account_info', { account: a, ledger_index: ledger, signer_lists: true });
    if (info.error) { out.accounts[a] = { group: tagOf(a, i), error: info.error }; console.log(tagOf(a, i), a, info.error); continue; }
    const d = info.account_data;
    const lists = d.signer_lists || info.signer_lists || [];
    const signers = lists.length ? lists[0].SignerEntries.map((e) => e.SignerEntry.Account).sort() : [];
    let escrows = 0, drops = 0n, marker;
    do {
      const r = await rpc('account_objects', { account: a, type: 'escrow', ledger_index: ledger, limit: 400, marker });
      for (const o of r.account_objects || []) if (o.Account === a && typeof o.Amount === 'string') { escrows++; drops += BigInt(o.Amount); }
      marker = r.marker;
    } while (marker);
    let label = null;
    try {
      const r = await fetch(`https://api.xrpscan.com/api/v1/account/${a}`, { headers: { 'User-Agent': 'account-survey/1.0', Accept: 'application/json' } });
      if (r.ok) { const j = await r.json(); label = j.accountName ? j.accountName.name : null; }
    } catch (e) { /* label stays null */ }
    const p = { group: tagOf(a, i), balance: d.Balance, masterDisabled: Boolean(d.Flags & 0x00100000), regularKey: d.RegularKey || null,
      quorum: lists.length ? lists[0].SignerQuorum : null, signerCount: signers.length,
      sharedSigners: signers.filter((s) => SIGNERS.includes(s)).length,
      identicalSignerList: signers.join(',') === [...SIGNERS].sort().join(','), isOneOfTheEightSigners: SIGNERS.includes(a),
      xrpEscrowsOwned: escrows, xrpEscrowDrops: String(drops), label,
      everCreatedEscrow: trace.wallets[a].some((t) => t.type === 'EscrowCreate' && t.account === a && t.result === 'tesSUCCESS'),
      transactions: trace.wallets[a].length, lastActive: trace.wallets[a].length ? trace.wallets[a][trace.wallets[a].length - 1].date : null };
    out.accounts[a] = p;
    console.log(`${p.group} ${a} balance ${xrp(p.balance)}; signers ${p.quorum || '-'} of ${p.signerCount}${p.identicalSignerList ? ' IDENTICAL' : ` shares ${p.sharedSigners}`}; master ${p.masterDisabled ? 'off' : 'ON'}${p.regularKey ? ' regkey' : ''}; escrows now ${p.xrpEscrowsOwned}; ever created ${p.everCreatedEscrow}; label ${p.label}${p.isOneOfTheEightSigners ? '; IS A SIGNER' : ''}; last ${p.lastActive}`);
  }
  fs.writeFileSync(process.argv[3], JSON.stringify(out, null, 1));
})().catch((e) => { console.error('FAILED', e); process.exit(1); });
