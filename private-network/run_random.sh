#!/usr/bin/env bash
# Randomized test (see random_test.py). For every seed, three or more runs on a standalone server:
#   1. the build with the amendment, amendment enabled     (checked against the model)
#   2. the build with the amendment, amendment not enabled (checked against the model)
#   3. each build without the amendment, same ledger and same transactions as run 2
# Runs 2 and 3 must give the same result for every transaction and the same final ledger state.
#
# Usage: NEW=<xrpld with the amendment> OLD="<xrpld without it> [<another>...]" run_random.sh <first seed> <last seed> <transactions per run> <results.json>
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NEW="${NEW:-$HOME/xrpburn/xrpld-stock}"
OLD="${OLD:-$HOME/xrpburn/xrpld-base}"
D="${RANDOM_DIR:-$HOME/xrpburn/random}"
PORT=5190
FIRST="$1"; LAST="$2"; COUNT="$3"; OUT="$4"
R() { python3 "$HERE/random_test.py" "$@"; }
mkdir -p "$D/results"; rm -f "$D/results"/*.json
echo "with the amendment:    $("$NEW" --version | head -1)"
for old in $OLD; do echo "without the amendment: $("$old" --version | head -1)"; done

# The state of a fresh ledger and the test accounts' keys, from a throwaway server.
bash "$HERE/standalone.sh" fresh "$D/boot" "$NEW" $PORT || exit 1
python3 "$HERE/bootstrap.py" $PORT "$D/bootstrap.json" 0 > /dev/null || exit 1
bash "$HERE/standalone.sh" stop $PORT

one() { # <seed> <mode> <build> <tag>
  bash "$HERE/standalone.sh" start "$D/server" "$3" "$D/ledger-$2.json" $PORT || return 1
  R run "$D/plan-$2.json" "$D/bootstrap.json" $PORT "$COUNT" "$D/results/seed$1-$4.json"
  bash "$HERE/standalone.sh" stop $PORT
  echo "   log: $(grep -c 'Invariant failed' "$D/server/debug.log") invariant failures, $(grep -c ':FTL ' "$D/server/debug.log") fatal, $(grep -c ':ERR ' "$D/server/debug.log") errors"
  grep -h 'Invariant failed\|:FTL ' "$D/server/debug.log" | head -3 | cut -c1-300
  cat "$D/server/debug.log" >> "$D/all-debug.log"
}
: > "$D/all-debug.log"
for seed in $(seq "$FIRST" "$LAST"); do
  for mode in burn plain; do
    R make "$seed" "$mode" "$D/bootstrap.json" "$HERE/mainnet-escrows.json" "$HERE/mainnet-amendments.json" \
      "$D/ledger-$mode.json" "$D/plan-$mode.json" || exit 1
  done
  one "$seed" burn "$NEW" burn-new
  one "$seed" plain "$NEW" plain-new
  i=0
  for old in $OLD; do i=$((i + 1)); one "$seed" plain "$old" "plain-old$i"; done
done
R summary "$OUT" "$D/results"/*.json
echo "all server logs together: $(grep -c 'Invariant failed' "$D/all-debug.log") invariant failures, $(grep -c ':FTL ' "$D/all-debug.log") fatal, $(grep -c ':ERR ' "$D/all-debug.log") errors"
