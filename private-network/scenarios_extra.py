"""More cases on the private network: transactions signed by a listed wallet, token escrows,
Batch transactions, and a finish attempted in every ledger around activation.

The network must have been started with LISTED_KEY, EXTRA and RULES set (see make_ledger.py):
a listed wallet can only sign here because the test gave it a regular key of its own, and token
escrows and Batch need the main network's amendments.

Usage: scenarios_extra.py <phase>
  listed-pre    a listed wallet creates, finishes and cancels escrows before the amendment
  listed-post   the same wallet's escrows, old and new, once the amendment is enabled
  tokens        a listed wallet's token escrows (trust-line token and MPT) are not burn targets
  batch         burns inside Batch transactions
  race          try to finish one locked escrow in every ledger until it succeeds (run in the
                background from before activation); race-record then stores what happened
"""

import json
import os
import sys
import time
from decimal import Decimal

from common import CONDITION, account_id, ripple_now
from scenarios import (NET, PORT, XRP, Case, addr, amendment_history, balance,
                       cancel_tx, escrow_exists, feature, finish_tx, ledger, manifest, owner_count,
                       planted, results, rpc, save, validated_seq, wait_close_time_after)

HOUR = 3600
YEAR = 365 * 24 * HOUR
W = "wallet16"  # owns no escrow at the start; signs with the regular key the test gave it
BIG = "wallet2"  # owns real main-network escrow copies and holds a large balance
STATE = f"{NET}/extra.json"
RACE = f"{NET}/race.json"
state = json.load(open(STATE)) if os.path.exists(STATE) else {}


def keep():
    json.dump(state, open(STATE, "w"), indent=1)


def create(c, label, who, drops=None, dest=None, finish=None, cancel=None, condition=False,
           amount=None, expect="tesSUCCESS", signers=None):
    """Create an escrow and return what is needed to finish or cancel it."""
    tx = {"TransactionType": "EscrowCreate", "Destination": addr(dest or who),
          "Amount": amount if amount is not None else str(drops)}
    if finish is not None:
        tx["FinishAfter"] = finish
    if cancel is not None:
        tx["CancelAfter"] = cancel
    if condition:
        tx["Condition"] = CONDITION
    out = c.step(label, who, tx, expect, signers=signers)
    seq = rpc(PORT, "tx", {"transaction": out["hash"]}).get("Sequence")         if out["result"] == "tesSUCCESS" else None  # no escrow exists after any other result
    return {"owner": addr(who), "seq": seq, "drops": drops, "dest": addr(dest or who),
            "result": out["result"]}


def burn(c, label, e, signer="alice", fulfil=False, signers=None, extra=None):
    """Finish an escrow that must be burned, and check that exactly its XRP left the supply."""
    owner_before, count_before = balance(e["owner"]), owner_count(e["owner"])
    dest_before = balance(e["dest"])
    out = c.step(label, signer, dict(finish_tx(e, fulfil), **(extra or {})), "tesSUCCESS",
                 fee=5000 if fulfil else None, signers=signers)
    fee = out.get("fee", 0)
    c.burned(label, out, e["drops"])
    c.check(f"{label}: owner's balance unchanged",
            owner_before - (fee if addr(signer) == e["owner"] else 0), balance(e["owner"]))
    c.check(f"{label}: owner's object count fell by one", count_before - 1, owner_count(e["owner"]))
    c.check(f"{label}: escrow removed from the ledger", False, escrow_exists(e["owner"], e["seq"]))
    if e["dest"] != e["owner"]:
        c.check(f"{label}: destination received nothing",
                dest_before - (fee if addr(signer) == e["dest"] else 0), balance(e["dest"]))
    return out


def phase_listed_pre():
    f = feature()
    results["events"].append({"event": "listed wallet signing, before", "ledger": validated_seq(),
                              "feature": f})

    c = Case("lpre", "payments", "A listed wallet receives and sends ordinary payments")
    c.check("amendment is not enabled", False, bool(f.get("enabled")))
    before = balance(W)
    out = c.step("alice pays the listed wallet", "alice",
                 {"TransactionType": "Payment", "Destination": addr(W), "Amount": str(1000 * XRP)},
                 "tesSUCCESS")
    c.check("listed wallet received the payment", before + 1000 * XRP, balance(W))
    c.burned("payment in", out, 0)
    before, bob_before = balance(W), balance("bob")
    out = c.step("the listed wallet pays bob (signed with its test key)", W,
                 {"TransactionType": "Payment", "Destination": addr("bob"), "Amount": str(XRP)},
                 "tesSUCCESS")
    c.check("bob received the payment", bob_before + XRP, balance("bob"))
    c.check("listed wallet paid the amount and the fee", before - XRP - out.get("fee", 0), balance(W))
    c.burned("payment out", out, 0)
    c.done()

    c = Case("lpre", "own-escrow", "A listed wallet's own new escrow is delivered at its time")
    finish = ripple_now() + 25
    e = create(c, "the listed wallet creates an escrow to itself", W, 10 * XRP, finish=finish)
    c.step("finish while locked", "bob", finish_tx(e), "tecNO_PERMISSION")
    wait_close_time_after(finish + 5)
    before = balance(W)
    out = c.step("finish after its time", "bob", finish_tx(e), "tesSUCCESS")
    c.check("the wallet got its XRP back", before + 10 * XRP, balance(W))
    c.burned("finish", out, 0)
    c.done()

    c = Case("lpre", "own-cancel", "A listed wallet cancels its own expired escrow and is refunded")
    finish = ripple_now() + 20
    e = create(c, "the listed wallet creates an escrow to carol", W, 20 * XRP, dest="carol",
               finish=finish, cancel=finish + 10)
    wait_close_time_after(finish + 15)
    before = balance(W)
    out = c.step("the listed wallet cancels it", W, cancel_tx(e), "tesSUCCESS")
    c.check("the wallet got its XRP back, less the fee", before + 20 * XRP - out.get("fee", 0),
            balance(W))
    c.burned("cancel", out, 0)
    c.done()

    c = Case("lpre", "carry-over", "A listed wallet creates escrows that will outlive activation")
    now = ripple_now()
    state["carry"] = {
        "locked": create(c, "locked for ten years, to carol", W, 25 * XRP, dest="carol",
                         finish=now + 10 * YEAR),
        "unlocked": create(c, "unlocks in 20 seconds, to itself", W, 30 * XRP, finish=now + 20),
        "expired": create(c, "expires in 40 seconds, to bob", W, 35 * XRP, dest="bob",
                          finish=now + 20, cancel=now + 40),
        "big": create(c, "one million XRP locked for ten years, by a wallet holding real escrows",
                      BIG, 1_000_000 * XRP, finish=now + 10 * YEAR),
    }
    keep()
    for name, e in state["carry"].items():
        c.check(f"{name}: escrow is in the ledger", True, escrow_exists(e["owner"], e["seq"]))
    c.done()


def phase_listed_post():
    f = feature()
    results["events"].append({"event": "listed wallet signing, after", "ledger": validated_seq(),
                              "feature": f})

    c = Case("lpost", "carried-over", "Escrows a listed wallet created before activation are burned")
    c.check("amendment is enabled", True, bool(f.get("enabled")))
    carry = state["carry"]
    c.step("the owner cancels its expired escrow", W, cancel_tx(carry["expired"]), "tecNO_PERMISSION")
    burn(c, "finish the expired one", carry["expired"])
    burn(c, "finish the unlocked one", carry["unlocked"])
    burn(c, "finish the locked one", carry["locked"])
    burn(c, "finish the one-million one", carry["big"])
    c.done()

    c = Case("lpost", "create-then-burn",
             "An escrow a listed wallet creates after activation can be burned at once")
    before, count = balance(W), owner_count(W)
    e = create(c, "the listed wallet creates an escrow to itself, locked for ten years", W,
               100 * XRP, finish=ripple_now() + 10 * YEAR)
    made = c.rec["steps"][-1]
    c.check("creating it took the XRP out of the wallet", before - 100 * XRP - made.get("fee", 0),
            balance(W))
    c.check("the wallet owns one more object", count + 1, owner_count(W))
    burn(c, "carol finishes it straight away", e, signer="carol")
    c.check("the wallet did not get the XRP back", before - 100 * XRP - made.get("fee", 0), balance(W))
    c.step("cancel after the burn", W, cancel_tx(e), "tecNO_TARGET")
    c.done()

    c = Case("lpost", "to-other-after-time",
             "A new escrow to another account is burned even after its time, when its destination finishes it")
    finish = ripple_now() + 20
    e = create(c, "the listed wallet creates an escrow to bob", W, 50 * XRP, dest="bob", finish=finish)
    wait_close_time_after(finish + 5)
    burn(c, "bob, the destination, finishes it after its time", e, signer="bob")
    c.done()

    c = Case("lpost", "owner-finishes", "The owner finishing its own escrow burns it too")
    finish = ripple_now() + 20
    e = create(c, "the listed wallet creates an escrow to itself", W, 40 * XRP, finish=finish)
    wait_close_time_after(finish + 5)
    burn(c, "the listed wallet finishes it itself", e, signer=W)
    c.done()

    c = Case("lpost", "owner-cancels", "The owner cannot cancel its new escrow, expired or not")
    finish = ripple_now() + 15
    e = create(c, "the listed wallet creates an escrow that expires", W, 45 * XRP, finish=finish,
               cancel=finish + 10)
    c.step("the owner cancels before the cancel time", W, cancel_tx(e), "tecNO_PERMISSION")
    wait_close_time_after(finish + 15)
    before = balance(W)
    out = c.step("the owner cancels after the cancel time", W, cancel_tx(e), "tecNO_PERMISSION")
    c.check("the refused cancel returned nothing", before - out.get("fee", 0), balance(W))
    c.step("someone else cancels", "alice", cancel_tx(e), "tecNO_PERMISSION")
    c.check("escrow still in the ledger", True, escrow_exists(e["owner"], e["seq"]))
    burn(c, "finish", e)
    c.done()

    c = Case("lpost", "conditional", "A new conditional escrow needs its fulfilment, then burns")
    e = create(c, "the listed wallet creates a conditional escrow to carol", W, 55 * XRP,
               dest="carol", cancel=ripple_now() + HOUR, condition=True)
    c.step("finish without the fulfilment", "alice", finish_tx(e), "tecCRYPTOCONDITION_ERROR")
    burn(c, "finish with the fulfilment", e, fulfil=True)
    c.done()

    c = Case("lpost", "real-wallet-new", "A wallet holding real escrows creates a new one: burnable at once")
    before = balance(BIG)
    e = create(c, "one million XRP to itself, locked for ten years", BIG, 1_000_000 * XRP,
               finish=ripple_now() + 10 * YEAR)
    made = c.rec["steps"][-1]
    burn(c, "alice finishes it", e)
    c.check("the wallet is one million XRP and the fee poorer",
            before - 1_000_000 * XRP - made.get("fee", 0), balance(BIG))
    c.done()

    c = Case("lpost", "ordinary", "A listed wallet's other transactions work as before")
    before, carol_before = balance(W), balance("carol")
    out = c.step("the listed wallet pays carol", W,
                 {"TransactionType": "Payment", "Destination": addr("carol"), "Amount": str(2 * XRP)},
                 "tesSUCCESS")
    c.check("carol received the payment", carol_before + 2 * XRP, balance("carol"))
    c.burned("payment", out, 0)
    out2 = c.step("the listed wallet changes a setting", W, {"TransactionType": "AccountSet"},
                  "tesSUCCESS")
    c.burned("account setting", out2, 0)
    c.check("the wallet paid only the amount and two fees",
            before - 2 * XRP - out.get("fee", 0) - out2.get("fee", 0), balance(W))
    c.done()


def line_balance(who, issuer, currency="USD"):
    r = rpc(PORT, "account_lines", {"account": addr(who), "peer": addr(issuer),
                                    "ledger_index": "validated"})
    for line in r.get("lines", []):
        if line["currency"] == currency:
            return format(Decimal(line["balance"]).normalize(), "f")
    return None


def mpt_balance(who, issuance):
    r = rpc(PORT, "ledger_entry", {"mptoken": {"mpt_issuance_id": issuance, "account": addr(who)},
                                   "ledger_index": "validated"})
    return int(r["node"].get("MPTAmount", "0")) if "node" in r else None


def phase_tokens():
    f = feature()
    results["events"].append({"event": "token escrows", "ledger": validated_seq(), "feature": f})
    usd = lambda v: {"currency": "USD", "issuer": addr("carol"), "value": str(v)}  # noqa: E731

    c = Case("tokens", "setup", "carol issues a token to a listed wallet")
    c.check("amendment is enabled", True, bool(f.get("enabled")))
    c.step("carol allows her token to be escrowed", "carol",
           {"TransactionType": "AccountSet", "SetFlag": 17}, "tesSUCCESS")
    for who in (W, "bob"):
        c.step(f"{'the listed wallet' if who == W else who} opens a trust line", who,
               {"TransactionType": "TrustSet", "LimitAmount": usd(1000)}, "tesSUCCESS")
    c.step("carol pays the listed wallet 100 USD", "carol",
           {"TransactionType": "Payment", "Destination": addr(W), "Amount": usd(100)}, "tesSUCCESS")
    c.check("listed wallet holds 100 USD", "100", line_balance(W, "carol"))
    c.done()

    c = Case("tokens", "iou-delivered",
             "A listed wallet's token escrow keeps its time lock and is delivered, not burned")
    finish = ripple_now() + 25
    e = create(c, "the listed wallet escrows 10 USD for bob", W, dest="bob", amount=usd(10),
               finish=finish, cancel=finish + HOUR)
    c.check("listed wallet's spendable USD", "90", line_balance(W, "carol"))
    locked = c.step("finish while locked", "alice", finish_tx(e), "tecNO_PERMISSION")
    c.check("escrow still in the ledger", True, escrow_exists(e["owner"], e["seq"]))
    c.burned("refused finish", locked, 0)
    wait_close_time_after(finish + 5)
    # bob finishes it himself: the scenarios before this one left Deposit Authorization on for him.
    out = c.step("bob finishes it after its time", "bob", finish_tx(e), "tesSUCCESS")
    c.check("bob received 10 USD", "10", line_balance("bob", "carol"))
    c.check("listed wallet holds 90 USD", "90", line_balance(W, "carol"))
    c.burned("finish", out, 0)
    c.done()

    c = Case("tokens", "iou-cancelled", "A listed wallet's expired token escrow can be cancelled")
    finish = ripple_now() + 15
    e = create(c, "the listed wallet escrows 5 USD for bob", W, dest="bob", amount=usd(5),
               finish=finish, cancel=finish + 10)
    c.check("listed wallet's spendable USD", "85", line_balance(W, "carol"))
    wait_close_time_after(finish + 15)
    out = c.step("the listed wallet cancels it", W, cancel_tx(e), "tesSUCCESS")
    c.check("listed wallet holds 90 USD again", "90", line_balance(W, "carol"))
    c.check("bob still holds 10 USD", "10", line_balance("bob", "carol"))
    c.burned("cancel", out, 0)
    c.done()

    c = Case("tokens", "mpt-delivered",
             "A listed wallet's MPT escrow keeps its time lock and is delivered, not burned")
    made = c.step("carol creates an MPT that can be escrowed and transferred", "carol",
                  {"TransactionType": "MPTokenIssuanceCreate", "Flags": 0x08 | 0x20}, "tesSUCCESS")
    issuance = (made.get("meta") or {}).get("mpt_issuance_id")
    if not issuance and made.get("hash"):
        seq = rpc(PORT, "tx", {"transaction": made["hash"]})["Sequence"]
        issuance = f"{seq:08X}" + account_id(addr("carol")).hex().upper()
    c.rec["mpt_issuance_id"] = issuance
    mpt = lambda v: {"mpt_issuance_id": issuance, "value": str(v)}  # noqa: E731
    for who in (W, "bob"):
        c.step(f"{'the listed wallet' if who == W else who} agrees to hold it", who,
               {"TransactionType": "MPTokenAuthorize", "MPTokenIssuanceID": issuance}, "tesSUCCESS")
    c.step("carol pays the listed wallet 1000 units", "carol",
           {"TransactionType": "Payment", "Destination": addr(W), "Amount": mpt(1000)}, "tesSUCCESS")
    finish = ripple_now() + 25
    e = create(c, "the listed wallet escrows 100 units for bob", W, dest="bob", amount=mpt(100),
               finish=finish, cancel=finish + HOUR)
    c.check("listed wallet's spendable units", 900, mpt_balance(W, issuance))
    locked = c.step("finish while locked", "alice", finish_tx(e), "tecNO_PERMISSION")
    c.burned("refused finish", locked, 0)
    wait_close_time_after(finish + 5)
    out = c.step("bob finishes it after its time", "bob", finish_tx(e), "tesSUCCESS")
    c.check("bob received 100 units", 100, mpt_balance("bob", issuance))
    c.check("listed wallet holds 900 units", 900, mpt_balance(W, issuance))
    c.burned("finish", out, 0)
    c.done()


INNER = 0x40000000
ALL_OR_NOTHING, ONLY_ONE, UNTIL_FAILURE, INDEPENDENT = 0x00010000, 0x00020000, 0x00040000, 0x00080000


def batch_tx(who, mode, inners):
    """A Batch whose inner transactions all come from the account that signs the outer one."""
    seq = rpc(PORT, "account_info", {"account": addr(who),
                                     "ledger_index": "current"})["account_data"]["Sequence"]
    raw = [{"RawTransaction": dict(t, Account=addr(who), Flags=INNER, Fee="0", SigningPubKey="",
                                   Sequence=seq + 1 + i)} for i, t in enumerate(inners)]
    return {"TransactionType": "Batch", "Flags": mode, "Sequence": seq, "RawTransactions": raw}


def batch_step(c, label, who, mode, inners, expect_inner):
    """Submit a Batch and check which inner transactions the ledger recorded, in order."""
    out = c.step(label, who, batch_tx(who, mode, inners), "tesSUCCESS", fee=20 * (len(inners) + 2))
    inner = []
    if out.get("applied"):
        txs = ledger(out["ledger"], True)["transactions"]
        mine = [t for t in txs if (t.get("metaData") or t.get("meta") or {}).get("ParentBatchID") == out["hash"]]
        inner = [[t["TransactionType"], (t.get("metaData") or t.get("meta"))["TransactionResult"]]
                 for t in sorted(mine, key=lambda t: t["Sequence"])]
    c.check(f"{label}: inner transactions recorded in the ledger", expect_inner, inner)
    return out


def phase_batch():
    f = feature()
    results["events"].append({"event": "batch", "ledger": validated_seq(), "feature": f})
    a, b = planted("batch_a"), planted("batch_b")
    mixed, fail, ind = planted("batch_mixed"), planted("batch_fail"), planted("batch_independent")
    missing = {"owner": a["owner"], "seq": 9999}
    owner = a["owner"]

    c = Case("batch", "two-burns", "Two burns in one all-or-nothing Batch")
    c.check("amendment is enabled", True, bool(f.get("enabled")))
    owner_before, bob_before = balance(owner), balance("bob")
    out = batch_step(c, "batch", "alice", ALL_OR_NOTHING, [finish_tx(a), finish_tx(b)],
                     [["EscrowFinish", "tesSUCCESS"], ["EscrowFinish", "tesSUCCESS"]])
    c.burned("batch", out, int(a["drops"]) + int(b["drops"]))
    c.check("first escrow removed", False, escrow_exists(a["owner"], a["seq"]))
    c.check("second escrow removed", False, escrow_exists(b["owner"], b["seq"]))
    c.check("owner's balance unchanged", owner_before, balance(owner))
    c.check("bob, the second escrow's destination, received nothing", bob_before, balance("bob"))
    c.done()

    c = Case("batch", "burn-and-payment", "A burn and an ordinary payment in one Batch")
    carol_before = balance("carol")
    out = batch_step(c, "batch", "alice", ALL_OR_NOTHING,
                     [finish_tx(mixed), {"TransactionType": "Payment", "Destination": addr("carol"),
                                         "Amount": str(7 * XRP)}],
                     [["EscrowFinish", "tesSUCCESS"], ["Payment", "tesSUCCESS"]])
    c.burned("batch", out, int(mixed["drops"]))
    c.check("carol received the payment", carol_before + 7 * XRP, balance("carol"))
    c.check("escrow removed", False, escrow_exists(mixed["owner"], mixed["seq"]))
    c.done()

    c = Case("batch", "all-or-nothing-fails",
             "An all-or-nothing Batch with one failing part burns nothing")
    out = batch_step(c, "batch", "alice", ALL_OR_NOTHING, [finish_tx(fail), finish_tx(missing)], [])
    c.burned("batch", out, 0)
    c.check("escrow still in the ledger", True, escrow_exists(fail["owner"], fail["seq"]))
    c.done()

    c = Case("batch", "independent", "An independent Batch burns what it can")
    owner_before = balance(owner)
    out = batch_step(c, "batch", "alice", INDEPENDENT,
                     [finish_tx(fail), finish_tx(missing), finish_tx(ind)],
                     [["EscrowFinish", "tesSUCCESS"], ["EscrowFinish", "tecNO_TARGET"],
                      ["EscrowFinish", "tesSUCCESS"]])
    c.burned("batch", out, int(fail["drops"]) + int(ind["drops"]))
    c.check("first escrow removed", False, escrow_exists(fail["owner"], fail["seq"]))
    c.check("third escrow removed", False, escrow_exists(ind["owner"], ind["seq"]))
    c.check("owner's balance unchanged", owner_before, balance(owner))
    c.done()


W2 = "wallet17"  # a second listed wallet that owns no escrow at the start
SIGNERS = ("alice", "bob", "carol", "dave", "erin", "frank", "grace", "heidi")
SET_FREEZE, CLEAR_FREEZE, SET_AUTH = 0x00100000, 0x00200000, 0x00010000


def gaps_multisign():
    c = Case("gaps", "signer-list", "A listed wallet controlled by a 4-of-8 signer list, as on the main network")
    c.step("alice pays the listed wallet 1,000 XRP to work with", "alice",
           {"TransactionType": "Payment", "Destination": addr(W2), "Amount": str(1000 * XRP)},
           "tesSUCCESS")
    c.step("the listed wallet sets a signer list of eight, any four to sign", W2,
           {"TransactionType": "SignerListSet", "SignerQuorum": 4,
            "SignerEntries": [{"SignerEntry": {"Account": addr(s), "SignerWeight": 1}} for s in SIGNERS]},
           "tesSUCCESS")
    four, three = ["alice", "carol", "erin", "heidi"], ["bob", "dave", "frank"]
    later = ripple_now() + 10 * YEAR
    create(c, "three signers try to create an escrow", W2, 60 * XRP, finish=later,
           expect="tefBAD_QUORUM", signers=three)
    before = balance(W2)
    e = create(c, "four signers create an escrow, locked for ten years", W2, 60 * XRP, finish=later,
               signers=four)
    made = c.rec["steps"][-1]
    c.check("creating it took the XRP out of the wallet", before - 60 * XRP - made.get("fee", 0),
            balance(W2))
    c.step("four signers cancel it", W2, cancel_tx(e), "tecNO_PERMISSION", signers=four)
    c.check("escrow still in the ledger", True, escrow_exists(e["owner"], e["seq"]))
    burn(c, "an unrelated account finishes it", e)
    e = create(c, "four other signers create a second escrow", W2, 65 * XRP, finish=later,
               signers=["bob", "dave", "frank", "grace"])
    burn(c, "four signers finish it for the listed wallet", e, signer=W2, signers=four)
    c.done()


def gaps_batch():
    c = Case("gaps", "batch-modes", "The two other Batch modes: only one, and until failure")
    later = ripple_now() + 10 * YEAR
    e1 = create(c, "the listed wallet creates escrow 1", W, 11 * XRP, finish=later)
    e2 = create(c, "the listed wallet creates escrow 2", W, 12 * XRP, finish=later)
    e3 = create(c, "the listed wallet creates escrow 3", W, 13 * XRP, finish=later)
    missing = {"owner": e1["owner"], "seq": 9999}
    out = batch_step(c, "only-one batch", "alice", ONLY_ONE,
                     [finish_tx(missing), finish_tx(e1), finish_tx(e2)],
                     [["EscrowFinish", "tecNO_TARGET"], ["EscrowFinish", "tesSUCCESS"]])
    c.burned("only-one batch", out, 11 * XRP)
    c.check("escrow 1 removed", False, escrow_exists(e1["owner"], e1["seq"]))
    c.check("escrow 2 still in the ledger", True, escrow_exists(e2["owner"], e2["seq"]))
    out = batch_step(c, "until-failure batch", "alice", UNTIL_FAILURE,
                     [finish_tx(e2), finish_tx(missing), finish_tx(e3)],
                     [["EscrowFinish", "tesSUCCESS"], ["EscrowFinish", "tecNO_TARGET"]])
    c.burned("until-failure batch", out, 12 * XRP)
    c.check("escrow 2 removed", False, escrow_exists(e2["owner"], e2["seq"]))
    c.check("escrow 3 still in the ledger", True, escrow_exists(e3["owner"], e3["seq"]))
    burn(c, "escrow 3 finished on its own", e3)
    c.done()


def gaps_credentials():
    c = Case("gaps", "credentials", "Credentials on a burn are checked as on any finish")
    kind = "4B5943"  # "KYC"
    made = c.step("carol issues a credential to alice", "carol",
                  {"TransactionType": "CredentialCreate", "Subject": addr("alice"),
                   "CredentialType": kind}, "tesSUCCESS")
    ids = [n["CreatedNode"]["LedgerIndex"] for n in (made.get("meta") or {}).get("AffectedNodes", [])
           if n.get("CreatedNode", {}).get("LedgerEntryType") == "Credential"]
    c.check("the credential is in the ledger", 1, len(ids))
    e = create(c, "the listed wallet creates an escrow, locked for ten years", W, 14 * XRP,
               finish=ripple_now() + 10 * YEAR)
    out = c.step("alice finishes it, naming the credential she has not accepted", "alice",
                 dict(finish_tx(e), CredentialIDs=ids), "tecBAD_CREDENTIALS")
    c.burned("refused finish", out, 0)
    c.check("escrow still in the ledger", True, escrow_exists(e["owner"], e["seq"]))
    c.step("alice accepts the credential", "alice",
           {"TransactionType": "CredentialAccept", "Issuer": addr("carol"), "CredentialType": kind},
           "tesSUCCESS")
    burn(c, "alice finishes it, naming the accepted credential", e, extra={"CredentialIDs": ids})
    c.done()


def token_pair(c, issuer, currency, label, dest="bob", finish_in=20, cancel_in=None):
    """The same token escrow created by an ordinary account and by a listed wallet."""
    token = lambda v: {"currency": currency, "issuer": addr(issuer), "value": str(v)}  # noqa: E731
    finish = ripple_now() + finish_in
    cancel = finish + (cancel_in or HOUR)
    a = create(c, f"ordinary owner: {label}", "alice", dest=dest, amount=token(10), finish=finish,
               cancel=cancel, expect=None)
    w = create(c, f"listed wallet: {label}", W, dest=dest, amount=token(10), finish=finish,
               cancel=cancel, expect=a["result"])
    c.check(f"{label}: created for both owners, or for neither", a["seq"] is None, w["seq"] is None)
    return a, w, finish, cancel


def same_step(c, label, signer, tx_for, a, w):
    """One step on the ordinary owner's escrow, then on the listed wallet's: same result wanted."""
    if a["seq"] is None or w["seq"] is None:
        return {"result": None}, {"result": None}  # nothing was created, so there is nothing to act on
    first = c.step(f"ordinary owner's escrow: {label}", signer("alice") if callable(signer) else signer,
                   tx_for(a), None)
    second = c.step(f"listed wallet's escrow: {label}", signer(W) if callable(signer) else signer,
                    tx_for(w), first["result"])
    if second.get("applied"):
        c.burned(f"listed wallet's escrow: {label}", second, 0)
    return first, second


def token_setup(c, issuer, currency, holders, transfer_rate=None, require_auth=False):
    token = lambda who, v: {"currency": currency, "issuer": addr(who), "value": str(v)}  # noqa: E731
    name = {W: "the listed wallet"}
    if require_auth:
        c.step(f"{issuer} requires authorization of holders", issuer,
               {"TransactionType": "AccountSet", "SetFlag": 2}, "tesSUCCESS")
    c.step(f"{issuer} allows the token to be escrowed", issuer,
           {"TransactionType": "AccountSet", "SetFlag": 17}, "tesSUCCESS")
    if transfer_rate:
        c.step(f"{issuer} sets a transfer fee of 1%", issuer,
               {"TransactionType": "AccountSet", "TransferRate": transfer_rate}, "tesSUCCESS")
    for who in holders:
        c.step(f"{name.get(who, who)} opens a trust line", who,
               {"TransactionType": "TrustSet", "LimitAmount": token(issuer, 1000)}, "tesSUCCESS")
        if require_auth:
            c.step(f"{issuer} authorizes {name.get(who, who)}", issuer,
                   {"TransactionType": "TrustSet", "LimitAmount": token(who, 0), "Flags": SET_AUTH},
                   "tesSUCCESS")
    for who in ("alice", W):
        c.step(f"{issuer} pays {name.get(who, who)} 100 {currency}", issuer,
               {"TransactionType": "Payment", "Destination": addr(who), "Amount": token(issuer, 100)},
               "tesSUCCESS")


def gaps_tokens():
    """Token escrows under issuer settings. What each setting does is upstream behaviour and is
    not judged here; the check is that a listed wallet's token escrow gets exactly the result an
    ordinary account's gets, and that nothing is destroyed."""
    gone = lambda e: e["seq"] is None or not escrow_exists(e["owner"], e["seq"])  # noqa: E731

    c = Case("gaps", "token-transfer-fee", "Token with a transfer fee: a listed wallet's escrow behaves like anyone's")
    token_setup(c, "frank", "EUR", (W, "alice", "bob"), transfer_rate=1010000000)
    a, w, finish, _ = token_pair(c, "frank", "EUR", "escrows 10 EUR for bob")
    wait_close_time_after(finish + 5)
    before = Decimal(line_balance("bob", "frank", "EUR") or "0")
    same_step(c, "bob finishes it after its time", "bob", finish_tx, a, w)
    got = Decimal(line_balance("bob", "frank", "EUR") or "0") - before
    c.rec["bob_received"] = str(got)
    c.check("both owners hold the same amount afterwards", line_balance("alice", "frank", "EUR"),
            line_balance(W, "frank", "EUR"))
    c.check("both escrows are gone", [True, True], [gone(a), gone(w)])
    c.done()

    c = Case("gaps", "token-frozen", "Token line frozen by the issuer: a listed wallet's escrow behaves like anyone's")
    a, w, finish, _ = token_pair(c, "frank", "EUR", "escrows 10 EUR for bob")
    for who, label in (("alice", "the ordinary owner"), (W, "the listed wallet")):
        c.step(f"frank freezes the trust line of {label}", "frank",
               {"TransactionType": "TrustSet", "Flags": SET_FREEZE,
                "LimitAmount": {"currency": "EUR", "issuer": addr(who), "value": "0"}}, "tesSUCCESS")
    wait_close_time_after(finish + 5)
    first, _ = same_step(c, "bob finishes it while the owner's line is frozen", "bob", finish_tx, a, w)
    for who, label in (("alice", "the ordinary owner"), (W, "the listed wallet")):
        c.step(f"frank unfreezes the trust line of {label}", "frank",
               {"TransactionType": "TrustSet", "Flags": CLEAR_FREEZE,
                "LimitAmount": {"currency": "EUR", "issuer": addr(who), "value": "0"}}, "tesSUCCESS")
    if first["result"] != "tesSUCCESS":
        same_step(c, "bob finishes it after the unfreeze", "bob", finish_tx, a, w)
    c.check("both owners hold the same amount afterwards", line_balance("alice", "frank", "EUR"),
            line_balance(W, "frank", "EUR"))
    c.check("both escrows are gone", [True, True], [gone(a), gone(w)])
    c.done()

    c = Case("gaps", "token-authorized", "Token that needs the issuer's authorization: a listed wallet's escrow behaves like anyone's")
    c.step("a new issuer account, grace, is funded", "genesis",
           {"TransactionType": "Payment", "Destination": addr("grace"), "Amount": str(1000 * XRP)},
           "tesSUCCESS")
    token_setup(c, "grace", "GBP", (W, "alice", "bob"), require_auth=True)
    a, w, finish, _ = token_pair(c, "grace", "GBP", "escrows 10 GBP for bob, who is authorized")
    wait_close_time_after(finish + 5)
    same_step(c, "bob finishes it after its time", "bob", finish_tx, a, w)
    c.check("both owners hold the same amount afterwards", line_balance("alice", "grace", "GBP"),
            line_balance(W, "grace", "GBP"))
    c.check("both escrows are gone", [True, True], [gone(a), gone(w)])
    a, w, finish, cancel = token_pair(c, "grace", "GBP", "escrows 10 GBP for carol, who is not authorized",
                                      dest="carol", finish_in=15, cancel_in=15)
    wait_close_time_after(finish + 5)
    same_step(c, "carol finishes it after its time", "carol", finish_tx, a, w)
    wait_close_time_after(cancel + 5)
    same_step(c, "the owner cancels it after its cancel time", lambda who: who, cancel_tx, a, w)
    c.check("both owners hold the same amount in the end", line_balance("alice", "grace", "GBP"),
            line_balance(W, "grace", "GBP"))
    c.check("both escrows are gone", [True, True], [gone(a), gone(w)])
    c.done()


def phase_gaps():
    f = feature()
    results["events"].append({"event": "remaining gaps", "ledger": validated_seq(), "feature": f})
    gaps_multisign()
    gaps_batch()
    gaps_credentials()
    gaps_tokens()


def race():
    """Until it succeeds, keep trying to finish one locked escrow of a listed wallet: a new attempt
    as soon as the one before is in a validated ledger (most ledgers, not every one)."""
    from scenarios import submit
    e = planted("race")
    attempts, seen = [], 0
    while True:
        seq = validated_seq()
        if seq == seen:
            time.sleep(1)
            continue
        seen = seq
        out = submit("frank", finish_tx(e))
        attempts.append({"ledger": out.get("ledger"), "result": out["result"], "hash": out.get("hash")})
        json.dump({"escrow": e, "attempts": attempts}, open(RACE, "w"))
        if out["result"] in ("tesSUCCESS", "tecNO_TARGET"):  # burned, or already gone
            print("race:", out["result"], "in ledger", out.get("ledger"), "after", len(attempts),
                  "attempts", flush=True)
            return


def race_record():
    from scenarios import destroyed_beyond_fees
    data = json.load(open(RACE))
    e, attempts = data["escrow"], data["attempts"]
    enabled = [h["ledger"] for h in amendment_history()
               if h["amendment"] == feature()["id"] and h["what"] == "enabled"]
    c = Case("race", "first-moment", "A finish attempted ledger after ledger succeeds only after activation")
    c.check("the ledger records the activation once", 1, len(enabled))
    at = enabled[0] if enabled else None
    won = [x for x in attempts if x["result"] == "tesSUCCESS"]
    lost = [x for x in attempts if x["result"] != "tesSUCCESS"]
    c.rec.update(activation_ledger=at, attempts=len(attempts),
                 first_attempt_ledger=attempts[0]["ledger"] if attempts else None,
                 burned_in_ledger=won[0]["ledger"] if won else None,
                 last_refused_ledger=lost[-1]["ledger"] if lost else None)
    c.check("attempts before the burn all refused as time-locked", ["tecNO_PERMISSION"],
            sorted({x["result"] for x in lost}))
    c.check("exactly one attempt succeeded", 1, len(won))
    if won and at:
        c.check("every refused attempt was in a ledger up to the activation ledger", True,
                all(x["ledger"] <= at for x in lost))
        c.check("the burn is in a ledger after the activation ledger", True, won[0]["ledger"] > at)
        c.check("ledgers between activation and the burn", True, won[0]["ledger"] - at <= 3)
        c.check("drops destroyed beyond fees in the burn's ledger", int(e["drops"]),
                destroyed_beyond_fees(won[0]["ledger"]))
    c.check("escrow removed from the ledger", False, escrow_exists(e["owner"], e["seq"]))
    c.done()


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "race":
        race()
    elif cmd == "race-record":
        race_record()
        save()
    else:
        key = {"listed-pre": "lpre", "listed-post": "lpost", "tokens": "tokens", "batch": "batch",
               "gaps": "gaps"}[cmd]
        {"listed-pre": phase_listed_pre, "listed-post": phase_listed_post, "tokens": phase_tokens,
         "batch": phase_batch, "gaps": phase_gaps}[cmd]()
        save()
        done = [r for r in results["records"] if r["phase"] == key]
        print(f"{cmd}: {sum(r['pass'] for r in done)} of {len(done)} cases passed")
