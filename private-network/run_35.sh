#!/usr/bin/env bash
# The long demonstration: 35 validators (the size of the main network's default validator list)
# and a 4-hour majority period. Takes about five and a half hours.
#
# Usage: in_netns.sh bash run_35.sh <results-copy.json>     (in_netns.sh explains why)
# Run first, once:  VALIDATORS=35 MAJORITY="4 hours" LOGLEVEL=warning LEAN=1 net.sh bootstrap
#
# Votes: validators 1 to 33 end up voting yes, 34 and 35 vote no throughout.
# With 35 validators an amendment needs more than 28 yes votes (28 is exactly 80%).
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export NET="${NET:-$HOME/xrpburn/net35}"
S() { python3 "$HERE/scenarios.py" "$@"; }
V() { python3 "$HERE/vote.py" "$@" | head -2; }
note() { echo "=== $(date -u +%H:%M:%S) $*"; }
# A validator that stops when it should not ends the run: the results would not mean what they say.
need() { # <how many validators must be running>
  local up; up=$(pgrep -fc "$NET/v")
  [ "$up" -eq "$1" ] && return 0
  note "expected $1 validators running, found $up; stopping the run"
  for n in $(seq 1 35); do
    pgrep -f "$NET/v$n/xrpld.cfg" > /dev/null || { echo "--- validator $n is not running"; tail -n 2 "$NET/v$n/stdout.log" | cut -c1-600; }
  done
  kill "${TRAFFIC:-}" 2>/dev/null
  exit 4
}

rm -f "$NET/results.json"
bash "$HERE/net.sh" start || exit 1
S wait-ledger 202
"${XRPLD:-$HOME/xrpburn/rippled/.build/xrpld}" --version
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage
# Started directly, not through the shell function, so that $! is the Python process itself
# and the kill at the end of the run stops it.
python3 "$HERE/scenarios.py" traffic > "$NET/traffic.log" 2>&1 &
TRAFFIC=$!
trap 'kill $TRAFFIC 2>/dev/null' EXIT

note "28 of 35 vote yes: exactly 80%, which is not enough"
V accept 1-28
S event "validators 1 to 28 vote yes"
S pre
S wait-ledger 258; need 35
S event "vote count at ledger 257"
COUNT=28 VALIDATIONS=35 THRESHOLD=28 MAJORITY=no LAST=none \
  S vote-check 28-of-35 "28 of 35 validators voting yes (exactly 80%) is not a majority"

note "a 29th validator votes yes"
V accept 29
S event "validator 29 votes yes"
S wait-ledger 514; need 35
S event "vote count at ledger 513"
COUNT=29 VALIDATIONS=35 THRESHOLD=28 MAJORITY=yes LAST="got majority" \
  S vote-check 29-of-35 "29 of 35 validators voting yes is a majority"

note "the 29th validator withdraws its vote"
V reject 29
S event "validator 29 votes no again"
S wait-ledger 770; need 35
S event "vote count at ledger 769"
COUNT=28 VALIDATIONS=35 THRESHOLD=28 MAJORITY=no LAST="lost majority" \
  S vote-check lost "Dropping back to 28 of 35 loses the majority, and the waiting period is abandoned"

note "validators 29 to 33 vote yes"
V accept 29-33
S event "validators 29 to 33 vote yes"
S wait-ledger 1026; need 35
S event "vote count at ledger 1025"
COUNT=33 VALIDATIONS=35 THRESHOLD=28 MAJORITY=yes LAST="got majority" \
  S vote-check 33-of-35 "33 of 35 validators voting yes regains the majority; the 4-hour wait starts again"
S pending

# A server keeps a trusted validator's last vote for 24 hours after its last validation
# (TrustedVotes in AmendmentTable.cpp), so that an outage does not make an amendment flap.
# An offline validator therefore stays in the count, on whichever side it last voted.
note "a validator that votes no goes offline across a vote count, then returns with empty databases"
S wait-ledger 1100; need 35
bash "$HERE/net.sh" stop-one 34
DOWN=34 S event "validator 34 stopped"
S wait-ledger 1290; need 34
COUNT=33 VALIDATIONS=35 THRESHOLD=28 MAJORITY=yes LAST="got majority" \
  S vote-check one-offline "A no-voting validator offline: its last vote is kept, the count stays 33 of 35 and the majority stands"
bash "$HERE/net.sh" start-one 34 wipe; need 35
S node-check 34 wiped-before "A validator restarted with empty databases, before activation, catches up"

note "a validator that votes yes goes offline across a vote count, then returns with its databases"
S wait-ledger 1400; need 35
bash "$HERE/net.sh" stop-one 5
DOWN=5 S event "validator 5 stopped"
S wait-ledger 1546; need 34
COUNT=33 VALIDATIONS=35 THRESHOLD=28 MAJORITY=yes LAST="got majority" \
  S vote-check yes-voter-offline "A yes-voting validator offline: its last vote is kept, the count stays 33 of 35 and the majority stands"
bash "$HERE/net.sh" start-one 5; need 35
VETOED=false S node-check 5 kept-before "A validator restarted with its databases catches up and still votes yes"
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage

note "holding the majority for 4 hours"
S hold &
HOLD=$!
while kill -0 $HOLD 2>/dev/null; do
  sleep 300
  free_c=$(df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9)
  if [ "$free_c" -lt 1500 ]; then note "drive C: down to $free_c MB; stopping"; bash "$HERE/net.sh" stop; exit 3; fi
  need 35
done
need 35
S event "amendment enabled"
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage

note "every scenario after activation"
S post
S burnall
need 35

note "a validator restarted with empty databases after the burns"
bash "$HERE/net.sh" stop-one 10
sleep 20
bash "$HERE/net.sh" start-one 10 wipe
S node-check 10 wiped-after "A validator restarted with empty databases, after the burns, catches up"
S event "end"

python3 "$HERE/vote.py" show
bash "$HERE/net.sh" status; bash "$HERE/net.sh" usage
inv=0; ftl=0; err=0
for n in $(seq 1 35); do
  inv=$((inv + $(grep -c 'Invariant failed' "$NET/v$n/debug.log")))
  ftl=$((ftl + $(grep -c ':FTL ' "$NET/v$n/debug.log")))
  err=$((err + $(grep -c ':ERR ' "$NET/v$n/debug.log")))
done
echo "all 35 logs together: $inv invariant failures, $ftl fatal, $err errors"
grep -h ':ERR \|:FTL ' "$NET"/v*/debug.log | sed -E 's/^[^ ]+ [^ ]+ //' | cut -c1-110 | sort | uniq -c | sort -rn | head -8
python3 - "$NET/results.json" "$inv" "$ftl" "$err" <<'EOF'
import json, sys
r = json.load(open(sys.argv[1]))
r["logs"] = {"validators": 35, "invariant_failures": int(sys.argv[2]), "fatal": int(sys.argv[3]), "errors": int(sys.argv[4])}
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
