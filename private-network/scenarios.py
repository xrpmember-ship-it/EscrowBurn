"""Exercise the EscrowBurn amendment on the private network and record every result.

Usage: scenarios.py <phase>
  pre       behaviour while the amendment is not enabled
  pending   behaviour while the amendment has a majority but is not yet enabled
  post      every case once the amendment is enabled
  burnall   finish all remaining main-network escrows, then audit the whole ledger
  traffic   submit a no-op transaction every few seconds so that ledgers keep closing
  wait-ledger <n> | wait-enabled | state
  vote-check <key> <title>      record the outcome of the last vote count
  node-check <n> <key> <title>  record that validator n caught up after a restart
  hold                          wait until enabled, logging the held majority every half hour

Results accumulate in $NET/results.json (default ~/xrpburn/net).
"""

import json
import os
import sys
import time

from common import CONDITION, FULFILLMENT, ripple_now, rpc, validator_count

NET = os.environ.get("NET", os.path.expanduser("~/xrpburn/net"))
PORT = int(os.environ.get("PORT", "5101"))
XRP = 1_000_000
AMENDMENT = "EscrowBurn"
# The single ledger entry that records enabled amendments and pending majorities.
AMENDMENTS_INDEX = "7DB0788C020F02780A673DC74757F23823FA3014C1866E72CC4CD8B226CD6EF4"
manifest = json.load(open(f"{NET}/manifest.json"))
VALIDATORS = range(1, validator_count(NET) + 1)
people = manifest["people"]
GENESIS = manifest["genesis"]
RESULTS = f"{NET}/results.json"
results = json.load(open(RESULTS)) if os.path.exists(RESULTS) else {"records": [], "events": []}


def save():
    json.dump(results, open(RESULTS, "w"), indent=1)


def addr(who):
    """A test person's name, "wallet<n>" for a listed wallet, or an address as it is."""
    if who in people:
        return people[who]["account_id"]
    return manifest["wallets"][who[6:]] if who.startswith("wallet") else who


def secret(who):
    if who == "genesis":
        return "masterpassphrase"
    # A listed wallet signs with the regular key the test gave it (LISTED_KEY in make_ledger.py).
    return people[manifest["listed_key"] if who.startswith("wallet") else who]["master_seed"]


def validated_seq():
    return rpc(PORT, "server_info")["info"]["validated_ledger"]["seq"]


def ledger(index, transactions=False):
    return rpc(PORT, "ledger", {"ledger_index": index, "transactions": transactions,
                                "expand": transactions})["ledger"]


def balance(who):
    r = rpc(PORT, "account_info", {"account": addr(who), "ledger_index": "validated"})
    return int(r["account_data"]["Balance"]) if "account_data" in r else None


def owner_count(who):
    r = rpc(PORT, "account_info", {"account": addr(who), "ledger_index": "validated"})
    return r["account_data"]["OwnerCount"] if "account_data" in r else None


def escrow_exists(owner, seq):
    r = rpc(PORT, "ledger_entry", {"escrow": {"owner": owner, "seq": seq},
                                   "ledger_index": "validated"})
    return "node" in r


def feature():
    r = rpc(PORT, "feature", {"feature": AMENDMENT})
    (amendment_id, f), = [(k, v) for k, v in r.items() if isinstance(v, dict)]
    return dict(f, id=amendment_id)


def majority_since():
    """Close time at which the amendment gained its majority, from the ledger itself."""
    node = rpc(PORT, "ledger_entry", {"amendments": AMENDMENTS_INDEX,
                                      "ledger_index": "validated"}).get("node", {})
    for m in node.get("Majorities", []):
        if m["Majority"]["Amendment"] == feature()["id"]:
            return m["Majority"]["CloseTime"]
    return None


def amendment_history():
    """Every amendment pseudo-transaction the network has recorded, oldest first."""
    found = []
    for index in range((manifest["start_seq"] // 256 + 1) * 256, validated_seq() + 1, 256):
        for n in (index, index + 1):
            if n > validated_seq():
                continue
            cur = ledger(n, True)
            for t in cur["transactions"]:
                if t["TransactionType"] == "EnableAmendment":
                    kind = {0x00010000: "got majority", 0x00020000: "lost majority"}.get(
                        t.get("Flags", 0), "enabled")
                    found.append({"ledger": n, "close_time": cur["close_time"],
                                  "amendment": t["Amendment"], "what": kind, "hash": t["hash"]})
    return found


def multisign(tx, signers):
    """Have each signer sign on the server, then submit the multi-signed transaction."""
    tx = dict(tx, SigningPubKey="")
    tx.setdefault("Fee", str(20 * (len(signers) + 1)))
    tx["Sequence"] = rpc(PORT, "account_info", {"account": tx["Account"],
                                                "ledger_index": "current"})["account_data"]["Sequence"]
    for name in signers:
        r = rpc(PORT, "sign_for", {"account": addr(name), "secret": secret(name), "tx_json": tx})
        if "tx_json" not in r:
            return r
        tx = r["tx_json"]
    return rpc(PORT, "submit_multisigned", {"tx_json": tx})


def submit(who, tx, fee=None, signers=None):
    """Sign on the server, submit, and wait for the validated outcome. With `signers`, the
    transaction is multi-signed by those accounts instead of signed with the sender's key."""
    tx = dict(tx, Account=GENESIS if who == "genesis" else addr(who))
    tx["LastLedgerSequence"] = validated_seq() + 12
    if fee:
        tx["Fee"] = str(fee)
    if signers:
        r = multisign(tx, signers)
    else:
        r = rpc(PORT, "submit", {"tx_json": tx, "secret": secret(who)})
    if "engine_result" not in r:
        return {"result": r.get("error", "error"), "detail": r.get("error_message"), "applied": False}
    out = {"result": r["engine_result"], "hash": r["tx_json"]["hash"], "applied": False,
           "fee": int(r["tx_json"]["Fee"])}
    if r["engine_result"][:3] in ("tem", "tef", "tel"):
        return out
    deadline = time.time() + 120
    while time.time() < deadline:
        t = rpc(PORT, "tx", {"transaction": out["hash"]})
        if t.get("validated"):
            out.update(result=t["meta"]["TransactionResult"], ledger=t["ledger_index"],
                       applied=True, meta=t["meta"])
            return out
        time.sleep(1.5)
    out["result"] = "not_validated:" + out["result"]
    return out


def destroyed_beyond_fees(index):
    """Drops removed from the supply in a ledger, other than transaction fees."""
    cur, prev = ledger(index, True), ledger(index - 1)
    fees = sum(int(t["Fee"]) for t in cur["transactions"])
    return int(prev["total_coins"]) - int(cur["total_coins"]) - fees


class Case:
    def __init__(self, phase, key, title):
        self.rec = {"phase": phase, "id": f"{phase}-{key}", "title": title, "steps": [],
                    "checks": [], "feature_enabled": feature().get("enabled")}

    def step(self, label, who, tx, expect, fee=None, signers=None):
        """Submit and record. With expect=None the result is recorded but not judged, for a
        step whose result is the reference that a later step is compared with."""
        out = submit(who, tx, fee, signers)
        meta = out.pop("meta", None)
        self.rec["steps"].append({"label": label, "signer": who,
                                  "tx": {k: v for k, v in tx.items()}, "expected": expect, **out})
        if signers:
            self.rec["steps"][-1]["signed_by"] = list(signers)
        if expect is not None:
            self.check(f"{label}: result", expect, out["result"])
        out["meta"] = meta
        return out

    def check(self, name, expected, actual):
        ok = expected == actual
        self.rec["checks"].append({"name": name, "expected": expected, "actual": actual, "ok": ok})
        return ok

    def burned(self, name, out, expected_drops):
        actual = destroyed_beyond_fees(out["ledger"]) if out.get("applied") else None
        return self.check(f"{name}: drops destroyed beyond fees in ledger {out.get('ledger')}",
                          expected_drops, actual)

    def done(self):
        self.rec["pass"] = all(c["ok"] for c in self.rec["checks"])
        results["records"] = [r for r in results["records"] if r["id"] != self.rec["id"]]
        results["records"].append(self.rec)
        save()
        bad = [c for c in self.rec["checks"] if not c["ok"]]
        print(("PASS " if self.rec["pass"] else "FAIL ") + self.rec["id"] + "  " + self.rec["title"])
        for c in bad:
            print(f"     {c['name']}: expected {c['expected']}, got {c['actual']}")


def planted(key):
    return manifest["scenario_escrows"][key]


def finish_tx(e, fulfil=False):
    tx = {"TransactionType": "EscrowFinish", "Owner": e["owner"], "OfferSequence": e["seq"]}
    if fulfil:
        tx.update(Condition=CONDITION, Fulfillment=FULFILLMENT)
    return tx


def cancel_tx(e):
    return {"TransactionType": "EscrowCancel", "Owner": e["owner"], "OfferSequence": e["seq"]}


def wait_close_time_after(t):
    while True:
        if ledger("validated")["close_time"] > t:
            return
        time.sleep(3)


def ordinary_cases(phase):
    """Escrows owned by an account that is not on the list behave as they always have."""
    carol = addr("carol")

    c = Case(phase, "ordinary-finish", "Ordinary escrow: locked until its time, then delivered")
    finish = ripple_now() + 30
    made = c.step("create", "alice", {"TransactionType": "EscrowCreate", "Destination": carol,
                                      "Amount": str(50 * XRP), "FinishAfter": finish}, "tesSUCCESS")
    e = {"owner": addr("alice"), "seq": rpc(PORT, "tx", {"transaction": made["hash"]})["Sequence"]}
    c.step("finish while locked", "bob", finish_tx(e), "tecNO_PERMISSION")
    wait_close_time_after(finish + 5)
    before = balance("carol")
    out = c.step("finish after its time", "bob", finish_tx(e), "tesSUCCESS")
    c.check("destination received the escrow", before + 50 * XRP, balance("carol"))
    c.burned("ordinary finish", out, 0)
    c.done()

    c = Case(phase, "ordinary-cancel", "Ordinary escrow: returned to its owner on cancel")
    finish = ripple_now() + 20
    made = c.step("create", "alice", {"TransactionType": "EscrowCreate", "Destination": carol,
                                      "Amount": str(60 * XRP), "FinishAfter": finish,
                                      "CancelAfter": finish + 10}, "tesSUCCESS")
    e = {"owner": addr("alice"), "seq": rpc(PORT, "tx", {"transaction": made["hash"]})["Sequence"]}
    wait_close_time_after(finish + 15)
    before = balance("alice")
    out = c.step("cancel after its cancel time", "bob", cancel_tx(e), "tesSUCCESS")
    c.check("owner got the escrow back", before + 60 * XRP, balance("alice"))
    c.burned("ordinary cancel", out, 0)
    c.done()

    c = Case(phase, "ordinary-condition", "Ordinary conditional escrow: delivered with the fulfilment")
    made = c.step("create", "alice", {"TransactionType": "EscrowCreate", "Destination": carol,
                                      "Amount": str(70 * XRP), "Condition": CONDITION,
                                      "CancelAfter": ripple_now() + 3600}, "tesSUCCESS")
    e = {"owner": addr("alice"), "seq": rpc(PORT, "tx", {"transaction": made["hash"]})["Sequence"]}
    c.step("finish without the fulfilment", "bob", finish_tx(e), "tecCRYPTOCONDITION_ERROR")
    before = balance("carol")
    out = c.step("finish with the fulfilment", "bob", finish_tx(e, True), "tesSUCCESS", fee=5000)
    c.check("destination received the escrow", before + 70 * XRP, balance("carol"))
    c.burned("conditional finish", out, 0)
    c.done()

    listed = manifest["wallets"]["16"]
    c = Case(phase, "pays-listed", "Ordinary escrow that pays a listed wallet: delivered, not burned")
    finish = ripple_now() + 20
    made = c.step("create", "alice", {"TransactionType": "EscrowCreate", "Destination": listed,
                                      "Amount": str(80 * XRP), "FinishAfter": finish}, "tesSUCCESS")
    e = {"owner": addr("alice"), "seq": rpc(PORT, "tx", {"transaction": made["hash"]})["Sequence"]}
    wait_close_time_after(finish + 5)
    before = balance(listed)
    out = c.step("finish", "bob", finish_tx(e), "tesSUCCESS")
    c.check("listed wallet received the escrow", before + 80 * XRP, balance(listed))
    c.burned("finish to a listed wallet", out, 0)
    c.done()


def locked_case(phase):
    e = planted("locked_both")
    real = manifest["real_escrows"][0]
    c = Case(phase, "listed-locked", "Listed wallet's locked escrow cannot be finished or cancelled yet")
    supply = int(ledger("validated")["total_coins"])
    a = c.step("finish a locked test escrow", "alice", finish_tx(e), "tecNO_PERMISSION")
    c.step("cancel it", "alice", cancel_tx(e), "tecNO_PERMISSION")
    b = c.step("finish a real main-network escrow", "alice", finish_tx(real), "tecNO_PERMISSION")
    c.check("test escrow still in the ledger", True, escrow_exists(e["owner"], e["seq"]))
    c.check("real escrow still in the ledger", True, escrow_exists(real["owner"], real["seq"]))
    c.burned("failed finish", a, 0)
    c.burned("failed finish of real escrow", b, 0)
    c.done()


def phase_pre():
    results["events"].append({"event": "pre phase", "ledger": validated_seq(), "feature": feature()})
    locked_case("pre")

    e = planted("unlocked_pre")
    c = Case("pre", "listed-unlocked", "Listed wallet's unlocked escrow is delivered normally")
    before = balance(e["owner"])
    out = c.step("finish", "alice", finish_tx(e), "tesSUCCESS")
    c.check("owner (its own destination) received it", before + int(e["drops"]), balance(e["owner"]))
    c.burned("finish", out, 0)
    c.done()

    e = planted("expired_pre")
    c = Case("pre", "listed-expired", "Listed wallet's expired escrow can be cancelled back to its owner")
    before = balance(e["owner"])
    c.step("finish after the cancel time", "alice", finish_tx(e), "tecNO_PERMISSION")
    out = c.step("cancel", "alice", cancel_tx(e), "tesSUCCESS")
    c.check("owner got it back", before + int(e["drops"]), balance(e["owner"]))
    c.burned("cancel", out, 0)
    c.done()

    e = planted("condition_pre")
    c = Case("pre", "listed-condition", "Listed wallet's conditional escrow is delivered with the fulfilment")
    before = balance(e["owner"])
    c.step("finish without the fulfilment", "alice", finish_tx(e), "tecCRYPTOCONDITION_ERROR")
    out = c.step("finish with the fulfilment", "alice", finish_tx(e, True), "tesSUCCESS", fee=5000)
    c.check("owner (its own destination) received it", before + int(e["drops"]), balance(e["owner"]))
    c.burned("finish", out, 0)
    c.done()

    e = planted("to_bob_pre")
    c = Case("pre", "listed-pays-bob", "Listed wallet's unlocked escrow to another account is delivered")
    before = balance("bob")
    out = c.step("finish", "carol", finish_tx(e), "tesSUCCESS")
    c.check("bob received it", before + int(e["drops"]), balance("bob"))
    c.burned("finish", out, 0)
    c.done()

    ordinary_cases("pre")


def phase_pending():
    f = feature()
    results["events"].append({"event": "pending phase", "ledger": validated_seq(), "feature": f})
    c = Case("pending", "majority-not-enabled", "A majority alone changes nothing")
    since = majority_since()
    c.rec["majority_close_time"] = since
    c.check("the ledger records a majority for the amendment", True, since is not None)
    c.check("amendment is not enabled", False, f.get("enabled"))
    c.done()
    locked_case("pending")


def burn_case(key, title, signer="alice", fulfil=False, before_steps=None, expect_first=None):
    e = planted(key)
    c = Case("post", key, title)
    owner_before, count_before = balance(e["owner"]), owner_count(e["owner"])
    dest_before = balance(e["dest"]) if e["dest"] != e["owner"] else None
    for label, who, tx, expect in (before_steps(e) if before_steps else []):
        c.step(label, who, tx, expect)
    if before_steps:
        dest_before = balance(e["dest"]) if e["dest"] != e["owner"] else None
        owner_before = balance(e["owner"])
    out = c.step("finish", signer, finish_tx(e, fulfil), "tesSUCCESS", fee=5000 if fulfil else None)
    c.burned("finish", out, int(e["drops"]))
    c.check("owner's balance unchanged", owner_before, balance(e["owner"]))
    c.check("owner's object count fell by one", count_before - 1, owner_count(e["owner"]))
    c.check("escrow removed from the ledger", False, escrow_exists(e["owner"], e["seq"]))
    if e["dest"] != e["owner"]:
        c.check("destination's balance unchanged", dest_before, balance(e["dest"]))
    return c, e, out


def phase_post():
    f = feature()
    results["events"].append({"event": "post phase", "ledger": validated_seq(), "feature": f})
    c = Case("post", "enabled", "The amendment is enabled on the network")
    c.check("amendment is enabled", True, f.get("enabled"))
    c.done()

    e = planted("locked_both")
    c = Case("post", "simulate", "A dry run reports the burn without changing the ledger")
    sim = rpc(PORT, "simulate", {"tx_json": dict(finish_tx(e), Account=addr("carol"))})
    c.rec["steps"].append({"label": "simulate", "tx": finish_tx(e),
                           "result": sim.get("engine_result", sim.get("error"))})
    c.check("simulated result", "tesSUCCESS", sim.get("engine_result"))
    c.check("escrow still in the ledger afterwards", True, escrow_exists(e["owner"], e["seq"]))
    c.done()

    c, e, _ = burn_case("locked_both", "Locked escrow is burned when finished by a third party",
                        signer="carol")
    c.step("finish the same escrow again", "carol", finish_tx(e), "tecNO_TARGET")
    c.step("cancel it after the burn", "carol", cancel_tx(e), "tecNO_TARGET")
    c.done()

    c, _, _ = burn_case(
        "expired_post", "Escrow past its cancel time: cancel is refused, finish burns it",
        before_steps=lambda e: [("cancel", "alice", cancel_tx(e), "tecNO_PERMISSION")])
    c.done()

    c, _, _ = burn_case(
        "condition_post", "Conditional escrow: still needs its fulfilment, then burns", fulfil=True,
        before_steps=lambda e: [("finish without the fulfilment", "alice", finish_tx(e),
                                 "tecCRYPTOCONDITION_ERROR")])
    c.done()

    c, e, _ = burn_case(
        "to_bob_post", "Escrow paying another account that requires deposit authorization: burned",
        before_steps=lambda e: [("bob turns on Deposit Authorization", "bob",
                                 {"TransactionType": "AccountSet", "SetFlag": 9}, "tesSUCCESS")])
    left = rpc(PORT, "account_objects", {"account": addr("bob"), "type": "escrow", "limit": 400,
                                         "ledger_index": "validated"})
    c.check("escrow no longer listed under the destination", False,
            e["index"] in [o["index"] for o in left.get("account_objects", [])])
    c.done()

    c, e, _ = burn_case("to_nobody_post", "Escrow paying an account that does not exist: burned")
    c.check("destination account still does not exist", None, balance(e["dest"]))
    c.done()

    c, _, _ = burn_case(
        "cancellable_later_post", "Escrow with a future cancel time: cancel is refused, finish burns it",
        before_steps=lambda e: [("cancel", "alice", cancel_tx(e), "tecNO_PERMISSION")])
    c.done()

    c, _, _ = burn_case("one_drop_post", "Smallest possible escrow (one drop) is burned")
    c.done()

    c, _, _ = burn_case("unlocked_post",
                        "Escrow that had already unlocked before the amendment is burned too")
    c.done()

    c, e, _ = burn_case("double_finish_post", "An escrow can only be burned once")
    c.step("second finish", "bob", finish_tx(e), "tecNO_TARGET")
    c.done()

    real = manifest["real_escrows"][0]
    c = Case("post", "real-first", "A copy of a real main-network escrow is burned")
    owner_before = balance(real["owner"])
    c.step("cancel", "alice", cancel_tx(real), "tecNO_PERMISSION")
    out = c.step("finish", "alice", finish_tx(real), "tesSUCCESS")
    c.burned("finish", out, int(real["drops"]))
    c.check("owner's balance unchanged", owner_before, balance(real["owner"]))
    c.done()

    ordinary_cases("post")


def all_state():
    entries, marker = [], None
    index = validated_seq()
    while True:
        r = rpc(PORT, "ledger_data", {"ledger_index": index, "limit": 2000, "marker": marker}
                if marker else {"ledger_index": index, "limit": 2000})
        entries += r["state"]
        marker = r.get("marker")
        if not marker:
            return index, entries


def phase_burnall():
    c = Case("burnall", "all-real", "Every remaining copy of a real escrow is burned")
    todo = [e for e in manifest["real_escrows"] if escrow_exists(e["owner"], e["seq"])]
    start_seq = validated_seq()
    supply_before = int(ledger(start_seq)["total_coins"])
    expected = sum(int(e["drops"]) for e in todo)
    # A dozen at a time, each batch validated before the next, so that one account never has
    # more transactions waiting than the transaction queue accepts.
    outcomes, ledgers, pending = {}, set(), list(todo)
    for _ in range(30):
        if not pending:
            break
        batch, pending = pending[:12], pending[12:]
        seq = rpc(PORT, "account_info", {"account": addr("alice"),
                                         "ledger_index": "current"})["account_data"]["Sequence"]
        sent = []
        for i, e in enumerate(batch):
            tx = dict(finish_tx(e), Account=addr("alice"), Sequence=seq + i,
                      LastLedgerSequence=validated_seq() + 12)
            r = rpc(PORT, "submit", {"tx_json": tx, "secret": secret("alice")})
            sent.append((e, r.get("tx_json", {}).get("hash"), r.get("engine_result")))
        deadline = time.time() + 90
        for e, h, prelim in sent:
            res = None
            while h and time.time() < deadline:
                t = rpc(PORT, "tx", {"transaction": h})
                if t.get("validated"):
                    res = t["meta"]["TransactionResult"]
                    ledgers.add(t["ledger_index"])
                    break
                time.sleep(1.5)
            if res is None:
                pending.append(e)  # never validated: try again in a later batch
            else:
                outcomes[res] = outcomes.get(res, 0) + 1
    c.rec["steps"].append({"label": f"finish {len(todo)} escrows", "outcomes": outcomes,
                           "ledgers": sorted(ledgers)})
    c.check("escrows finished", {"tesSUCCESS": len(todo)}, outcomes)
    burned = sum(destroyed_beyond_fees(n) for n in range(start_seq + 1, max(ledgers) + 1)) if ledgers else None
    c.check("drops destroyed beyond fees", expected, burned)
    c.check("real escrows left", 0, sum(1 for e in manifest["real_escrows"] if escrow_exists(e["owner"], e["seq"])))
    c.rec["supply_before"], c.rec["supply_after"] = supply_before, int(ledger("validated")["total_coins"])
    c.done()

    c = Case("burnall", "audit", "Whole-ledger audit after the burns")
    index, entries = all_state()
    held = sum(int(e["Balance"]) for e in entries if e["LedgerEntryType"] == "AccountRoot")
    escrows = [e for e in entries if e["LedgerEntryType"] == "Escrow"]
    locked = sum(int(e["Amount"]) for e in escrows if isinstance(e["Amount"], str))
    listed = set(manifest["wallets"].values())
    total = int(ledger(index)["total_coins"])
    c.check(f"supply equals every balance plus every escrow (ledger {index})", total, held + locked)
    c.check("escrows still owned by listed wallets", 0, sum(1 for e in escrows if e["Account"] in listed))
    hashes = {n: rpc(5100 + n, "ledger", {"ledger_index": index})["ledger"]["ledger_hash"] for n in VALIDATORS}
    c.check(f"all {len(hashes)} validators agree on that ledger", 1, len(set(hashes.values())))
    start = int(manifest["total_drops"])
    c.rec.update(audit_ledger=index, ledger_hash=hashes[1], supply_start=start, supply_now=total,
                 supply_removed=start - total, escrows_left=len(escrows))
    c.done()
    results["events"].append({"event": "final", "ledger": index, "total_coins": total,
                              "feature": feature()})
    results["amendment_history"] = [h for h in amendment_history()
                                    if h["amendment"] == feature()["id"]]
    save()


def traffic():
    while True:
        try:
            rpc(PORT, "submit", {"tx_json": {"TransactionType": "AccountSet", "Account": GENESIS},
                                 "secret": "masterpassphrase"})
        except Exception as ex:  # the network may be restarting
            print("traffic:", ex, flush=True)
        time.sleep(float(os.environ.get("TRAFFIC_INTERVAL", "4.5")))


def vote_check(key, title):
    """Record what the last vote count did. Expected values come from the environment:
    COUNT, VALIDATIONS, THRESHOLD, MAJORITY (yes or no), LAST (latest pseudo-transaction)."""
    want = os.environ
    c = Case("voting", key, title)
    f = feature()
    c.check("validators voting yes at the last count", int(want["COUNT"]), f.get("count"))
    c.check("validators counted", int(want["VALIDATIONS"]), f.get("validations"))
    c.check("yes votes needed: more than", int(want["THRESHOLD"]), f.get("threshold"))
    since = majority_since()
    c.check("the ledger records a majority for the amendment", want["MAJORITY"] == "yes", since is not None)
    c.check("amendment enabled", False, bool(f.get("enabled")))
    history = [h for h in amendment_history() if h["amendment"] == f["id"]]
    c.check("latest amendment pseudo-transaction", want.get("LAST", "none"),
            history[-1]["what"] if history else "none")
    c.rec.update(ledger=validated_seq(), majority_since=since)
    c.done()


def node_check(n, key, title):
    """A validator that was stopped and started again must come back to the same ledger.
    VETOED (true or false), if set, is the vote it is expected to still hold."""
    c = Case("restart", key, title)
    started, state, seq = time.time(), None, 0
    while time.time() - started < 900:
        try:
            info = rpc(5100 + n, "server_info", timeout=8)["info"]
            state, seq = info["server_state"], info.get("validated_ledger", {}).get("seq", 0)
            if state in ("full", "validating", "proposing") and seq >= validated_seq() - 3:
                break
        except Exception:  # still starting
            pass
        time.sleep(5)
    c.check("server state is full, validating or proposing", True,
            state in ("full", "validating", "proposing"))
    index = min(seq, validated_seq())
    mine = rpc(5100 + n, "ledger", {"ledger_index": index}).get("ledger", {})
    ref = ledger(index)
    c.check(f"hash of ledger {index} matches validator 1", ref["ledger_hash"], mine.get("ledger_hash"))
    c.check("total XRP matches validator 1", ref["total_coins"], mine.get("total_coins"))
    theirs = rpc(5100 + n, "feature", {"feature": AMENDMENT})
    theirs = next(v for v in theirs.values() if isinstance(v, dict))
    c.check("amendment enabled, as on validator 1", bool(feature().get("enabled")), bool(theirs.get("enabled")))
    if "VETOED" in os.environ:
        c.check("its vote survived the restart: voting no", os.environ["VETOED"] == "true",
                bool(theirs.get("vetoed")))
    c.rec.update(validator=n, seconds_to_catch_up=round(time.time() - started), ledger=index)
    c.done()


def hold():
    """Wait for the amendment to be enabled, noting every half hour that the majority still stands."""
    last = 0
    while not feature().get("enabled"):
        if time.time() - last >= 1800:
            last = time.time()
            since = majority_since()
            results["events"].append({"event": "majority still held", "ledger": validated_seq(),
                                      "close_time": ledger("validated")["close_time"],
                                      "feature": feature(), "majority_since": since})
            save()
            print("holding: ledger", validated_seq(), "majority since", since, flush=True)
        time.sleep(15)
    print("enabled at or before ledger", validated_seq(), feature())



def main():
    cmd = sys.argv[1]
    # Validators that a test has stopped on purpose, as a comma-separated list.
    DOWN = {int(n) for n in os.environ.get("DOWN", "").split(",") if n}
    if cmd == "traffic":
        traffic()
    elif cmd == "state":
        print("validated", validated_seq(), "close", ledger("validated")["close_time"], "feature", feature())
    elif cmd == "event":
        votes = {n: rpc(5100 + n, "feature", {"feature": AMENDMENT}) for n in VALIDATORS if n not in DOWN}
        vetoed = {f"v{n}": next(v for v in r.values() if isinstance(v, dict)).get("vetoed")
                  for n, r in votes.items()}
        results["events"].append({"event": " ".join(sys.argv[2:]), "ledger": validated_seq(),
                                  "yes_votes": sum(1 for v in vetoed.values() if v is False),
                                  "validators_asked": len(vetoed),
                                  "close_time": ledger("validated")["close_time"],
                                  "feature": feature(), "vetoed": vetoed})
        save()
        print({k: v for k, v in results["events"][-1].items() if k != "vetoed"})
    elif cmd == "wait-ledger":
        while validated_seq() < int(sys.argv[2]):
            time.sleep(5)
        print("validated", validated_seq(), feature())
    elif cmd == "vote-check":
        vote_check(sys.argv[2], " ".join(sys.argv[3:]))
    elif cmd == "node-check":
        node_check(int(sys.argv[2]), sys.argv[3], " ".join(sys.argv[4:]))
    elif cmd == "hold":
        hold()
    elif cmd == "wait-enabled":
        while not feature().get("enabled"):
            time.sleep(10)
        print("enabled at or before ledger", validated_seq(), feature())
    else:
        {"pre": phase_pre, "pending": phase_pending, "post": phase_post, "burnall": phase_burnall}[cmd]()
        save()
        done = [r for r in results["records"] if r["phase"] == cmd]
        print(f"{cmd}: {sum(r['pass'] for r in done)} of {len(done)} cases passed")


if __name__ == "__main__":
    main()
