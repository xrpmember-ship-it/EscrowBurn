#!/usr/bin/env bash
# The whole demonstration, start to finish, on a fresh private network. Takes about 45 minutes,
# nearly all of it waiting for the two voting ledgers and the 15-minute majority period.
# Usage: run_all.sh <results-copy.json>      (run net.sh bootstrap once beforehand)
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NET="${NET:-$HOME/xrpburn/net}"
S() { python3 "$HERE/scenarios.py" "$@"; }

rm -f "$NET/results.json"
bash "$HERE/net.sh" start || exit 1
S wait-ledger 202
"${XRPLD:-$HOME/xrpburn/rippled/.build/xrpld}" --version
# Started directly, not through the shell function, so that $! is the Python process itself
# and the kill at the end of the run stops it.
python3 "$HERE/scenarios.py" traffic > "$NET/traffic.log" 2>&1 &
TRAFFIC=$!
trap 'kill $TRAFFIC 2>/dev/null' EXIT

# Two of three validators vote yes before the first vote count (validations of ledger 255, recorded in 257).
python3 "$HERE/vote.py" accept 1 2
S event "validators 1 and 2 vote yes"
S pre
S wait-ledger 258
S event "first vote count done (ledger 257) with two of three validators voting yes"
c=$(S state)
case "$c" in *"'count': 2"*) echo "two votes counted, no majority, as expected";; *) echo "UNEXPECTED vote count: $c";; esac

# The third validator joins; the next vote count (ledger 513) gives the amendment its majority.
python3 "$HERE/vote.py" accept 3
S event "validator 3 votes yes"
S wait-ledger 514
S event "second vote count done (ledger 513) with three of three validators voting yes"
S pending

# The majority must hold for 15 minutes before a voting ledger enables the amendment.
S wait-enabled
S event "amendment enabled"
S post
S burnall
S event "end"

python3 "$HERE/vote.py" show
bash "$HERE/net.sh" status
for n in 1 2 3; do
  echo "v$n log: $(grep -c 'Invariant failed' "$NET/v$n/debug.log") invariant failures, $(grep -c ':FTL ' "$NET/v$n/debug.log") fatal, $(grep -c ':ERR ' "$NET/v$n/debug.log") errors"
done
python3 - "$NET/results.json" <<'EOF'
import json, sys
r = json.load(open(sys.argv[1]))
ok = sum(1 for x in r["records"] if x["pass"])
print(f"cases passed: {ok} of {len(r['records'])}")
for x in r["records"]:
    if not x["pass"]:
        print("FAILED:", x["id"])
EOF
cp "$NET/results.json" "$1"
kill $TRAFFIC 2>/dev/null
bash "$HERE/net.sh" stop
