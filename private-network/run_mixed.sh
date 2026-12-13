#!/usr/bin/env bash
# A network in which some servers run a build that does not contain the amendment: what a
# validator operator or an exchange sees if they do not upgrade. Ten validators plus one server
# that only follows the network, 15-minute majority period, main-network amendments. About an hour.
#
#   validators 1 to 8   build with the amendment, vote yes
#   validator 9         build without it at first; upgraded before the majority, then votes yes
#   validator 10        build without it; upgraded only after the amendment is enabled
#   server 11           not a validator; build without it; upgraded last, with empty databases
#
# Usage: NEW=<xrpld with the amendment> OLD=<xrpld without it> [OLD2=<another one, for server 11>] in_netns.sh bash run_mixed.sh <results-copy.json>
# Run first, once:  VALIDATORS=10 TRACKERS=1 LOGLEVEL=warning net.sh bootstrap     (with the same NET)
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export NET="${NET:-$HOME/xrpburn/netmixed}"
export RULES="$HERE/mainnet-amendments.json" LISTED_KEY=erin EXTRA=1
NEW="${NEW:-$HOME/xrpburn/xrpld-stock}"
OLD_BUILD="${OLD:-$HOME/xrpburn/xrpld-base}"
OLD_BUILD2="${OLD2:-$OLD_BUILD}"
unset OLD OLD2
export XRPLD="$NEW"
S() { python3 "$HERE/scenarios.py" "$@"; }
X() { python3 "$HERE/scenarios_extra.py" "$@"; }
M() { python3 "$HERE/scenarios_mixed.py" "$@"; }
note() { echo "=== $(date -u +%H:%M:%S) $*"; }
need() { # <how many servers must be running>
  local up; up=$(pgrep -fc "$NET/v")
  [ "$up" -eq "$1" ] && return 0
  note "expected $1 servers running, found $up; stopping the run"
  for n in $(seq 1 11); do
    pgrep -f "$NET/v$n/xrpld.cfg" > /dev/null || { echo "--- server $n is not running"; tail -n 2 "$NET/v$n/stdout.log" | cut -c1-600; }
  done
  kill "${TRAFFIC:-}" "${RACE:-}" 2>/dev/null
  exit 4
}
upgrade() { # <n> [wipe]: stop a server and start it again on the build with the amendment
  bash "$HERE/net.sh" stop-one "$1"
  echo "$NEW" > "$NET/v$1/binary"
  bash "$HERE/net.sh" start-one "$1" ${2:-}
}

echo "with the amendment:    $("$NEW" --version)"
echo "without the amendment: $("$OLD_BUILD" --version)"
[ "$OLD_BUILD2" = "$OLD_BUILD" ] || echo "without the amendment, server 11: $("$OLD_BUILD2" --version)"
rm -f "$NET/results.json" "$NET/extra.json" "$NET/race.json"
for n in 9 10; do echo "$OLD_BUILD" > "$NET/v$n/binary"; done
echo "$OLD_BUILD2" > "$NET/v11/binary"
for n in 1 2 3 4 5 6 7 8; do rm -f "$NET/v$n/binary"; done
bash "$HERE/net.sh" start || exit 1
S wait-ledger 202
bash "$HERE/net.sh" status --each; bash "$HERE/net.sh" usage
# Started directly, not through the shell function, so that $! is the Python process itself
# and the kill at the end of the run stops it.
python3 "$HERE/scenarios.py" traffic > "$NET/traffic.log" 2>&1 &
TRAFFIC=$!
trap 'kill $TRAFFIC ${RACE:-} 2>/dev/null' EXIT

note "8 of 10 validators vote yes; the other two do not know the amendment"
M vote yes 1-8
M event "validators 1 to 8 vote yes; validators 9 and 10 and server 11 run the build without the amendment"
S pre
OLD=9,10,11 M agree before-vote "Builds with and without the amendment agree on every ledger while it is not enabled"
S wait-ledger 258; need 11
M event "vote count at ledger 257"
COUNT=8 VALIDATIONS=10 THRESHOLD=8 MAJORITY=no LAST=none \
  S vote-check 8-of-10 "8 of 10 validators voting yes is not a majority; a validator without the amendment counts as a no"

note "validator 9 is upgraded and votes yes"
upgrade 9; need 11
M vote yes 9
S node-check 9 upgraded-before "A validator upgraded before the vote rejoins and votes yes"
M event "validator 9 upgraded, votes yes"
S wait-ledger 514; need 11
M event "vote count at ledger 513"
COUNT=9 VALIDATIONS=10 THRESHOLD=8 MAJORITY=yes LAST="got majority" \
  S vote-check 9-of-10 "9 of 10 validators voting yes is a majority"
S pending
OLD=10,11 M warned old-warned "Servers without the amendment warn their operators once it has a majority"
OLD=10,11 M agree during-majority "All servers still agree on every ledger while the majority is held"

note "waiting for activation, trying to finish one locked escrow ledger after ledger"
# Started directly, not through the shell function, so that $! is the Python process itself
# and the kill at the end of the run stops it.
python3 "$HERE/scenarios_extra.py" race > "$NET/race.log" 2>&1 &
RACE=$!
S wait-enabled; need 11
M event "amendment enabled"
wait $RACE; cat "$NET/race.log"
X race-record
OLD=10,11 M blocked old-blocked "Servers without the amendment stop taking part when it is enabled"
OLD=10,11 M progress network-continues "The network keeps validating with 9 of its 10 validators"

note "every scenario after activation, with validator 10 and server 11 blocked"
S post
X batch
OLD=10,11 SKIP=10,11 M agree after-burns "The nine upgraded validators agree on the ledger after the burns"
M event "burns done with two servers blocked"

note "validator 10 is upgraded with its databases, server 11 with empty ones"
upgrade 10; need 11
S node-check 10 upgraded-after "A blocked validator upgraded after activation catches up and validates again"
upgrade 11 wipe; need 11
S node-check 11 upgraded-after-wiped "A blocked non-validating server upgraded with empty databases catches up"
M event "all servers upgraded"
S burnall
M agree final "All eleven servers agree on the final ledger"
M event "end"

bash "$HERE/net.sh" status --each; bash "$HERE/net.sh" usage
python3 - "$NET" "$NET/results.json" <<'EOF'
import json, re, sys
net, path = sys.argv[1], sys.argv[2]
r = json.load(open(path))
logs = {}
for n in range(1, 12):
    text = open(f"{net}/v{n}/debug.log", errors="replace").read()
    errors = [l for l in text.splitlines() if ":ERR " in l or ":FTL " in l]
    kinds = {}
    for l in errors:
        k = re.sub(r"[0-9A-F]{16,}", "<id>", " ".join(l.split()[3:]))[:100]
        kinds[k] = kinds.get(k, 0) + 1
    said, seen = [], set()
    for l in text.splitlines():  # what a server without the amendment tells its operator
        if re.search(r"(?i)unsupported|blocked", l):
            k = re.sub(r"[0-9A-F]{16,}", "<id>", " ".join(l.split()[3:]))
            if k not in seen:
                seen.add(k)
                said.append(" ".join(l.split())[:260])
    logs[f"v{n}"] = {"invariant_failures": text.count("Invariant failed"), "fatal": text.count(":FTL "),
                     "errors": text.count(":ERR "), "error_kinds": kinds, "about_amendments": said[:8]}
r["logs_by_server"] = logs
r["logs"] = {"validators": 11, "invariant_failures": sum(v["invariant_failures"] for v in logs.values()),
             "fatal": sum(v["fatal"] for v in logs.values()), "errors": sum(v["errors"] for v in logs.values())}
r["rules"] = json.load(open(f"{net}/manifest.json"))["rules"]
json.dump(r, open(path, "w"), indent=1)
for k, v in logs.items():
    print(k, {x: v[x] for x in ("invariant_failures", "fatal", "errors")}, list(v["error_kinds"].items())[:3])
ok = sum(1 for x in r["records"] if x["pass"])
print(f"cases passed: {ok} of {len(r['records'])}")
for x in r["records"]:
    if not x["pass"]:
        print("FAILED:", x["id"])
EOF
cp "$NET/results.json" "$1"
kill $TRAFFIC 2>/dev/null
bash "$HERE/net.sh" stop
