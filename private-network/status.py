"""One-screen summary of every validator in the private network.

Usage: status.py [--each]     (--each prints one line per validator)
"""

import collections
import os
import sys

from common import rpc, validator_count

NET = os.environ.get("NET", os.path.expanduser("~/xrpburn/net"))
rows = []
for n in range(1, validator_count(NET) + 1):
    try:
        i = rpc(5100 + n, "server_info", timeout=8)["info"]
        v = i.get("validated_ledger", {})
        rows.append((n, i["server_state"], i.get("peers"), v.get("seq"), (v.get("hash") or "")[:12],
                     i.get("validation_quorum"), i.get("complete_ledgers")))
    except Exception as ex:  # a stopped validator is part of some tests
        rows.append((n, "no answer", None, None, "", None, str(ex)[:40]))
if "--each" in sys.argv:
    for r in rows:
        print("v%-2d %-10s peers %-3s validated %-6s %s quorum %s complete %s" % r)
states = collections.Counter(r[1] for r in rows)
seqs = [r[3] for r in rows if r[3]]
print(f"validators {len(rows)}: " + ", ".join(f"{k} {v}" for k, v in states.items()))
if seqs:
    top = max(seqs)
    hashes = {r[4] for r in rows if r[3] == top}
    peers = [r[2] for r in rows if r[2] is not None]
    print(f"validated ledger {min(seqs)} to {top}; {sum(1 for s in seqs if s == top)} are on {top} "
          f"with {len(hashes)} hash(es); quorum {rows[0][5]}; peers per validator {min(peers)} to {max(peers)}")
