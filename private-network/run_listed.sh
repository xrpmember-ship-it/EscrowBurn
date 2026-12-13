#!/usr/bin/env bash
# Every scenario again on a network that starts with the main network's amendments, plus the
# cases that need them or need a listed wallet's signature: escrows created, finished and
# cancelled by a listed wallet, token escrows, Batch transactions, and a finish attempted in
# ledger after ledger until activation. Five validators, 15-minute majority period, about an hour.
#
# Usage: in_netns.sh bash run_listed.sh <results-copy.json>
# Run first, once:  VALIDATORS=5 net.sh bootstrap     (with the same NET)
#
# A listed wallet can sign here only because the test ledger gives all 20 wallets a regular key
# of the test's own (LISTED_KEY in make_ledger.py). Nobody can do that on the main network.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export NET="${NET:-$HOME/xrpburn/netlisted}"
export RULES="$HERE/mainnet-amendments.json" LISTED_KEY=erin EXTRA=1
S() { python3 "$HERE/scenarios.py" "$@"; }
X() { python3 "$HERE/scenarios_extra.py" "$@"; }
V() { python3 "$HERE/vote.py" "$@" | head -2; }
note() { echo "=== $(date -u +%H:%M:%S) $*"; }
N=$(cat "$NET/count")
need() { # every validator must still be running
  local up; up=$(pgrep -fc "$NET/v")
  [ "$up" -eq "$N" ] && return 0
  note "expected $N validators running, found $up; stopping the run"
  kill "${TRAFFIC:-}" "${RACE:-}" 2>/dev/null
  exit 4
}

rm -f "$NET/results.json" "$NET/extra.json" "$NET/race.json"
bash "$HERE/net.sh" start || exit 1
S wait-ledger 202
"${XRPLD:-$HOME/xrpburn/rippled/.build/xrpld}" --version
python3 -c "import json;m=json.load(open('$NET/manifest.json'));print('rules:', m['rules']['enabled'], 'amendments enabled, as on main-network ledger', m['rules']['ledger_index'])"
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage
# Started directly, not through the shell function, so that $! is the Python process itself
# and the kill at the end of the run stops it.
python3 "$HERE/scenarios.py" traffic > "$NET/traffic.log" 2>&1 &
TRAFFIC=$!
trap 'kill $TRAFFIC ${RACE:-} 2>/dev/null' EXIT

note "4 of 5 vote yes: exactly 80%, which is not enough"
V accept 1-4
S event "validators 1 to 4 vote yes"
S pre
X listed-pre
S wait-ledger 258; need
S event "vote count at ledger 257"
COUNT=4 VALIDATIONS=5 THRESHOLD=4 MAJORITY=no LAST=none \
  S vote-check 4-of-5 "4 of 5 validators voting yes (exactly 80%) is not a majority"

note "the fifth validator votes yes"
V accept 5
S event "validator 5 votes yes"
S wait-ledger 514; need
S event "vote count at ledger 513"
COUNT=5 VALIDATIONS=5 THRESHOLD=4 MAJORITY=yes LAST="got majority" \
  S vote-check 5-of-5 "5 of 5 validators voting yes is a majority"
S pending

note "waiting for activation, trying to finish one locked escrow ledger after ledger"
# Started directly, not through the shell function, so that $! is the Python process itself
# and the kill at the end of the run stops it.
python3 "$HERE/scenarios_extra.py" race > "$NET/race.log" 2>&1 &
RACE=$!
S wait-enabled; need
S event "amendment enabled"
wait $RACE; cat "$NET/race.log"
X race-record

note "every scenario after activation"
S post
X listed-post
X tokens
X batch
X gaps
S burnall
need
S event "end"

python3 "$HERE/vote.py" show
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage
inv=0; ftl=0; err=0
for n in $(seq 1 "$N"); do
  inv=$((inv + $(grep -c 'Invariant failed' "$NET/v$n/debug.log")))
  ftl=$((ftl + $(grep -c ':FTL ' "$NET/v$n/debug.log")))
  err=$((err + $(grep -c ':ERR ' "$NET/v$n/debug.log")))
done
echo "all $N logs together: $inv invariant failures, $ftl fatal, $err errors"
grep -h ':ERR \|:FTL ' "$NET"/v*/debug.log | sed -E 's/^[^ ]+ [^ ]+ //' | cut -c1-110 | sort | uniq -c | sort -rn | head -8
python3 - "$NET/results.json" "$N" "$inv" "$ftl" "$err" "$NET/manifest.json" <<'EOF'
import json, sys
r = json.load(open(sys.argv[1]))
r["logs"] = {"validators": int(sys.argv[2]), "invariant_failures": int(sys.argv[3]), "fatal": int(sys.argv[4]), "errors": int(sys.argv[5])}
r["rules"] = json.load(open(sys.argv[6]))["rules"]
json.dump(r, open(sys.argv[1], "w"), indent=1)
ok = sum(1 for x in r["records"] if x["pass"])
print(f"cases passed: {ok} of {len(r['records'])}")
for x in r["records"]:
    if not x["pass"]:
        print("FAILED:", x["id"])
EOF
cp "$NET/results.json" "$1"
kill $TRAFFIC 2>/dev/null
bash "$HERE/net.sh" stop
