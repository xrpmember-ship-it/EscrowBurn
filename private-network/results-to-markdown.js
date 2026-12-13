// Turn a results file from scenarios.py into Markdown tables for the test report.
// Usage: node results-to-markdown.js <results.json> > tables.md
const fs = require('fs');
// Supply figures in drops are larger than 2^53, the largest integer a JavaScript number holds
// exactly. JSON.parse would round them to a multiple of 8 or 16 drops, so every integer of 16 or
// more digits is read as a BigInt instead. Text inside strings is left alone.
const BIG = '@@exact-integer:';
const exactIntegers = (text) => {
  const parts = [];
  let i = 0, start = 0;
  while (i < text.length) {
    const ch = text[i];
    if (ch === '"') {
      i++;
      while (text[i] !== '"') i += text[i] === '\\' ? 2 : 1;
      i++;
    } else if (ch === '-' || (ch >= '0' && ch <= '9')) {
      let j = i + 1;
      while (j < text.length && '0123456789.eE+-'.includes(text[j])) j++;
      const token = text.slice(i, j);
      if (/^-?\d{16,}$/.test(token)) { parts.push(text.slice(start, i), `"${BIG}${token}"`); start = j; }
      i = j;
    } else i++;
  }
  parts.push(text.slice(start));
  return parts.join('');
};
const r = JSON.parse(exactIntegers(fs.readFileSync(process.argv[2], 'utf8')),
  (key, v) => (typeof v === 'string' && v.startsWith(BIG) ? BigInt(v.slice(BIG.length)) : v));
// JSON text of a value, with any BigInt inside it written as a plain number.
const json = (v) => String(JSON.stringify(v, (key, x) => (typeof x === 'bigint' ? BIG + x : x))).replace(/"@@exact-integer:(-?\d+)"/g, '$1');
const EPOCH = 946684800;
const utc = (t) => new Date((t + EPOCH) * 1000).toISOString().replace('T', ' ').slice(0, 19);
const xrp = (drops) => {
  const d = BigInt(drops);
  const whole = (d / 1000000n).toLocaleString('en-US');
  const frac = (d % 1000000n).toString().padStart(6, '0').replace(/0+$/, '');
  return frac ? `${whole}.${frac}` : whole;
};
const out = [];
const p = (s = '') => out.push(s);

p('## A. Timeline of the run');
p();
p('| Ledger | Time (UTC) | Event | Votes set to yes | Amendment state at the last count |');
p('|---|---|---|---|---|');
for (const e of r.events) {
  if (!e.close_time) continue;
  const f = e.feature || {};
  const state = f.enabled ? 'enabled' : `not enabled${f.count !== undefined ? `; ${f.count} of ${f.validations} validators voting yes, more than ${f.threshold} needed` : ''}`;
  const votes = e.yes_votes === undefined || f.enabled ? '' : `${e.yes_votes} of ${e.validators_asked} asked`;
  p(`| ${e.ledger} | ${utc(e.close_time)} | ${e.event}${e.majority_since ? ' (since ' + utc(e.majority_since) + ')' : ''} | ${votes} | ${state} |`);
}
p();
p('Amendment pseudo-transactions recorded in the ledger:');
p();
p('| Ledger | Time (UTC) | What | Transaction |');
p('|---|---|---|---|');
for (const h of r.amendment_history || []) p(`| ${h.ledger} | ${utc(h.close_time)} | ${h.what} | \`${h.hash}\` |`);
p();
if (r.events.some((e) => e.nodes)) {
  // Mixed-version runs record every server at each event.
  const list = (nodes, test) => Object.keys(nodes).filter((k) => test(nodes[k])).map((k) => k.slice(1)).join(', ') || 'none';
  p('Servers at each event (the numbers are server numbers):');
  p();
  p('| Ledger | Event | Build without the amendment | Voting yes | Amendment blocked | Not taking part |');
  p('|---|---|---|---|---|---|');
  for (const e of r.events) {
    if (!e.nodes) continue;
    p(`| ${e.ledger} | ${e.event} | ${list(e.nodes, (v) => v.knows_amendment === false)} | ${e.feature && e.feature.enabled ? '' : list(e.nodes, (v) => v.votes_yes)} | ${list(e.nodes, (v) => v.amendment_blocked)} | ${list(e.nodes, (v) => !['full', 'validating', 'proposing'].includes(v.state))} |`);
  }
  p();
}

const phases = [['voting', 'Vote counts'], ['pre', 'Before the amendment is enabled'],
  ['lpre', 'Before the amendment is enabled: transactions signed by a listed wallet'],
  ['pending', 'Majority reached, amendment not yet enabled'],
  ['restart', 'Validators stopped and started again'],
  ['race', 'A finish attempted ledger after ledger until activation'],
  ['mixed', 'Servers running a build without the amendment'],
  ['post', 'After the amendment is enabled'],
  ['lpost', 'After the amendment is enabled: escrows created by a listed wallet'],
  ['tokens', 'Token escrows owned by a listed wallet'],
  ['batch', 'Burns inside Batch transactions'],
  ['gaps', 'Remaining cases: signer lists, other Batch modes, credentials, token settings'],
  ['burnall', 'Burning every real escrow copy, and the audit']];
const letters = 'BCDEFGHIJKLMNOP';
// The first runs recorded this case under a title that said "in every ledger". The attempts are
// in most ledgers, not all (see the line printed under the case), so the title shown is corrected.
const TITLES = { 'race-first-moment': 'A finish attempted ledger after ledger succeeds only after activation' };
const BATCH_MODES = { 0x00010000: 'all or nothing', 0x00020000: 'only one', 0x00040000: 'until failure', 0x00080000: 'independent' };
const amount = (a) => (typeof a === 'string' ? `${xrp(a)} XRP` : a.mpt_issuance_id ? `${a.value} units of an MPT` : `${a.value} ${a.currency}`);
const inner = (t) => t.RawTransaction.TransactionType + (t.RawTransaction.OfferSequence ? ` of sequence ${t.RawTransaction.OfferSequence}` : '');
const warningText = (w) => `${w.id}: ${w.message}${w.details && w.details.expected_date ? ` (expected ${w.details.expected_date_UTC || utc(w.details.expected_date)})` : ''}`;
let section = 0;
let total = 0, passed = 0;
for (const [phase, title] of phases) {
  const recs = r.records.filter((x) => x.phase === phase);
  if (!recs.length) continue;
  p(`## ${letters[section++]}. ${title}`);
  p();
  for (const c of recs) {
    total++; if (c.pass) passed++;
    p(`### ${c.id}: ${TITLES[c.id] || c.title}`);
    p();
    p(`Result: **${c.pass ? 'pass' : 'FAIL'}**`);
    p();
    const steps = c.steps.filter((s) => s.tx || s.outcomes);
    if (steps.length) {
      p('| Step | Transaction | Expected | Actual | Ledger | Hash |');
      p('|---|---|---|---|---|---|');
      for (const s of steps) {
        if (s.outcomes) { p(`| ${s.label} | EscrowFinish | all tesSUCCESS | ${json(s.outcomes)} | ${s.ledgers[0]} to ${s.ledgers[s.ledgers.length - 1]} | (many) |`); continue; }
        const t = s.tx;
        const what = t.TransactionType + (t.OfferSequence ? ` (owner \`${t.Owner.slice(0, 8)}…\`, sequence ${t.OfferSequence})` : '') + (t.Fulfillment ? ', with fulfilment' : '')
          + (t.TransactionType === 'EscrowCreate' && !['pre', 'post'].includes(c.phase) ? ` of ${amount(t.Amount)}` : '')
          + (s.signed_by ? `, multi-signed by ${s.signed_by.length} signers` : '')
          + (t.RawTransactions ? ` (${BATCH_MODES[t.Flags] || t.Flags}: ${t.RawTransactions.map(inner).join('; ')})` : '');
        p(`| ${s.label} | ${what} | ${s.expected || ''} | ${s.result} | ${s.ledger || ''} | ${s.hash ? '`' + s.hash.slice(0, 16) + '…`' : ''} |`);
      }
      p();
    }
    p('| Check | Expected | Actual | |');
    p('|---|---|---|---|');
    for (const k of c.checks) {
      const isAmount = (v) => (typeof v === 'number' || typeof v === 'bigint') && (v >= 1000000 || v <= -1000000) && /drops|balance|received|got|supply/i.test(k.name);
      const show = (v) => (isAmount(v) ? `${v} drops (${xrp(v)} XRP)` : json(v));
      p(`| ${k.name} | ${show(k.expected)} | ${show(k.actual)} | ${k.ok ? 'ok' : '**MISMATCH**'} |`);
    }
    p();
    if (c.supply_before) p(`Supply before: ${xrp(c.supply_before)} XRP. Supply after: ${xrp(c.supply_after)} XRP.`), p();
    if (c.seconds_to_catch_up !== undefined) p(`Validator ${c.validator} was back on the network's ledger ${c.seconds_to_catch_up} seconds after it was started (checked at ledger ${c.ledger}).`), p();
    if (c.phase === 'voting') p(`Checked at ledger ${c.ledger}.${c.majority_since ? ' Majority recorded since ' + utc(c.majority_since) + ' UTC.' : ''}`), p();
    if (c.phase === 'race' && c.attempts !== undefined) {
      p(`${c.attempts} attempts, each in a different ledger, from ledger ${c.first_attempt_ledger} on: a new attempt was sent as soon as the one before was in a validated ledger, which sometimes skips a ledger. The amendment was enabled in ledger ${c.activation_ledger}. Last refused attempt: ledger ${c.last_refused_ledger}. Burned in ledger ${c.burned_in_ledger}.`);
      p();
    }
    if (c.phase === 'mixed') {
      if (c.servers) p(`Ledger ${c.ledger}, hash \`${c.ledger_hash}\`. Servers asked: ${c.servers.join(', ')}. Of these, running the build without the amendment: ${c.old_servers.join(', ') || 'none'}. Builds: ${[...new Set(Object.values(c.builds))].join(' and ')}.`), p();
      for (const [k, ws] of Object.entries(c.warnings || {})) p(`Server ${k.slice(1)} at ledger ${c.ledger} warned: ${ws.map(warningText).join(' / ')}`), p();
      if (c.old_servers && !Array.isArray(c.old_servers)) {
        for (const [k, v] of Object.entries(c.old_servers)) {
          p(`Server ${k.slice(1)}: state \`${v.state}\`; last validated ledger it reports ${v.validated === undefined ? 'none' : v.validated}, and ${v.validated_30s_later === undefined ? 'none' : v.validated_30s_later} thirty seconds later (the network was at ${c.ledger}). Warnings: ${v.warnings.map(warningText).join(' / ')}`);
          p();
        }
      }
      if (c.ledgers_in_a_minute !== undefined) p(`${c.ledgers_in_a_minute} ledgers validated in one minute, up to ledger ${c.ledger}. The network has ${c.validators} validators; amendment blocked among them: ${c.validators_blocked.map((n) => `validator ${n}`).join(', ') || 'none'}. Quorum: ${c.quorum}.`), p();
    }
    if (c.mpt_issuance_id) p(`MPT issuance: \`${c.mpt_issuance_id}\`.`), p();
    if (c.audit_ledger) {
      p(`Audit ledger ${c.audit_ledger}, hash \`${c.ledger_hash}\`. Supply at start: ${xrp(c.supply_start)} XRP. Supply now: ${xrp(c.supply_now)} XRP. Removed in total: ${xrp(c.supply_removed)} XRP (burned escrows plus all transaction fees). Escrows left in the ledger: ${c.escrows_left}.`);
      p();
    }
  }
}
if (r.logs_by_server) {
  p(`## ${letters[section++]}. Server logs`);
  p();
  p('| Server | Invariant failures | Fatal | Errors | Kinds of error line (count) |');
  p('|---|---|---|---|---|');
  for (const [k, v] of Object.entries(r.logs_by_server)) p(`| ${k.slice(1)} | ${v.invariant_failures} | ${v.fatal} | ${v.errors} | ${Object.entries(v.error_kinds).map(([t, n]) => `\`${t.replace(/\|/g, '/')}\` (${n})`).join('; ')} |`);
  p();
  p('What the servers wrote about unsupported amendments or being blocked (first lines of each kind):');
  p();
  for (const [k, v] of Object.entries(r.logs_by_server)) {
    if (!v.about_amendments.length) continue;
    p(`Server ${k.slice(1)}:`);
    p();
    p('```');
    for (const l of v.about_amendments) p(l);
    p('```');
    p();
  }
}
if (r.logs) out.unshift(`Server logs of all ${r.logs.validators} ${r.logs_by_server ? 'servers' : 'validators'}: ${r.logs.invariant_failures} invariant failures, ${r.logs.fatal} fatal messages, ${r.logs.errors} errors.`, '');
if (r.rules) out.unshift(`Amendments enabled when the network started: ${r.rules.enabled}, the same as on main-network ledger ${r.rules.ledger_index}.`, '');
out.unshift(`Cases passed: **${passed} of ${total}**.`, '');
console.log(out.join('\n'));
