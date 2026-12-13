"""Build the ledger the private network starts from.

It takes the state of a freshly started server (fees, amendments, genesis account) and adds:
  * Ripple's 20 declared escrow wallets, with their main-network balances;
  * a copy of every XRP escrow those wallets own on the main network;
  * extra escrows on wallets that own none, one per edge case to be exercised;
  * three ordinary test accounts.

Usage: make_ledger.py <bootstrap.json> <mainnet-escrows.json> <ledger.json> <manifest.json>

Options, from the environment (none of them is set for the plain runs):
  RULES=<mainnet-amendments.json>  enable exactly the amendments the main network has enabled,
                                   instead of the few a fresh ledger starts with
  LISTED_KEY=<person>              make that test person's key the regular key of all 20 wallets,
                                   so that tests can sign transactions as a listed wallet
  EXTRA=1                          fund one more test account and add escrows for the Batch tests
  PREENABLE=1                      with RULES: start with EscrowBurn already enabled. Only for trying
                                   test scripts out quickly; no reported run uses it
"""

import hashlib
import json
import os
import sys

from common import (CONDITION, ZERO256, account_index, escrow_index, owner_dir_index,
                    ripple_now)

START_SEQ = 200
TOTAL_DROPS = 100_000_000_000 * 1_000_000
XRP = 1_000_000
HOUR = 3600
YEAR = 365 * 24 * HOUR

boot = json.load(open(sys.argv[1]))
main = json.load(open(sys.argv[2]))
now = ripple_now()
wallet = {w["n"]: w for w in main["wallets"]}
people = boot["people"]  # alice, bob, carol are funded; dave is deliberately not.
RULES = os.environ.get("RULES")
LISTED_KEY = os.environ.get("LISTED_KEY")
EXTRA = os.environ.get("EXTRA") == "1"

state = []
accounts = {}  # address -> AccountRoot entry
directories = {}  # address -> list of entry indexes
manifest = {"start_seq": START_SEQ, "created_at": now, "wallets": {}, "real_escrows": [],
            "scenario_escrows": {}, "people": people,
            "mainnet_ledger": main["ledger_index"]}


def add_account(address, drops, flags=0):
    accounts[address] = {
        "Account": address, "Balance": str(drops), "Flags": flags,
        "LedgerEntryType": "AccountRoot", "OwnerCount": 0,
        "PreviousTxnID": ZERO256, "PreviousTxnLgrSeq": 0, "Sequence": 1,
        "index": account_index(address),
    }


def link(address, index):
    directories.setdefault(address, []).append(index)


for name in ("alice", "bob", "carol") + (("frank",) if EXTRA else ()):
    add_account(people[name]["account_id"], 1_000_000 * XRP)

for n, w in sorted(wallet.items()):
    add_account(w["address"], int(w["balance"]), w["flags"])
    manifest["wallets"][str(n)] = w["address"]
    if LISTED_KEY:
        # On the main network these wallets have their master key disabled and are operated with
        # keys nobody outside Ripple holds. A regular key of our own lets a test sign for them.
        accounts[w["address"]]["RegularKey"] = people[LISTED_KEY]["account_id"]
if LISTED_KEY:
    manifest["listed_key"] = LISTED_KEY

# The real escrows, unchanged apart from the directory page they sit on.
for n, w in sorted(wallet.items()):
    for e in w["escrows"]:
        seq = e.pop("CreateSequence")
        if escrow_index(w["address"], seq) != e["index"]:
            raise SystemExit(f"index mismatch for {e['index']}")
        e["OwnerNode"] = "0"
        if e["Destination"] != w["address"]:
            raise SystemExit("a real escrow pays another account; not handled")
        state.append(e)
        link(w["address"], e["index"])
        accounts[w["address"]]["OwnerCount"] += 1
        manifest["real_escrows"].append({"wallet": n, "owner": w["address"], "seq": seq,
                                         "drops": e["Amount"], "finish_after": e["FinishAfter"]})


def plant(key, n, seq, xrp_drops, note, dest=None, finish=None, cancel=None, condition=False):
    owner = wallet[n]["address"]
    if wallet[n]["escrows"]:
        raise SystemExit(f"wallet {n} owns real escrows; keep scenarios off it")
    dest = dest or owner
    e = {"Account": owner, "Amount": str(xrp_drops), "Destination": dest, "Flags": 0,
         "LedgerEntryType": "Escrow", "OwnerNode": "0", "PreviousTxnID": ZERO256,
         "PreviousTxnLgrSeq": 0, "index": escrow_index(owner, seq)}
    if finish is not None:
        e["FinishAfter"] = finish
    if cancel is not None:
        e["CancelAfter"] = cancel
    if condition:
        e["Condition"] = CONDITION
    link(owner, e["index"])
    accounts[owner]["OwnerCount"] += 1
    if dest != owner and dest in accounts:
        e["DestinationNode"] = "0"
        link(dest, e["index"])
    state.append(e)
    manifest["scenario_escrows"][key] = {
        "wallet": n, "owner": owner, "seq": seq, "drops": str(xrp_drops), "dest": dest,
        "finish_after": finish, "cancel_after": cancel, "condition": condition, "note": note,
        "index": e["index"]}


bob = people["bob"]["account_id"]
dave = people["dave"]["account_id"]
past, future = now - HOUR, now + 10 * YEAR

plant("unlocked_pre", 1, 9001, 1_000 * XRP, "unlocked; finished before the amendment", finish=past)
plant("expired_pre", 10, 9002, 2_000 * XRP, "cancel time passed; cancelled before the amendment",
      finish=now - 2 * HOUR, cancel=past)
plant("expired_post", 10, 9003, 2_000 * XRP, "cancel time passed; tried after the amendment",
      finish=now - 2 * HOUR, cancel=past)
plant("condition_pre", 11, 9004, 3_000 * XRP, "conditional; finished before the amendment",
      cancel=future, condition=True)
plant("condition_post", 11, 9005, 3_000 * XRP, "conditional; finished after the amendment",
      cancel=future, condition=True)
plant("to_bob_pre", 12, 9006, 4_000 * XRP, "unlocked, pays bob; finished before the amendment",
      dest=bob, finish=past)
plant("to_bob_post", 12, 9007, 4_000 * XRP, "locked, pays bob; finished after the amendment",
      dest=bob, finish=future)
plant("to_nobody_post", 13, 9008, 5_000 * XRP, "locked, pays an account that does not exist",
      dest=dave, finish=future)
plant("cancellable_later_post", 14, 9009, 6_000 * XRP, "locked, cancel time far in the future",
      finish=future, cancel=now + 20 * YEAR)
plant("locked_both", 15, 9010, 7_000 * XRP, "locked; tried before and after the amendment",
      finish=future)
plant("one_drop_post", 17, 9011, 1, "smallest possible escrow", finish=future)
plant("unlocked_post", 18, 9012, 8_000 * XRP,
      "already unlocked when the amendment is enabled, never finished before", finish=past)
plant("double_finish_post", 19, 9013, 9_000 * XRP, "finished twice", finish=future)
if EXTRA:
    plant("batch_a", 20, 9101, 1_000 * XRP, "burned in a Batch with batch_b", finish=future)
    plant("batch_b", 20, 9102, 2_000 * XRP, "burned in a Batch with batch_a", dest=bob, finish=future)
    plant("batch_mixed", 20, 9103, 3_000 * XRP, "burned in a Batch next to a payment", finish=future)
    plant("batch_fail", 20, 9104, 4_000 * XRP, "in an all-or-nothing Batch that fails", finish=future)
    plant("batch_independent", 20, 9105, 5_000 * XRP, "in an independent Batch", finish=future)
    plant("race", 20, 9106, 6_000 * XRP, "finish attempted in every ledger around activation",
          finish=future)

for address, entries in directories.items():
    index = owner_dir_index(address)
    state.append({"Flags": 0, "Indexes": sorted(entries), "LedgerEntryType": "DirectoryNode",
                  "Owner": address, "RootIndex": index, "index": index})

genesis = None
for entry in boot["ledger"]["accountState"]:
    kind = entry["LedgerEntryType"]
    if kind == "LedgerHashes":
        continue
    if kind == "AccountRoot":
        genesis = entry
    if kind == "Amendments" and RULES:
        rules = json.load(open(RULES))
        entry["Amendments"] = [a["id"] for a in rules["enabled"]]
        if os.environ.get("PREENABLE") == "1":
            entry["Amendments"].append(hashlib.sha512(b"EscrowBurn").hexdigest()[:64].upper())
        entry.pop("Majorities", None)
        manifest["rules"] = {"source": "main network", "ledger_index": rules["ledger_index"],
                             "enabled": len(entry["Amendments"]),
                             "names": sorted(a["name"] for a in rules["enabled"]
                                             if a["name"] and not a.get("retired"))}
    state.append(entry)
if genesis is None:
    raise SystemExit("no genesis account in the bootstrap ledger")
if RULES and "rules" not in manifest:
    raise SystemExit("the bootstrap ledger has no Amendments entry to replace")

held = sum(int(a["Balance"]) for a in accounts.values())
escrowed = sum(int(e["Amount"]) for e in state if e["LedgerEntryType"] == "Escrow")
genesis["Balance"] = str(TOTAL_DROPS - held - escrowed)
if int(genesis["Balance"]) <= 0:
    raise SystemExit("total supply too small")
state.extend(accounts.values())

manifest.update({"total_drops": str(TOTAL_DROPS), "escrowed_drops": str(escrowed),
                 "real_escrowed_drops": str(sum(int(e["drops"]) for e in manifest["real_escrows"])),
                 "genesis": genesis["Account"]})
ledger = {"ledger": {"ledger_index": START_SEQ, "close_time": now, "close_time_resolution": 30,
                     "total_coins": str(TOTAL_DROPS), "accountState": state}}
json.dump(ledger, open(sys.argv[3], "w"))
json.dump(manifest, open(sys.argv[4], "w"), indent=1)
print(f"entries {len(state)}, escrows {sum(1 for e in state if e['LedgerEntryType'] == 'Escrow')}, "
      f"escrowed {escrowed // XRP:,} XRP, genesis {int(genesis['Balance']) // XRP:,} XRP")
