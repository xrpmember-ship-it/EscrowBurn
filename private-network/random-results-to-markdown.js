// Turn a results file from random_test.py (summary) into Markdown tables for the test report.
// Usage: node random-results-to-markdown.js <results.json> > tables.md
const fs = require('fs');
const r = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const xrp = (drops) => (Number(BigInt(drops) / 1000000n)).toLocaleString('en-US') + '.' + (BigInt(drops) % 1000000n).toString().padStart(6, '0');
const out = [];
const p = (s = '') => out.push(s);
const runs = r.runs;
const of = (mode, build) => runs.filter((x) => x.mode === mode && (!build || x.build === build));
const builds = [...new Set(runs.map((x) => x.build))].sort();
const sum = (xs, f) => xs.reduce((a, x) => a + f(x), 0);

p(`Result: **${r.pass ? 'pass' : 'FAIL'}**. ${runs.length} runs, ${r.transactions.toLocaleString('en-US')} transactions in ${sum(runs, (x) => x.ledgers).toLocaleString('en-US')} ledgers. Runs that failed: ${runs.filter((x) => !x.pass).length}. Results that differ from the model: ${sum(runs, (x) => x.mismatches.length)}. Audit problems: ${sum(runs, (x) => x.audit_problems.length)}.`);
p();
p('## A. Runs by kind');
p();
p('| Kind of run | Build | Runs | Transactions | XRP burned | Passed |');
p('|---|---|---|---|---|---|');
for (const mode of ['burn', 'plain']) {
  for (const b of builds) {
    const xs = of(mode, b);
    if (!xs.length) continue;
    p(`| ${mode === 'burn' ? 'Amendment enabled' : 'Amendment not enabled'} | \`${b}\` | ${xs.length} | ${sum(xs, (x) => x.transactions).toLocaleString('en-US')} | ${xrp(xs.reduce((a, x) => a + BigInt(x.burned_drops), 0n))} | ${xs.filter((x) => x.pass).length} |`);
  }
}
p();
const pairs = r.plain_runs_compared_between_builds;
p(`Runs with the amendment not enabled, compared between the builds (same starting ledger, same transactions): ${pairs.length} seeds, each run on ${pairs.length ? pairs[0].builds.length : 0} builds; same result for every transaction in ${pairs.filter((x) => x.same_results).length}; same final ledger state in ${pairs.filter((x) => x.same_final_state).length}.`);
p();
p(`Identical malformed transactions sent twice, which a server answers the second time from its cache: ${r.malformed_sent_twice}.`);
p();
p('## B. Transaction results');
p();
p('Every result below is both what the server returned and what the model expected.');
p();
p('| Transaction | Result | Amendment enabled | Amendment not enabled (all builds together) |');
p('|---|---|---|---|');
const kinds = { finish: 'EscrowFinish', cancel: 'EscrowCancel', create: 'EscrowCreate', payment: 'Payment', deposit: 'AccountSet (deposit authorization on or off)' };
const keys = [...new Set(Object.keys(r.results_by_mode).map((k) => k.split(': ')[1]))].sort();
for (const k of keys) {
  const [kind, result] = k.split(' ');
  p(`| ${kinds[kind]} | \`${result}\` | ${(r.results_by_mode[`burn: ${k}`] || 0).toLocaleString('en-US')} | ${(r.results_by_mode[`plain: ${k}`] || 0).toLocaleString('en-US')} |`);
}
p();
p('## C. Every run');
p();
p('| Seed | Kind | Build | Transactions | Ledgers | XRP burned | Escrows left | Differences from the model | Audit problems | Result |');
p('|---|---|---|---|---|---|---|---|---|---|');
for (const x of [...runs].sort((a, b) => a.seed - b.seed || a.mode.localeCompare(b.mode) || a.build.localeCompare(b.build))) {
  p(`| ${x.seed} | ${x.mode === 'burn' ? 'enabled' : 'not enabled'} | \`${x.build}\` | ${x.transactions} | ${x.ledgers} | ${xrp(x.burned_drops)} | ${x.escrows_left} | ${x.mismatches.length} | ${x.audit_problems.length} | ${x.pass ? 'pass' : 'FAIL'} |`);
}
p();
const bad = runs.filter((x) => x.mismatches.length || x.audit_problems.length);
if (bad.length) {
  p('## D. Differences');
  p();
  for (const x of bad) {
    p(`Seed ${x.seed}, ${x.mode}, \`${x.build}\`:`);
    p();
    p('```');
    for (const m of x.mismatches) p(JSON.stringify(m));
    for (const m of x.audit_problems) p(m);
    p('```');
    p();
  }
}
console.log(out.join('\n'));
