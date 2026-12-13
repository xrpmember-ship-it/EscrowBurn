// Collect on-ledger facts and explorer labels for the 20 candidate accounts.
// Usage: node accounts.js <output.json>
const fs = require('fs');
const accounts = `rDdXiA3M4mYTQ4cFpWkVXfc2UaAXCFWeCK rKwJaGmB5Hz24Qs2iyCaTdUuL1WsEXUWy5 rKDvgGUsNPZxsgmoemfrgXPS2Not4co2op rN8pqRwLYuuvY7pUHurybPC8P6rLqVsu6o rB3WNZc45gxzW31zxfXdkx8HusAhoqscPn r9UUEXn3cx2seufBkDa8F86usfjWM6HiYp rJ9Ey7HbscSECamgDRzvw5wrVbFUgaUDt7 rPyCQm8E5j78PDbrfKF24fRC7qUAk1kDMZ rU9qmGM4Y6WWDhiNzkwVKBwwatcoE7YL1T rNASJdZjY9dToHnNURi3HAUku3duPwbtD1 rMQ98K56yXJbDGv49ZSmW51sLn94Xe1mu1 rKveEyR1SrkWbJX214xcfH43ZsoGMb3PEv rPz2qA93PeRCyHyFCqyNggnyycJR1N4iNf r9NpyVfLfUG8hatuCCHKzosyDtKnBdsEN3 rMhkqz3DeU7GUUJKGZofusbrTwZe6bDyb1 rGKHDyj4L6pc7DzRB6LWCR4YfZfzXj2Bdh rsjFB8mPWqiZgPUaVh8XYqdfa59PE2d5LG rHGfmgv54kpc3QCZGRXEQKUhLPndbasbQr rDqGA2GfveHypDguQ1KXrJzYymFZmKxEsF rp6aTJmW3nq1aKt3Jmuz4DPRxksT5PBjpH`.split(/\s+/);
const RPC = 'https://xrplcluster.com/';
const RIPPLE_EPOCH = 946684800;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function rpc(method, params) {
  for (let i = 0; i < 4; i++) {
    try {
      const r = await fetch(RPC, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ method, params: [params] }),
      });
      const j = await r.json();
      if (j.result && j.result.error === 'slowDown') { await sleep(1500); continue; }
      return j.result;
    } catch (e) { await sleep(1500); }
  }
  return { error: 'unreachable' };
}

async function label(a) {
  try {
    const r = await fetch(`https://api.xrpscan.com/api/v1/account/${a}`, {
      headers: { 'User-Agent': 'account-survey/1.0', Accept: 'application/json' },
    });
    if (!r.ok) return { httpStatus: r.status };
    const j = await r.json();
    return {
      name: j.accountName ? j.accountName.name : null,
      desc: j.accountName ? j.accountName.desc : null,
      domain: j.accountName ? j.accountName.domain : null,
      verified: j.accountName ? j.accountName.verified : null,
      parent: j.parent || null,
      parentName: j.parentName ? j.parentName.name : null,
      inception: j.inception || null,
      initialBalance: j.initial_balance === undefined ? null : j.initial_balance,
    };
  } catch (e) { return { error: String(e) }; }
}

(async () => {
  const out = { rpc: RPC, accounts: {} };
  const ledger = await rpc('ledger', { ledger_index: 'validated' });
  out.ledgerIndex = ledger.ledger_index;
  out.closeTime = ledger.ledger && ledger.ledger.close_time_human;
  for (const a of accounts) {
    const info = await rpc('account_info', { account: a, ledger_index: out.ledgerIndex, signer_lists: true });
    const d = info.account_data || {};
    const signerLists = (d.signer_lists || info.signer_lists || []).map((s) => ({
      quorum: s.SignerQuorum,
      signers: s.SignerEntries.map((e) => `${e.SignerEntry.Account}:${e.SignerEntry.SignerWeight}`).sort(),
    }));
    let escrows = 0, drops = 0n, marker;
    const dests = new Set();
    do {
      const res = await rpc('account_objects', { account: a, type: 'escrow', ledger_index: out.ledgerIndex, limit: 400, marker });
      if (!res.account_objects) break;
      for (const o of res.account_objects) {
        if (o.Account !== a || typeof o.Amount !== 'string') continue;
        escrows++; drops += BigInt(o.Amount); dests.add(o.Destination);
      }
      marker = res.marker;
    } while (marker);
    const first = await rpc('account_tx', { account: a, ledger_index_min: -1, ledger_index_max: -1, forward: true, limit: 3 });
    const firstTx = (first.transactions || []).map((t) => {
      const tx = t.tx || t.tx_json || {};
      return {
        type: tx.TransactionType, from: tx.Account, to: tx.Destination,
        amount: typeof tx.Amount === 'string' ? Number(BigInt(tx.Amount) / 1000000n) : (tx.DeliverMax || tx.Amount),
        date: tx.date ? new Date((tx.date + RIPPLE_EPOCH) * 1000).toISOString().slice(0, 10) : null,
        hash: tx.hash || t.hash,
      };
    });
    out.accounts[a] = {
      error: info.error || null,
      balanceXrp: d.Balance ? Number(BigInt(d.Balance) / 1000000n) : null,
      flags: d.Flags, ownerCount: d.OwnerCount, sequence: d.Sequence,
      regularKey: d.RegularKey || null, domain: d.Domain ? Buffer.from(d.Domain, 'hex').toString() : null,
      masterDisabled: d.Flags !== undefined ? Boolean(d.Flags & 0x00100000) : null,
      signerLists, escrows, escrowXrp: Number(drops / 1000000n), escrowDestinations: [...dests],
      firstTx, label: await label(a),
    };
    await sleep(400);
    const x = out.accounts[a];
    console.log(a, '| bal', x.balanceXrp, '| esc', x.escrows, x.escrowXrp, '| label', JSON.stringify(x.label.name), '| parent', x.label.parent, JSON.stringify(x.label.parentName),
      '| first', x.firstTx[0] ? `${x.firstTx[0].date} ${x.firstTx[0].type} from ${x.firstTx[0].from} ${x.firstTx[0].amount}` : 'n/a',
      '| regKey', x.regularKey, '| masterOff', x.masterDisabled, '| signers', x.signerLists.length ? `${x.signerLists[0].quorum}/${x.signerLists[0].signers.length}` : '-');
  }
  fs.writeFileSync(process.argv[2], JSON.stringify(out, null, 1));
  console.log('ledger', out.ledgerIndex, out.closeTime);
})();
