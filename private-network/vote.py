"""Set or show the validators' votes on the EscrowBurn amendment.

Usage: vote.py show | vote.py accept <validator>... | vote.py reject <validator>...
A validator can be a number or a range such as 1-28.
"""

import os
import sys

from common import rpc, validator_count

NAME = "EscrowBurn"
NET = os.environ.get("NET", os.path.expanduser("~/xrpburn/net"))


def expand(args):
    for a in args:
        lo, _, hi = a.partition("-")
        yield from range(int(lo), int(hi or lo) + 1)


def show():
    yes, no, silent, seen = [], [], [], None
    for n in range(1, validator_count(NET) + 1):
        try:
            r = rpc(5100 + n, "feature", {"feature": NAME}, timeout=8)
        except Exception:  # a stopped validator is part of some tests
            silent.append(n)
            continue
        (amendment_id, f), = [(k, v) for k, v in r.items() if isinstance(v, dict)]
        (no if f.get("vetoed") else yes).append(n)
        seen = seen or (amendment_id, f)
    print(f"voting yes: {len(yes)} {yes}")
    print(f"voting no: {len(no)} {no}" + (f"; not answering: {silent}" if silent else ""))
    if seen:
        amendment_id, f = seen
        print(f"id {amendment_id[:16]}.. supported={f.get('supported')} enabled={f.get('enabled')} "
              f"count={f.get('count')} validations={f.get('validations')} threshold={f.get('threshold')}")


if sys.argv[1] in ("accept", "reject"):
    for n in expand(sys.argv[2:]):
        rpc(5100 + n, "feature", {"feature": NAME, "vetoed": sys.argv[1] == "reject"})
show()
