"""Checks for a network in which some servers run a build that does not contain the amendment.

Usage: scenarios_mixed.py <command>
  vote yes|no <node>...          set the vote on servers that know the amendment
  event <text>                   record every server's build, state and vote
  agree <key> <title>            every server reports the same hash for the same ledger
  warned <key> <title>           servers without the amendment warn that it has a majority
  blocked <key> <title>          servers without the amendment are amendment blocked
  progress <key> <title>         the rest of the network keeps validating

Environment: OLD = servers running the build without the amendment, e.g. "10,11";
SKIP = servers to leave out of an agree check; MAJORITY_SECONDS (default 900).
"""

import os
import sys
import time

from common import rpc, validator_count
from scenarios import (AMENDMENT, GENESIS, NET, PORT, Case, feature, ledger, majority_since,
                       results, save, validated_seq)

NODES = range(1, validator_count(NET) + 1)
OLD = sorted(int(n) for n in os.environ.get("OLD", "").split(",") if n)
SKIP = {int(n) for n in os.environ.get("SKIP", "").split(",") if n}
MAJORITY_SECONDS = int(os.environ.get("MAJORITY_SECONDS", "900"))
WARN_UNSUPPORTED_MAJORITY, WARN_AMENDMENT_BLOCKED = 1001, 1002
RUNNING = ("full", "validating", "proposing")


def expand(args):
    """Numbers and ranges such as 1-8."""
    for a in args:
        lo, _, hi = a.partition("-")
        yield from range(int(lo), int(hi or lo) + 1)


def info(n):
    return rpc(5100 + n, "server_info", timeout=10)["info"]


def knows(n):
    """What a server says about the amendment when asked by name, or None if it does not know it."""
    r = rpc(5100 + n, "feature", {"feature": AMENDMENT}, timeout=10)
    if "error" in r:
        return None
    found = [v for k, v in r.items() if isinstance(v, dict) and k != "request"]
    return found[0] if found else None


def snapshot():
    nodes = {}
    for n in NODES:
        try:
            i, f = info(n), knows(n)
            nodes[f"v{n}"] = {
                "build": i.get("build_version"), "state": i.get("server_state"),
                "validated": i.get("validated_ledger", {}).get("seq"),
                "knows_amendment": f is not None,
                "votes_yes": None if f is None or f.get("enabled") else not f.get("vetoed"),
                "amendment_blocked": bool(i.get("amendment_blocked")),
                "validator": "pubkey_validator" in i and i["pubkey_validator"] != "none"}
        except Exception as ex:  # a stopped server is part of this test
            nodes[f"v{n}"] = {"state": "no answer", "detail": str(ex)[:60]}
    return nodes


def event(text):
    nodes = snapshot()
    results["events"].append({
        "event": text, "ledger": validated_seq(), "close_time": ledger("validated")["close_time"],
        "feature": feature(), "nodes": nodes,
        "yes_votes": sum(1 for v in nodes.values() if v.get("votes_yes") and v.get("validator")),
        "validators_asked": sum(1 for v in nodes.values() if v.get("validator"))})
    save()
    print(text, "|", " ".join(
        f"{k}:{'old' if not v.get('knows_amendment') else 'new'}/{v.get('state')}"
        f"{'/BLOCKED' if v.get('amendment_blocked') else ''}" for k, v in nodes.items()))


def agree(key, title):
    c = Case("mixed", key, title)
    index = validated_seq()
    asked = [n for n in NODES if n not in SKIP]
    hashes, deadline = {}, time.time() + 90
    while time.time() < deadline and len(hashes) < len(asked):
        for n in asked:
            if n not in hashes:
                try:
                    got = rpc(5100 + n, "ledger", {"ledger_index": index}, timeout=10).get("ledger")
                except Exception:  # not answering yet
                    got = None
                if got and got.get("closed", True):
                    hashes[n] = (got["ledger_hash"], got["account_hash"], got["total_coins"])
        time.sleep(2)
    old_now = [n for n in asked if knows(n) is None]
    c.check("servers asked that run the build without the amendment", [n for n in OLD if n in asked],
            old_now)
    c.check(f"servers that returned ledger {index}", len(asked), len(hashes))
    c.check("different ledger hashes among them", 1, len({h[0] for h in hashes.values()}))
    c.check("different state hashes among them", 1, len({h[1] for h in hashes.values()}))
    c.check("different XRP totals among them", 1, len({h[2] for h in hashes.values()}))
    c.rec.update(ledger=index, ledger_hash=hashes[asked[0]][0] if asked[0] in hashes else None,
                 servers=asked, old_servers=old_now,
                 builds={f"v{n}": info(n).get("build_version") for n in asked})
    c.done()


def warned(key, title):
    c = Case("mixed", key, title)
    since = majority_since()
    c.check("the ledger records a majority for the amendment", True, since is not None)
    for n in OLD:
        i = info(n)
        warnings = {w["id"]: w for w in i.get("warnings", [])}
        c.check(f"server {n}: still running normally", True, i.get("server_state") in RUNNING)
        c.check(f"server {n}: not amendment blocked", False, bool(i.get("amendment_blocked")))
        c.check(f"server {n}: warns that an unsupported amendment has a majority", True,
                WARN_UNSUPPORTED_MAJORITY in warnings)
        details = warnings.get(WARN_UNSUPPORTED_MAJORITY, {}).get("details", {})
        c.check(f"server {n}: activation time it announces (majority time plus the waiting period)",
                (since or 0) + MAJORITY_SECONDS, details.get("expected_date"))
        c.rec.setdefault("warnings", {})[f"v{n}"] = list(warnings.values())
    c.rec.update(ledger=validated_seq(), majority_since=since)
    c.done()


def blocked(key, title):
    c = Case("mixed", key, title)
    c.check("amendment is enabled on the network", True, bool(feature().get("enabled")))
    seen = {}
    for n in OLD:
        i = info(n)
        warnings = {w["id"]: w for w in i.get("warnings", [])}
        c.check(f"server {n}: reports itself amendment blocked", True, bool(i.get("amendment_blocked")))
        c.check(f"server {n}: warning that it must be updated", True, WARN_AMENDMENT_BLOCKED in warnings)
        c.check(f"server {n}: no longer takes part in consensus", False, i.get("server_state") in RUNNING)
        r = rpc(5100 + n, "submit", {"tx_json": {"TransactionType": "AccountSet", "Account": GENESIS},
                                     "secret": "masterpassphrase"}, timeout=15)
        c.check(f"server {n}: refuses a transaction", "amendmentBlocked", r.get("error"))
        seen[f"v{n}"] = {"state": i.get("server_state"),
                         "validated": i.get("validated_ledger", {}).get("seq"),
                         "complete_ledgers": i.get("complete_ledgers"),
                         "warnings": list(warnings.values())}
    time.sleep(30)
    for n in OLD:
        seen[f"v{n}"]["validated_30s_later"] = info(n).get("validated_ledger", {}).get("seq")
    c.rec.update(ledger=validated_seq(), old_servers=seen)
    c.done()


def progress(key, title):
    c = Case("mixed", key, title)
    first = validated_seq()
    time.sleep(60)
    second = validated_seq()
    i = info(1)
    validators = sum(1 for n in NODES if "pubkey_validator" in info(n) and info(n)["pubkey_validator"] != "none")
    old_validators = [n for n in OLD if info(n).get("pubkey_validator", "none") != "none"]
    c.check("ledgers validated in one minute: at least ten", True, second - first >= 10)
    c.check("validators the first server sees proposing, besides itself",
            validators - len(old_validators) - 1, i.get("last_close", {}).get("proposers"))
    c.check("first server's state", True, i.get("server_state") in RUNNING)
    c.rec.update(ledger=second, ledgers_in_a_minute=second - first, quorum=i.get("validation_quorum"),
                 validators=validators, validators_blocked=old_validators)
    c.done()


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "vote":
        for n in expand(sys.argv[3:]):
            rpc(5100 + n, "feature", {"feature": AMENDMENT, "vetoed": sys.argv[2] == "no"})
        print("voting", sys.argv[2], list(expand(sys.argv[3:])))
    elif cmd == "event":
        event(" ".join(sys.argv[2:]))
    else:
        {"agree": agree, "warned": warned, "blocked": blocked, "progress": progress}[cmd](
            sys.argv[2], " ".join(sys.argv[3:]))
        save()
