#!/usr/bin/env python3
"""Static evidence checks only; does not build or execute xrpld.
Usage: python3 verify_review.py DOCS_CHECKOUT FEATURE_CHECKOUT BASE_CHECKOUT [LIVE_TOML]
Checkouts must be the commits identified in CODEX-REVIEW-25b40bd.md.
"""
import hashlib
import pathlib
import re
import sys
import tomllib

docs, code, base = map(pathlib.Path, sys.argv[1:4])

def read(root, name):
    return (root / name).read_text()

def check(label, value):
    if not value:
        raise AssertionError(label)
    print('PASS: ' + label)

bundle = read(docs, 'review-pack/FULL-SOURCE-25b40bd.txt')
parts = re.split(r'^===== FILE: (.*?) \| (AFTER|BEFORE) \| (\d+) lines =====\n', bundle, flags=re.M)
for i in range(1, len(parts), 4):
    name, version, count, body = parts[i:i+4]
    lines = re.findall(r'^\s*(\d+)  (.*)$', body, re.M)
    check(f'{version} {name}: numbered source complete', [int(n) for n, _ in lines] == list(range(1, int(count)+1)))
    source = '\n'.join(line for _, line in lines)
    root = code if version == 'AFTER' else base
    check(f'{version} {name}: matches repository source', source.rstrip('\n') == read(root, name).rstrip('\n'))

finish = 'src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp'
after, before = read(code, finish), read(base, finish)
old_start = before.index('    // Check cryptocondition fulfillment\n')
old_end = before.index('\n    if (!ctx_.view().rules().enabled(featureSmartEscrow))', old_start)
old_block = before[old_start:old_end]
old_body = old_block[old_block.index('{')+1:old_block.rfind('}')]
helper_start = after.index('checkEscrowCondition(ApplyContext const& ctx, SLE const& escrow)\n{')
helper_body_start = after.index('{', helper_start)+1
helper_body_end = after.index('\n    return tesSUCCESS;\n}', helper_body_start)
helper_body = after[helper_body_start:helper_body_end]

def compact(text):
    text = re.sub(r'//[^\n]*', '', text)
    return re.sub(r'\s+', '', text)

check('extracted crypto-condition statements identical after parameter substitution', compact(old_body.replace('ctx_', 'ctx').replace('(*escrow)', 'escrow')) == compact(helper_body))
restored = after.replace('#include <xrpl/protocol/BurnedEscrowAccounts.h>\n', '')
restored = restored.replace('#include <xrpl/tx/ApplyContext.h>\n', '')
start = restored.index('// Checks the transaction\'s crypto-condition')
end = restored.index('TER\nEscrowFinish::doApply()', start)
restored = restored[:start] + restored[end:]
restored = restored.replace('    if (ctx_.view().rules().enabled(featureEscrowBurn) && isBurnTargetEscrow(*escrow))\n        return burnEscrow(ctx_, escrow);\n\n', '')
restored = restored.replace('    if (auto const ter = checkEscrowCondition(ctx_, *escrow); !isTesSuccess(ter))\n        return ter;\n', old_block+'\n')
check('ordinary EscrowFinish reconstructed to base, ignoring whitespace and line comments', compact(restored) == compact(before))

owners_source = read(code, 'src/libxrpl/protocol/BurnedEscrowAccounts.cpp')
array = owners_source.split('kBurnTargetEscrowOwners = {', 1)[1].split('};', 1)[0]
owners = re.findall(r'"(r[1-9A-HJ-NP-Za-km-z]+)"', array)
check('20 distinct literal addresses', len(owners) == len(set(owners)) == 20)
proposal = read(docs, 'PROPOSAL-EscrowBurn.md')
listed = re.findall(r'^\| \d{2} \| `(r[^`]+)` \|', proposal, re.M)
check('proposal ordered table exactly matches code', owners == listed)
evidence = read(docs, 'ACCOUNT-EVIDENCE.md')
listed_evidence = re.findall(r'^\| `(r[^`]+)` \| (?:yes|\*\*no\*\*) \| #\d{2} \|', evidence, re.M)
check('account-evidence ordered table exactly matches code', owners == listed_evidence)

alphabet = 'rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz'
check('base58 alphabet has 58 distinct symbols', len(alphabet) == len(set(alphabet)) == 58)
ids = []
for owner in owners:
    number = 0
    for char in owner:
        number = number * 58 + alphabet.index(char)
    raw = number.to_bytes((number.bit_length()+7)//8, 'big')
    raw = b'\0' * (len(owner)-len(owner.lstrip(alphabet[0]))) + raw
    assert len(raw) == 25 and raw[0] == 0, owner
    assert hashlib.sha256(hashlib.sha256(raw[:-4]).digest()).digest()[:4] == raw[-4:], owner
    ids.append(raw[1:-4])
check('all 20 independently decode with valid checksum, version and unique 160-bit ID', len(set(ids)) == 20)

saved = (docs / 'evidence/ripple-xrp-ledger.toml').read_bytes()
# Connector-materialized review inputs may carry an extra terminal newline.
recorded = '0b86130a149e204ab917cb02a585c91418372cc265bef1c145fb5d88e6c5594a'
if hashlib.sha256(saved).hexdigest() != recorded and hashlib.sha256(saved[:-1]).hexdigest() == recorded:
    saved = saved[:-1]
check('repository TOML hash equals recorded evidence hash', hashlib.sha256(saved).hexdigest() == recorded)
for label, payload in [('repository TOML', saved)] + ([('live TOML', pathlib.Path(sys.argv[4]).read_bytes())] if len(sys.argv)>4 else []):
    accounts = tomllib.loads(payload.decode())['ACCOUNTS']
    listed = [a['address'] for a in accounts if re.fullmatch(r'Ripple Escrow Wallet #\d{2}', a.get('desc', ''))]
    check(label + ' ordered account list exactly matches code', owners == listed)
    print(label + ' SHA-256: ' + hashlib.sha256(payload).hexdigest())
    if label == 'live TOML':
        check('live TOML byte-for-byte matches repository evidence', payload == saved)

amendment = hashlib.sha512(b'EscrowBurn').digest()[:32].hex().upper()
check('EscrowBurn SHA512Half matches proposal', amendment in proposal)
check('EscrowBurn supported, default vote No', 'XRPL_FEATURE(EscrowBurn,Supported::Yes,VoteBehavior::DefaultNo)' in compact(read(code, 'include/xrpl/protocol/detail/features.macro')))
print('EscrowBurn amendment ID: '+amendment)
print('No xrpld executable, unit tests, network tests or sanitizer tests were run by this script.')
