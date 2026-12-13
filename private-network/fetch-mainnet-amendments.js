// Download the list of amendments enabled on the main network, so that the private network can
// start with the same rules as the main network instead of the few a fresh ledger enables.
// Usage: node fetch-mainnet-amendments.js <features.macro> <output.json>
// The names come from the server source (an amendment's ID is the SHA-512Half of its name).
const fs = require('fs');
const crypto = require('crypto');
const RPC = 'https://xrplcluster.com/';
const AMENDMENTS_INDEX = '7DB0788C020F02780A673DC74757F23823FA3014C1866E72CC4CD8B226CD6EF4';
const id = (name) => crypto.createHash('sha512').update(name).digest('hex').slice(0, 64).toUpperCase();
const known = {};
const macro = fs.readFileSync(process.argv[2], 'utf8');
for (const m of macro.matchAll(/^\s*XRPL_(RETIRE_)?(FEATURE|FIX)\s*\(\s*(\w+)\s*(?:,\s*Supported::(\w+)\s*,\s*VoteBehavior::(\w+))?/gm)) {
  const name = (m[2] === 'FIX' ? 'fix' : '') + m[3];
  known[id(name)] = { name, retired: !!m[1], supported: m[1] ? 'Yes' : m[4], vote: m[5] || null };
}
async function rpc(method, params) {
  const r = await fetch(RPC, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ method, params: [params] }) });
  return (await r.json()).result;
}
(async () => {
  const led = await rpc('ledger', { ledger_index: 'validated' });
  const res = await rpc('ledger_entry', { index: AMENDMENTS_INDEX, ledger_index: led.ledger_index });
  const enabled = res.node.Amendments.map((a) => ({ id: a, ...(known[a] || { name: null }) }));
  const out = {
    source: RPC, ledger_index: led.ledger_index, close_time_human: led.ledger.close_time_human,
    enabled,
    majorities: (res.node.Majorities || []).map((m) => ({ id: m.Majority.Amendment, name: (known[m.Majority.Amendment] || {}).name || null })),
    // Known to this server source, not retired, and not enabled on the main network.
    not_enabled: Object.entries(known).filter(([k, v]) => !v.retired && !res.node.Amendments.includes(k)).map(([k, v]) => ({ id: k, ...v })),
  };
  fs.writeFileSync(process.argv[3], JSON.stringify(out, null, 1));
  console.log('ledger', out.ledger_index, out.close_time_human);
  console.log('enabled on the main network:', enabled.length, '; not known to this source:', enabled.filter((e) => !e.name).map((e) => e.id));
  console.log('enabled, by name:', enabled.filter((e) => e.name && !e.retired).map((e) => e.name).join(' '));
  console.log('known but not enabled:', out.not_enabled.map((e) => `${e.name}(${e.supported})`).join(' '));
  console.log('holding a majority now:', out.majorities.map((e) => e.name || e.id).join(' ') || 'none');
})();
