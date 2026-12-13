#!/usr/bin/env bash
# The randomized test (see random_test.py) on a network of validators instead of one standalone
# server, so that random transactions also go through consensus.
#
#   burn   the amendment is enabled from the first ledger; every validator runs the build with it
#   plain  the amendment is not enabled. The validators may run different builds (BUILDS): if any
#          build computed a different result for any transaction, the validators would disagree.
#
# Usage: [BUILDS="<xrpld> <xrpld> ..."] in_netns.sh bash run_random_net.sh <burn|plain> <seed> <seconds> <results.json>
# Run first, once:  VALIDATORS=<n> LOGLEVEL=warning net.sh bootstrap     (with the same NET and XRPLD)
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export NET="${NET:-$HOME/xrpburn/netrandom}"
XRPLD="${XRPLD:-$HOME/xrpburn/xrpld-stock}"
MODE="$1"; SEED="$2"; SECONDS_TO_RUN="$3"; OUT="$4"
N=$(cat "$NET/count")
read -r -a BUILD_LIST <<< "${BUILDS:-$XRPLD}"
note() { echo "=== $(date -u +%H:%M:%S) $*"; }
info() { curl -s -m 5 -d '{"method":"server_info"}' "http://127.0.0.1:$((5100 + $1))/"; }

for n in $(seq 1 "$N"); do
  echo "${BUILD_LIST[$(( (n - 1) % ${#BUILD_LIST[@]} ))]}" > "$NET/v$n/binary"
  echo "validator $n: $("$(cat "$NET/v$n/binary")" --version | head -1)"
done
python3 "$HERE/random_test.py" make "$SEED" "$MODE" "$NET/bootstrap.json" "$HERE/mainnet-escrows.json" \
  "$HERE/mainnet-amendments.json" "$NET/ledger.json" "$NET/plan.json" || exit 1
LEDGER_READY=1 bash "$HERE/net.sh" start || exit 1
for _ in $(seq 1 120); do
  seq=$(info 1 | python3 -c "import json,sys;print(json.load(sys.stdin)['result']['info'].get('validated_ledger',{}).get('seq',0))" 2>/dev/null || echo 0)
  [ "${seq:-0}" -ge 203 ] && break
  sleep 2
done
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage

note "random transactions for $SECONDS_TO_RUN seconds"
python3 "$HERE/random_test.py" netrun "$NET/plan.json" "$NET/bootstrap.json" 5101 "$SECONDS_TO_RUN" "$NET/random-result.json"
note "done"
up=$(pgrep -fc "$NET/v")
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage

python3 - "$NET" "$N" "$up" "$OUT" <<'EOF'
import json, re, sys, urllib.request
net, n, up, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
def rpc(port, method, params=None):
    body = json.dumps({"method": method, "params": [params or {}]}).encode()
    with urllib.request.urlopen(urllib.request.Request(f"http://127.0.0.1:{port}/", data=body), timeout=20) as r:
        return json.loads(r.read())["result"]
r = json.load(open(f"{net}/random-result.json"))
index = int(r["final_ledger"])
servers, logs = {}, {}
for v in range(1, n + 1):
    try:
        info = rpc(5100 + v, "server_info")["info"]
        led = rpc(5100 + v, "ledger", {"ledger_index": index}).get("ledger", {})
        servers[f"v{v}"] = {"build": info.get("build_version"), "state": info.get("server_state"),
                            "ledger_hash": led.get("ledger_hash"), "account_hash": led.get("account_hash"),
                            "total_coins": led.get("total_coins")}
    except Exception as ex:
        servers[f"v{v}"] = {"state": "no answer", "detail": str(ex)[:80]}
    text = open(f"{net}/v{v}/debug.log", errors="replace").read()
    kinds = {}
    for l in text.splitlines():
        if ":ERR " in l or ":FTL " in l:
            k = re.sub(r"[0-9A-F]{16,}", "<id>", " ".join(l.split()[3:]))[:100]
            kinds[k] = kinds.get(k, 0) + 1
    logs[f"v{v}"] = {"invariant_failures": text.count("Invariant failed"), "fatal": text.count(":FTL "),
                     "errors": text.count(":ERR "), "error_kinds": kinds}
hashes = {s.get("ledger_hash") for s in servers.values()}
r["network"] = {"validators": n, "still_running": up, "servers": servers, "logs": logs,
                "all_agree_on_final_ledger": len(hashes) == 1 and None not in hashes,
                "builds": sorted({s.get("build") or "?" for s in servers.values()})}
r["pass"] = bool(r["pass"] and up == n and r["network"]["all_agree_on_final_ledger"]
                 and not any(l["invariant_failures"] or l["fatal"] for l in logs.values()))
json.dump(r, open(out, "w"), indent=1)
print(f"validators running: {up} of {n}; all agree on ledger {index}: {r['network']['all_agree_on_final_ledger']}; builds: {r['network']['builds']}")
print("logs:", {k: (v["invariant_failures"], v["fatal"], v["errors"]) for k, v in logs.items()})
for k, v in logs.items():
    for kind, count in list(v["error_kinds"].items())[:4]:
        print("  ", k, count, kind)
print("RESULT:", "PASS" if r["pass"] else "FAIL", "-", r["transactions"], "transactions,", len(r["mismatches"]), "mismatches,", len(r["audit_problems"]), "audit problems")
EOF
bash "$HERE/net.sh" stop
