"""Collect what the private network needs from a throwaway standalone server: the state of a
fresh ledger, keys for the validators, and six test accounts.

Usage: bootstrap.py <rpc-port> <output.json> <validators>
"""

import json
import sys

from common import rpc

port = int(sys.argv[1])
ledger = rpc(port, "ledger", {"ledger_index": "closed", "full": True})["ledger"]
people = {}
# erin only lends her key (see LISTED_KEY in make_ledger.py); frank is funded for some runs only;
# grace and heidi exist only as keys until a scenario funds them.
for name in ("alice", "bob", "carol", "dave", "erin", "frank", "grace", "heidi"):
    r = rpc(port, "wallet_propose", {"passphrase": f"escrowburn-private-network-{name}"})
    people[name] = {"account_id": r["account_id"], "master_seed": r["master_seed"]}
validators = []
for _ in range(int(sys.argv[3])):
    r = rpc(port, "validation_create")
    validators.append({"public_key": r["validation_public_key"], "seed": r["validation_seed"]})
json.dump({"ledger": ledger, "people": people, "validators": validators}, open(sys.argv[2], "w"))
print("fresh ledger entries:", [e["LedgerEntryType"] for e in ledger["accountState"]])
print("validators:", len(validators))
print("accounts:", {k: v["account_id"] for k, v in people.items()})
