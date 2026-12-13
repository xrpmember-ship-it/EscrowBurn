// Compares two results of scan-ledger.js (the whole-ledger scan) and prints what changed.
// Usage: node compare-ledger-scans.js <older-scan.json> <newer-scan.json>
// The 20 listed wallets are read from mainnet-escrows-ledger-108702369.json, next to this script
// (the same 20 addresses as in BurnedEscrowAccounts.cpp).
'use strict';
const fs = require('fs');
const path = require('path');

const [oldFile, newFile] = process.argv.slice(2);
if (!oldFile || !newFile) {
  console.error('usage: node compare-ledger-scans.js <older-scan.json> <newer-scan.json>');
  process.exit(1);
}
const listed = new Set(
  JSON.parse(fs.readFileSync(path.join(__dirname, 'mainnet-escrows-ledger-108702369.json'), 'utf8')).wallets.map((w) => w.address)
);
if (listed.size !== 20) throw new Error('expected 20 listed wallets, found ' + listed.size);

const xrp = (drops) => {
  const d = BigInt(drops);
  const whole = (d / 1000000n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  const frac = (d % 1000000n).toString().padStart(6, '0');
  return frac === '000000' ? whole : whole + '.' + frac;
};

function summarize(file) {
  const s = JSON.parse(fs.readFileSync(file, 'utf8'));
  const sum = (list) => list.reduce((a, e) => a + BigInt(e.amount), 0n);
  const mine = s.escrows.filter((e) => listed.has(e.owner));
  const others = s.escrows.filter((e) => !listed.has(e.owner));
  const total = sum(s.escrows);
  if (total !== BigInt(s.xrpEscrowDrops)) throw new Error(file + ': the escrows do not add up to xrpEscrowDrops');
  const lists = s.listsWithRippleEscrowSigners;
  const identical = lists.filter((l) => l.identical);
  const partial = lists.filter((l) => !l.identical);
  const ownerOf = new Map();
  for (const e of s.escrows) ownerOf.set(e.owner, (ownerOf.get(e.owner) || 0) + 1);
  return {
    s, mine, others, total,
    mineDrops: sum(mine), otherDrops: sum(others),
    owners: new Set(s.escrows.map((e) => e.owner)),
    listedOwners: [...new Set(mine.map((e) => e.owner))],
    outsidePayingListed: others.filter((e) => listed.has(e.destination)),
    listedPayingOutside: mine.filter((e) => e.destination !== e.owner),
    listedWithCondition: mine.filter((e) => e.condition),
    otherOwners: s.owners.filter((o) => !listed.has(o.account)),
    identical, partial,
    identicalWithEscrow: identical.filter((l) => ownerOf.has(l.owner)).map((l) => l.owner),
    partialWithEscrow: partial.filter((l) => ownerOf.has(l.owner)).map((l) => l.owner),
    sharedCounts: [...new Set(partial.map((l) => l.shared))].sort(),
    sharedSigners: [...new Set(partial.flatMap((l) => l.sharedSigners || []))].sort(),
  };
}

function print(label, r) {
  const s = r.s;
  const pct = (Number(r.mineDrops * 100000n / r.total) / 1000).toFixed(3);
  console.log(`== ${label}: ledger ${s.ledger}, closed ${s.closeTime}`);
  console.log(`total coins: ${xrp(s.totalCoins)} XRP; requests: ${s.requests}`);
  console.log(`escrow entries: ${s.escrowEntries}; XRP escrows: ${s.xrpEscrowCount}; other (token) escrows: ${s.escrowEntries - s.xrpEscrowCount}`);
  console.log(`XRP in escrow: ${xrp(r.total)} XRP, owned by ${r.owners.size} accounts`);
  console.log(`listed wallets: ${r.mine.length} escrows in ${r.listedOwners.length} wallets, ${xrp(r.mineDrops)} XRP (${pct}% of all escrowed XRP)`);
  console.log(`everyone else: ${r.others.length} escrows, ${xrp(r.otherDrops)} XRP`);
  console.log(`other owners with more than 200,000 XRP in escrow: ${r.otherOwners.filter((o) => BigInt(o.drops) > 200000000000n).map((o) => `${o.account} (${o.count} escrows, ${xrp(o.drops)} XRP)`).join('; ') || 'none'}`);
  console.log(`escrows of other owners that pay a listed wallet: ${r.outsidePayingListed.length}`);
  console.log(`escrows of listed wallets that pay another account: ${r.listedPayingOutside.length}; with a condition: ${r.listedWithCondition.length}`);
  console.log(`signer lists: ${s.signerLists}; naming any of the eight signers: ${s.listsWithRippleEscrowSigners.length}`);
  console.log(`  identical to the escrow wallets' list: ${r.identical.length}; of these, listed: ${r.identical.filter((l) => listed.has(l.owner)).length}; quorums: ${[...new Set(r.identical.map((l) => l.quorum))].join(',')}`);
  console.log(`  owners of an identical list that own an XRP escrow: ${r.identicalWithEscrow.length} (${r.identicalWithEscrow.filter((a) => listed.has(a)).length} of them listed)`);
  console.log(`  lists sharing only some signers: ${r.partial.length}; signers shared per list: ${r.sharedCounts.join(',')}; owners that own an XRP escrow: ${r.partialWithEscrow.length}`);
  console.log('');
}

const a = summarize(oldFile);
const b = summarize(newFile);
print('older', a);
print('newer', b);

console.log('== changes from the older scan to the newer one');
const diff = (x, y) => [[...x].filter((v) => !y.has(v)), [...y].filter((v) => !x.has(v))];
const idA = new Set(a.identical.map((l) => l.owner)), idB = new Set(b.identical.map((l) => l.owner));
const [idGone, idNew] = diff(idA, idB);
console.log(`accounts with the identical signer list: ${idGone.length} no longer, ${idNew.length} new ${idGone.concat(idNew).join(' ')}`);
const pA = new Set(a.partial.map((l) => l.owner)), pB = new Set(b.partial.map((l) => l.owner));
const [pGone, pNew] = diff(pA, pB);
console.log(`accounts with a list sharing some signers: ${pGone.length} no longer, ${pNew.length} new ${pGone.concat(pNew).join(' ')}`);
const key = (l) => l.owner + '|' + l.quorum + '|' + l.signers.join(',');
const kA = new Set(a.s.listsWithRippleEscrowSigners.map(key)), kB = new Set(b.s.listsWithRippleEscrowSigners.map(key));
const [kGone, kNew] = diff(kA, kB);
console.log(`related signer lists changed in signers or quorum: ${kGone.length + kNew.length}`);
const eA = new Map(a.s.escrows.map((e) => [e.index, e])), eB = new Map(b.s.escrows.map((e) => [e.index, e]));
const gone = [...eA.values()].filter((e) => !eB.has(e.index)), added = [...eB.values()].filter((e) => !eA.has(e.index));
const part = (list, own) => list.filter((e) => listed.has(e.owner) === own);
const tot = (list) => xrp(list.reduce((x, e) => x + BigInt(e.amount), 0n));
console.log(`XRP escrows gone: ${gone.length} (${tot(gone)} XRP): listed wallets ${part(gone, true).length} (${tot(part(gone, true))} XRP), others ${part(gone, false).length} (${tot(part(gone, false))} XRP)`);
console.log(`XRP escrows new:  ${added.length} (${tot(added)} XRP): listed wallets ${part(added, true).length} (${tot(part(added, true))} XRP), others ${part(added, false).length} (${tot(part(added, false))} XRP)`);
const changed = [...eB.values()].filter((e) => eA.has(e.index) && JSON.stringify(eA.get(e.index)) !== JSON.stringify(e));
console.log(`XRP escrows present in both scans with a different owner, destination, amount or time: ${changed.length}`);
console.log(`largest new escrows of other owners: ${part(added, false).sort((x, y) => (BigInt(y.amount) > BigInt(x.amount) ? 1 : -1)).slice(0, 5).map((e) => `${e.owner} ${xrp(e.amount)} XRP`).join('; ') || 'none'}`);
console.log(`largest escrows of other owners that are gone: ${part(gone, false).sort((x, y) => (BigInt(y.amount) > BigInt(x.amount) ? 1 : -1)).slice(0, 5).map((e) => `${e.owner} ${xrp(e.amount)} XRP`).join('; ') || 'none'}`);
