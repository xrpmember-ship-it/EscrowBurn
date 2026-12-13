"""Randomized test of the escrow rules against an independent model, on a standalone server.

A random ledger is built: the 20 listed wallets, four ordinary accounts, and a few hundred XRP
escrows with random owners, destinations, amounts, time locks and conditions. Then thousands of
random transactions are sent (finish, cancel, create, payment, deposit-authorization changes),
signed by ordinary accounts and by listed wallets. Before looking at the server's answer, a small
model written from the specification, not from the server code under test, says what each
transaction must do. Every result, the XRP supply after every ledger and, at intervals, every
account and escrow in the ledger are compared with the model.

Modes: "burn" (amendment enabled) and "plain" (not enabled). A plain run gives the same
transactions whichever build it is sent to, so its results and its final ledger state can be
compared between the build with the amendment and the build without it.

On a network ("netrun") nothing closes ledgers on request: each group of transactions is sent
with a last ledger it may enter, and the test waits until every one of them is in a validated
ledger or can no longer enter one. The model then applies them in the order the network did.

Usage:
  random_test.py make <seed> <burn|plain> <bootstrap.json> <mainnet-escrows.json>
                      <mainnet-amendments.json> <ledger.json> <plan.json>
  random_test.py run <plan.json> <bootstrap.json> <rpc-port> <transactions> <result.json>
  random_test.py netrun <plan.json> <bootstrap.json> <rpc-port> <seconds> <result.json>
  random_test.py summary <output.json> <result.json>...
"""

import hashlib
import json
import random
import sys
import time

from common import (CONDITION, FULFILLMENT, ZERO256, account_index, escrow_index,
                    owner_dir_index, ripple_now, rpc)

XRP = 1_000_000
HOUR = 3600
YEAR = 365 * 24 * HOUR
TOTAL_DROPS = 100_000_000_000 * XRP
ESCROWS = 260
# Every account starts at this sequence number, above the numbers the planted escrows carry
# (1001 and up). An escrow's key contains the sequence number of the transaction that created
# it, so on a real ledger an account's escrows always have numbers below its current one. With
# accounts starting at 1, a long run brought an account to 1001 and its next EscrowCreate asked
# for a key a planted escrow already had, which no real ledger can contain.
FIRST_SEQUENCE = 5000
DEPOSIT_AUTH = 0x01000000
DISABLE_MASTER = 0x00100000
FEE, FEE_FULFIL = 12, 5000
BURN_ID = hashlib.sha512(b"EscrowBurn").hexdigest()[:64].upper()
# A second valid condition and fulfilment (PREIMAGE-SHA-256 of "aaa"), for the wrong-condition cases.
OTHER_FULFILLMENT = "A0058003616161"
OTHER_CONDITION = "A0258020" + hashlib.sha256(b"aaa").hexdigest().upper() + "810103"


def make(seed, mode, boot_path, wallets_path, rules_path, ledger_path, plan_path):
    rng = random.Random(seed)
    boot = json.load(open(boot_path))
    people = boot["people"]
    listed = [w["address"] for w in sorted(json.load(open(wallets_path))["wallets"],
                                           key=lambda w: w["n"])]
    ordinary = {n: people[n]["account_id"] for n in ("alice", "bob", "carol", "frank")}
    nobody = people["dave"]["account_id"]
    now = ripple_now()
    # Balances are large so that no account ever comes near its reserve: reserves are not modelled.
    accounts = {a: {"balance": 1_000_000 * XRP, "flags": DISABLE_MASTER, "count": 0, "key": "erin"}
                for a in listed}
    for name, a in ordinary.items():
        accounts[a] = {"balance": 1_000_000 * XRP, "flags": DEPOSIT_AUTH if name == "bob" else 0,
                       "count": 0, "key": name}
    everyone = list(accounts)
    dirs = {a: [] for a in accounts}
    escrows, state, seq = {}, [], 1000

    def past():
        return now - rng.randint(HOUR, YEAR)

    def future():
        return now + rng.randint(YEAR, 10 * YEAR)

    while len(escrows) < ESCROWS:
        owner = rng.choice(listed) if rng.random() < 0.6 else rng.choice(list(ordinary.values()))
        r = rng.random()
        dest = owner if r < 0.4 else nobody if r < 0.5 else rng.choice(everyone)
        condition = rng.random() < 0.25
        finish = rng.choice([None, "past", "past", "future", "future"])
        cancel = rng.choice([None, None, "past", "future"])
        if finish is None and not condition:
            continue
        if finish == "future" and cancel == "past":
            continue
        times = sorted([past(), past()]) if (finish, cancel) == ("past", "past") else \
            sorted([future(), future()]) if (finish, cancel) == ("future", "future") else \
            [past() if finish == "past" else future(), past() if cancel == "past" else future()]
        if times[0] == times[1]:
            continue
        finish = times[0] if finish else None
        cancel = times[1] if cancel else None
        linked = dest != owner and dest in accounts
        if len(dirs[owner]) >= 30 or (linked and len(dirs[dest]) >= 30):
            continue
        drops = rng.choice([1, rng.randint(2, XRP), rng.randint(XRP, 1000 * XRP)])
        seq += 1
        index = escrow_index(owner, seq)
        e = {"Account": owner, "Amount": str(drops), "Destination": dest, "Flags": 0,
             "LedgerEntryType": "Escrow", "OwnerNode": "0", "PreviousTxnID": ZERO256,
             "PreviousTxnLgrSeq": 0, "index": index}
        if finish is not None:
            e["FinishAfter"] = finish
        if cancel is not None:
            e["CancelAfter"] = cancel
        if condition:
            e["Condition"] = CONDITION
        dirs[owner].append(index)
        accounts[owner]["count"] += 1
        if linked:
            e["DestinationNode"] = "0"
            dirs[dest].append(index)
        state.append(e)
        escrows[f"{owner}:{seq}"] = {"owner": owner, "seq": seq, "dest": dest, "drops": drops,
                                     "finish": finish, "cancel": cancel, "condition": condition}

    for a, v in accounts.items():
        root = {"Account": a, "Balance": str(v["balance"]), "Flags": v["flags"],
                "LedgerEntryType": "AccountRoot", "OwnerCount": v["count"], "PreviousTxnID": ZERO256,
                "PreviousTxnLgrSeq": 0, "Sequence": FIRST_SEQUENCE, "index": account_index(a)}
        if v["key"] == "erin":
            root["RegularKey"] = people["erin"]["account_id"]
        state.append(root)
        if dirs[a]:
            index = owner_dir_index(a)
            state.append({"Flags": 0, "Indexes": sorted(dirs[a]), "LedgerEntryType": "DirectoryNode",
                          "Owner": a, "RootIndex": index, "index": index})
    genesis = None
    for entry in boot["ledger"]["accountState"]:
        kind = entry["LedgerEntryType"]
        if kind == "LedgerHashes":
            continue
        if kind == "AccountRoot":
            genesis = entry
        if kind == "Amendments":
            entry["Amendments"] = [a["id"] for a in json.load(open(rules_path))["enabled"]]
            entry.pop("Majorities", None)
            if mode == "burn":
                entry["Amendments"].append(BURN_ID)
        state.append(entry)
    used = sum(v["balance"] for v in accounts.values()) + sum(e["drops"] for e in escrows.values())
    genesis["Balance"] = str(TOTAL_DROPS - used)
    json.dump({"ledger": {"ledger_index": 200, "close_time": now, "close_time_resolution": 30,
                          "total_coins": str(TOTAL_DROPS), "accountState": state}},
              open(ledger_path, "w"))
    json.dump({"seed": seed, "mode": mode, "now": now, "listed": listed, "ordinary": ordinary,
               "nobody": nobody, "accounts": accounts, "escrows": escrows, "supply": TOTAL_DROPS,
               "genesis": genesis["Account"], "genesis_balance": int(genesis["Balance"])},
              open(plan_path, "w"))
    print(f"seed {seed} {mode}: {len(escrows)} escrows, "
          f"{sum(1 for e in escrows.values() if e['owner'] in listed)} owned by listed wallets")


class Model:
    """What the specification says each transaction does. Knows nothing about the server."""

    def __init__(self, plan):
        self.burn_enabled = plan["mode"] == "burn"
        self.now = plan["now"]
        self.listed = set(plan["listed"])
        self.accounts = plan["accounts"]  # address -> balance, flags, count, key
        self.escrows = plan["escrows"]  # "owner:seq" -> owner, seq, dest, drops, finish, cancel, condition
        self.gone = []  # keys of escrows that no longer exist
        self.supply = plan["supply"]
        self.burned = 0

    def burn_target(self, e):
        return self.burn_enabled and e["owner"] in self.listed

    def apply(self, op):
        """Return the result the transaction must have, and update the model if it applies."""
        kind, signer = op["kind"], self.accounts[op["signer"]]
        result = getattr(self, "_" + kind)(op, check_only=True)
        if result.startswith("tem"):
            return result  # malformed: never enters a ledger, costs nothing
        signer["balance"] -= op["fee"]
        self.supply -= op["fee"]
        if result == "tesSUCCESS":
            getattr(self, "_" + kind)(op, check_only=False)
        return result

    def _finish(self, op, check_only):
        given = op["proof"]  # none | right | other | condition-only
        if given == "condition-only":
            return "temMALFORMED"
        e = self.escrows.get(op["escrow"])
        if e is None:
            return "tecNO_TARGET"
        target = self.burn_target(e)
        if not target:
            if e["finish"] is not None and not self.now > e["finish"]:
                return "tecNO_PERMISSION"
            if e["cancel"] is not None and self.now > e["cancel"]:
                return "tecNO_PERMISSION"
        if (given == "right") != e["condition"] or given == "other":
            return "tecCRYPTOCONDITION_ERROR"
        if not target:
            dest = self.accounts.get(e["dest"])
            if dest is None:
                return "tecNO_DST"
            if dest["flags"] & DEPOSIT_AUTH and op["signer"] != e["dest"]:
                return "tecNO_PERMISSION"
        if check_only:
            return "tesSUCCESS"
        if target:
            self.supply -= e["drops"]
            self.burned += e["drops"]
        else:
            self.accounts[e["dest"]]["balance"] += e["drops"]
        self._remove(op["escrow"])
        return "tesSUCCESS"

    def _cancel(self, op, check_only):
        e = self.escrows.get(op["escrow"])
        if e is None:
            return "tecNO_TARGET"
        if self.burn_target(e) or e["cancel"] is None or not self.now > e["cancel"]:
            return "tecNO_PERMISSION"
        if check_only:
            return "tesSUCCESS"
        self.accounts[e["owner"]]["balance"] += e["drops"]
        self._remove(op["escrow"])
        return "tesSUCCESS"

    def _remove(self, key):
        e = self.escrows.pop(key)
        self.accounts[e["owner"]]["count"] -= 1
        self.gone.append(key)

    def _create(self, op, check_only):
        if op["finish"] is None and op["cancel"] is None:
            return "temBAD_EXPIRATION"
        if op["finish"] is None and not op["condition"]:
            return "temMALFORMED"
        if op["dest"] not in self.accounts:
            return "tecNO_DST"
        if check_only:
            return "tesSUCCESS"
        owner = self.accounts[op["signer"]]
        owner["balance"] -= op["drops"]
        owner["count"] += 1
        # The escrow's key needs the transaction's sequence number, known once it is in a ledger.
        self.escrows[f"{op['signer']}:{op['sequence']}"] = {
            "owner": op["signer"], "seq": op["sequence"], "dest": op["dest"], "drops": op["drops"],
            "finish": op["finish"], "cancel": op["cancel"], "condition": op["condition"]}
        return "tesSUCCESS"

    def _payment(self, op, check_only):
        dest = self.accounts[op["dest"]]
        if dest["flags"] & DEPOSIT_AUTH:
            return "tecNO_PERMISSION"
        if check_only:
            return "tesSUCCESS"
        self.accounts[op["signer"]]["balance"] -= op["drops"]
        dest["balance"] += op["drops"]
        return "tesSUCCESS"

    def _deposit(self, op, check_only):
        if not check_only:
            a = self.accounts[op["signer"]]
            a["flags"] = (a["flags"] | DEPOSIT_AUTH) if op["on"] else (a["flags"] & ~DEPOSIT_AUTH)
        return "tesSUCCESS"


def to_tx(op):
    if op["kind"] in ("finish", "cancel"):
        owner, _, seq = op["escrow"].partition(":")
        tx = {"TransactionType": "EscrowFinish" if op["kind"] == "finish" else "EscrowCancel",
              "Owner": owner, "OfferSequence": int(seq)}
        proof = op.get("proof")
        if proof == "right":
            tx.update(Condition=CONDITION, Fulfillment=FULFILLMENT)
        elif proof == "other":
            tx.update(Condition=OTHER_CONDITION, Fulfillment=OTHER_FULFILLMENT)
        elif proof == "condition-only":
            tx.update(Condition=CONDITION)
    elif op["kind"] == "create":
        tx = {"TransactionType": "EscrowCreate", "Destination": op["dest"], "Amount": str(op["drops"])}
        if op["finish"] is not None:
            tx["FinishAfter"] = op["finish"]
        if op["cancel"] is not None:
            tx["CancelAfter"] = op["cancel"]
        if op["condition"]:
            tx["Condition"] = CONDITION
    elif op["kind"] == "payment":
        tx = {"TransactionType": "Payment", "Destination": op["dest"], "Amount": str(op["drops"])}
    else:
        tx = {"TransactionType": "AccountSet", ("SetFlag" if op["on"] else "ClearFlag"): 9}
    return dict(tx, Account=op["signer"], Fee=str(op["fee"]))


def next_op(rng, m, plan):
    """Pick a random transaction. Uses the model only to find interesting targets."""
    ordinary = list(plan["ordinary"].values())
    everyone = list(m.accounts)
    signer = rng.choice(ordinary) if rng.random() < 0.6 else rng.choice(plan["listed"])
    r = rng.random()
    if r < 0.62:
        kind = "finish" if r < 0.47 else "cancel"
        t = rng.random()
        if t < 0.85 and m.escrows:
            key = rng.choice(list(m.escrows))
        elif t < 0.95 and m.gone:
            key = rng.choice(m.gone)
        else:
            key = f"{rng.choice(everyone)}:{rng.randint(1, 999)}"
        op = {"kind": kind, "signer": signer, "escrow": key, "fee": FEE}
        e = m.escrows.get(key)
        if e and rng.random() < 0.25:
            # The owner or the destination signs, which matters for deposit authorization.
            op["signer"] = rng.choice([s for s in (e["owner"], e["dest"]) if s in m.accounts])
        if kind == "finish":
            has = bool(e and e["condition"])
            op["proof"] = rng.choices(["right", "none", "other", "condition-only"],
                                      [70, 15, 10, 5] if has else [10, 82, 4, 4])[0]
            if op["proof"] in ("right", "other"):
                op["fee"] = FEE_FULFIL
        return op
    if r < 0.82:
        t = rng.random()
        dest = signer if t < 0.4 else plan["nobody"] if t < 0.45 else rng.choice(everyone)
        condition = rng.random() < 0.3
        finish = None if condition and rng.random() < 0.5 else m.now + rng.randint(YEAR, 5 * YEAR)
        cancel = None if rng.random() < 0.5 else (finish or m.now) + rng.randint(YEAR, 5 * YEAR)
        if cancel is not None and rng.random() < 0.05:
            finish, condition = None, False  # neither a finish time nor a condition: malformed
        return {"kind": "create", "signer": signer, "dest": dest, "fee": FEE, "condition": condition,
                "drops": rng.choice([1, rng.randint(2, XRP), rng.randint(XRP, 3 * XRP)]),
                "finish": finish, "cancel": cancel}
    if r < 0.94:
        return {"kind": "payment", "signer": signer, "fee": FEE, "drops": rng.randint(1, 2 * XRP),
                "dest": rng.choice([a for a in everyone if a != signer])}
    return {"kind": "deposit", "signer": rng.choice(ordinary), "fee": FEE, "on": rng.random() < 0.5}


def state_of(port, index):
    entries, marker = [], None
    while True:
        params = {"ledger_index": index, "limit": 2000}
        if marker:
            params["marker"] = marker
        r = rpc(port, "ledger_data", params)
        entries += r["state"]
        marker = r.get("marker")
        if not marker:
            return entries


def audit(port, m, plan):
    """Compare every account and every escrow in the ledger with the model."""
    index = rpc(port, "ledger", {"ledger_index": "validated"})["ledger"]["ledger_index"]
    entries = state_of(port, index)
    problems = []
    roots = {e["Account"]: e for e in entries if e["LedgerEntryType"] == "AccountRoot"}
    for a, v in m.accounts.items():
        got = roots.get(a)
        if not got or int(got["Balance"]) != v["balance"] or got["OwnerCount"] != v["count"] or \
                bool(got["Flags"] & DEPOSIT_AUTH) != bool(v["flags"] & DEPOSIT_AUTH):
            problems.append(f"account {a}: model {v['balance']}/{v['count']}, ledger "
                            f"{got and got['Balance']}/{got and got['OwnerCount']}")
    if plan["nobody"] in roots:
        problems.append("the account that must not exist was created")
    have = {e["index"]: int(e["Amount"]) for e in entries if e["LedgerEntryType"] == "Escrow"}
    want = {escrow_index(e["owner"], e["seq"]): e["drops"] for e in m.escrows.values()}
    if have != want:
        problems.append(f"escrows differ: {len(set(have) ^ set(want))} keys, "
                        f"{sum(1 for k in have if k in want and have[k] != want[k])} amounts")
    total = int(rpc(port, "ledger", {"ledger_index": index})["ledger"]["total_coins"])
    held = sum(int(e["Balance"]) for e in roots.values()) + sum(have.values())
    if total != m.supply or held != total:
        problems.append(f"supply: model {m.supply}, ledger {total}, balances plus escrows {held}")
    digest = hashlib.sha256(json.dumps(
        sorted((e for e in entries if e["LedgerEntryType"] != "LedgerHashes"),
               key=lambda e: e["index"]), sort_keys=True).encode()).hexdigest()
    return problems, digest, index


def validated_seq(port):
    return rpc(port, "server_info")["info"]["validated_ledger"]["seq"]


def run(plan_path, boot_path, port, wanted, out_path, seconds=0):
    """`wanted` transactions on a standalone server, or, with `seconds`, that long on a network."""
    net, started = seconds > 0, time.time()
    plan = json.load(open(plan_path))
    people = json.load(open(boot_path))["people"]
    m = Model(plan)
    rng = random.Random(plan["seed"] * 7919 + 1)
    build = rpc(port, "server_info")["info"]["build_version"]
    counts, mismatches, problems, done, ledgers, trace = {}, [], [], 0, 0, hashlib.sha256()
    malformed, repeats = set(), 0
    while (time.time() - started < seconds if net else done < wanted) and len(mismatches) < 20:
        size = rng.randint(4, 24) if net else rng.choice([1, 1, 1, 2, 3, 4])
        group = [next_op(rng, m, plan) for _ in range(size)]
        if rng.random() < 0.05 and m.escrows:
            # Two accounts go for the same escrow in the same ledger.
            key = rng.choice(list(m.escrows))
            proof = "right" if m.escrows[key]["condition"] else "none"
            group += [{"kind": "finish", "signer": s, "escrow": key, "proof": proof,
                       "fee": FEE_FULFIL if proof == "right" else FEE}
                      for s in rng.sample(list(plan["ordinary"].values()), 2)]
        sent = []
        last = validated_seq(port) + 8 if net else None
        for op in group:
            tx = to_tx(op)
            if net:
                tx["LastLedgerSequence"] = last
            r = rpc(port, "submit", {"tx_json": tx,
                                     "secret": people[m.accounts[op["signer"]]["key"]]["master_seed"]})
            sent.append((op, r.get("engine_result", r.get("error")), r.get("tx_json", {}).get("hash")))
        if net:
            # Wait until every transaction is validated, or the last ledger it could enter is.
            waiting = [h for _, first, h in sent if h and not str(first).startswith("tem")]
            while waiting and validated_seq(port) <= last:
                waiting = [h for h in waiting
                           if not rpc(port, "tx", {"transaction": h}).get("validated")]
                if waiting:
                    time.sleep(1)
        else:
            rpc(port, "ledger_accept")
        ledgers += 1
        landed = []
        for op, first, h in sent:
            t = rpc(port, "tx", {"transaction": h}) if h else {}
            if t.get("validated"):
                op["sequence"] = t["Sequence"]
                landed.append(((t["ledger_index"], t["meta"]["TransactionIndex"]), op,
                               t["meta"]["TransactionResult"], h))
            else:
                # Not in a ledger: the model must call it malformed, and so must the server. The
                # model is only asked; a transaction that is in no ledger changes nothing.
                want = getattr(m, "_" + op["kind"])(op, check_only=True)
                done += 1
                counts[f"{op['kind']} {want}"] = counts.get(f"{op['kind']} {want}", 0) + 1
                trace.update(f"{h}:{first};".encode())
                # A server remembers a malformed transaction by its hash and answers an identical
                # second submission with temBAD_SIGNATURE ("cached bad" in NetworkOPs.cpp). The
                # sequence number is not used up, so a repeat of the same random choice is identical.
                expect = "temBAD_SIGNATURE" if h in malformed else want
                repeats += h in malformed
                malformed.add(h)
                if not want.startswith("tem") or first != expect:
                    mismatches.append({"op": op, "model": want, "server": first, "in_ledger": False,
                                       "hash": h, "expected_from_server": expect})
        for _, op, got, h in sorted(landed, key=lambda x: x[0]):
            want = m.apply(op)
            done += 1
            counts[f"{op['kind']} {want}"] = counts.get(f"{op['kind']} {want}", 0) + 1
            trace.update(f"{h}:{got};".encode())
            if want != got:
                mismatches.append({"op": op, "model": want, "server": got, "hash": h,
                                   "escrow": m.escrows.get(op.get("escrow", ""))})
        total = int(rpc(port, "ledger", {"ledger_index": "validated"})["ledger"]["total_coins"])
        if total != m.supply:
            problems.append(f"after {done} transactions: supply model {m.supply}, ledger {total}")
            break
        if ledgers % 400 == 0:
            problems += audit(port, m, plan)[0]
            if problems:
                break
    found, digest, index = audit(port, m, plan)
    problems += found
    result = {"seed": plan["seed"], "mode": plan["mode"], "build": build, "transactions": done,
              "on_a_network": net, "seconds": round(time.time() - started),
              "ledgers": ledgers, "final_ledger": index, "results": dict(sorted(counts.items())),
              "malformed_sent_twice": repeats,
              "mismatches": mismatches, "audit_problems": problems, "supply_start": plan["supply"],
              "supply_end": m.supply, "burned_drops": m.burned, "escrows_left": len(m.escrows),
              "trace_digest": trace.hexdigest(), "state_digest": digest,
              "pass": not mismatches and not problems}
    json.dump(result, open(out_path, "w"), indent=1)
    print(f"seed {plan['seed']} {plan['mode']} on {build}: {done} transactions in {ledgers} "
          f"{'groups' if net else 'ledgers'}, "
          f"{len(mismatches)} mismatches, {len(problems)} audit problems, burned {m.burned / XRP:,.6f} XRP"
          f" -> {'PASS' if result['pass'] else 'FAIL'}")
    for x in mismatches[:5]:
        print("   mismatch:", json.dumps(x)[:400])
    for x in problems[:5]:
        print("   problem:", x)


def summary(out_path, paths):
    runs = [json.load(open(p)) for p in paths]
    pairs, by_seed = [], {}
    for r in runs:
        if r["mode"] == "plain":
            by_seed.setdefault(r["seed"], []).append(r)
    for seed, rs in sorted(by_seed.items()):
        if len(rs) >= 2:
            pairs.append({"seed": seed, "builds": sorted(r["build"] for r in rs),
                          "same_results": len({r["trace_digest"] for r in rs}) == 1,
                          "same_final_state": len({r["state_digest"] for r in rs}) == 1})
    total = {}
    for r in runs:
        for k, v in r["results"].items():
            key = f"{r['mode']}: {k}"
            total[key] = total.get(key, 0) + v
    out = {"runs": runs, "plain_runs_compared_between_builds": pairs,
           "transactions": sum(r["transactions"] for r in runs),
           "malformed_sent_twice": sum(r.get("malformed_sent_twice", 0) for r in runs),
           "results_by_mode": dict(sorted(total.items())),
           "pass": all(r["pass"] for r in runs) and all(p["same_results"] and p["same_final_state"]
                                                        for p in pairs)}
    json.dump(out, open(out_path, "w"), indent=1)
    print(f"runs {len(runs)}, transactions {out['transactions']}, "
          f"failed runs {sum(1 for r in runs if not r['pass'])}, seeds compared between builds {len(pairs)}, "
          f"seeds that differ {sum(1 for p in pairs if not (p['same_results'] and p['same_final_state']))}"
          f" -> {'PASS' if out['pass'] else 'FAIL'}")


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "make":
        make(int(a[1]), a[2], *a[3:8])
    elif a[0] == "run":
        run(a[1], a[2], int(a[3]), int(a[4]), a[5])
    elif a[0] == "netrun":
        run(a[1], a[2], int(a[3]), 0, a[5], seconds=int(a[4]))
    else:
        summary(a[1], a[2:])
