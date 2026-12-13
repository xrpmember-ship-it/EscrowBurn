"""Helpers shared by the private-network scripts: JSON-RPC calls and ledger index maths."""

import hashlib
import json
import time
import urllib.request

RIPPLE_EPOCH = 946684800
ALPHABET = "rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz"
ZERO256 = "0" * 64

# PREIMAGE-SHA-256 condition and fulfilment for an empty preimage, as used by the xrpld tests.
CONDITION = "A0258020E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855810100"
FULFILLMENT = "A0028000"


def ripple_now():
    return int(time.time()) - RIPPLE_EPOCH


def rpc(port, method, params=None, timeout=30):
    body = json.dumps({"method": method, "params": [params or {}]}).encode()
    req = urllib.request.Request(
        f"http://127.0.0.1:{port}/", data=body, headers={"Content-Type": "application/json"}
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read())["result"]


def validator_count(net):
    """How many validators the network in this folder has."""
    return int(open(f"{net}/count").read())


def account_id(address):
    """Decode a classic address to its 20-byte account ID, checking the checksum."""
    n = 0
    for ch in address:
        n = n * 58 + ALPHABET.index(ch)
    raw = n.to_bytes(25, "big")
    payload, check = raw[:21], raw[21:]
    if payload[0] != 0 or hashlib.sha256(hashlib.sha256(payload).digest()).digest()[:4] != check:
        raise ValueError(f"bad address {address}")
    return payload[1:]


def _index(space, *parts):
    data = b"\x00" + space.encode() + b"".join(parts)
    return hashlib.sha512(data).digest()[:32].hex().upper()


def account_index(address):
    return _index("a", account_id(address))


def owner_dir_index(address):
    return _index("O", account_id(address))


def escrow_index(owner, sequence):
    return _index("u", account_id(owner), sequence.to_bytes(4, "big"))
