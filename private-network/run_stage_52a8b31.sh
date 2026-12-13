#!/usr/bin/env bash
# Network and randomized tests on the final code, 52a8b31 (test report, section 7.18). One stage per call:
#   run_stage_52a8b31.sh listed | mixed | random | randnet-burn | randnet-plain | run35
# Each stage bootstraps its own network folder, runs the project's run script as section 12 of the
# test report describes, and leaves the run log in ~/xrpburn and the results in
# ~/xrpburn/results-52a8b31. Run the stages one after another, never two at a time.
# This is the driver the runs of 2026-11-24 and 2026-11-25 used, with one change: the folder of the
# scripts was a fixed path there and is this file's own folder here. The four servers are expected
# at the paths below.
set -uo pipefail
PN="$(cd "$(dirname "$0")" && pwd)"
X="$HOME/xrpburn"
VARIANT="$X/rippled/.build/xrpld"       # 52a8b31, assertions on, smaller memory blocks
STOCK="$X/rippled-base/.build/xrpld"    # 52a8b31 as committed
BASE="$X/xrpld-base"                    # upstream 4d9c957, without the amendment
REL="$X/xrpld-341"                      # release 3.4.1
OUT="$X/results-52a8b31"; mkdir -p "$OUT"
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }
head_info() {
  echo "stage $1 started $(date -u +%F_%T) UTC; drive C: free $(c_avail) MB; memory available $(free -m | awk '/Mem:/{print $7}') MB"
  for b in "$@"; do [ -x "$b" ] && echo "${b#"$X"/}: $("$b" --version | head -1), sha256 $(sha256sum "$b" | cut -c1-64)"; done
  [ "$(pgrep -c xrpld)" = 0 ] || { echo "an xrpld is already running: stopped"; exit 1; }
}
fresh() { # <net dir>: a network folder left by an earlier attempt of this stage is moved aside, not deleted
  [ -e "$1" ] && mv "$1" "$1.old-$(date +%s)"
  return 0
}
finish() { # <log>
  echo "stage ended $(date -u +%F_%T) UTC with exit $rc; drive C: free $(c_avail) MB; xrpld still running: $(pgrep -c xrpld)"
  grep -E "^cases passed|^RESULT|^runs [0-9]+|invariant failures|stopping the run" "$1" | tail -8 | cut -c1-220
}

case "${1:-}" in
listed)
  head_info listed "$VARIANT"
  export NET="$X/netlisted" XRPLD="$VARIANT"; fresh "$NET"
  VALIDATORS=5 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  bash "$PN/in_netns.sh" bash "$PN/run_listed.sh" "$OUT/results-listed-wallets-commit-52a8b31.json" > "$X/run-listed-52a8b31.log" 2>&1; rc=$?
  finish "$X/run-listed-52a8b31.log" ;;
mixed)
  head_info mixed "$STOCK" "$REL" "$BASE"
  export NET="$X/netmixed" XRPLD="$STOCK"; fresh "$NET"
  VALIDATORS=10 TRACKERS=1 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  NEW="$STOCK" OLD="$REL" OLD2="$BASE" bash "$PN/in_netns.sh" bash "$PN/run_mixed.sh" "$OUT/results-mixed-release-commit-52a8b31.json" > "$X/run-mixed-52a8b31.log" 2>&1; rc=$?
  finish "$X/run-mixed-52a8b31.log" ;;
random)
  head_info random "$STOCK" "$BASE" "$REL"
  export RANDOM_DIR="$X/random-52a8b31"; fresh "$RANDOM_DIR"
  NEW="$STOCK" OLD="$BASE $REL" bash "$PN/run_random.sh" 1 100 1500 "$OUT/results-random-commit-52a8b31.json" > "$X/run-random-52a8b31.log" 2>&1; rc=$?
  finish "$X/run-random-52a8b31.log" ;;
randnet-burn)
  head_info randnet-burn "$VARIANT"
  export NET="$X/netrandom-burn" XRPLD="$VARIANT"; fresh "$NET"
  VALIDATORS=5 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  bash "$PN/in_netns.sh" bash "$PN/run_random_net.sh" burn 501 7200 "$OUT/results-random-network-enabled-commit-52a8b31.json" > "$X/run-randnet-burn-52a8b31.log" 2>&1; rc=$?
  finish "$X/run-randnet-burn-52a8b31.log" ;;
randnet-plain)
  head_info randnet-plain "$STOCK" "$BASE" "$REL"
  export NET="$X/netrandom-plain" XRPLD="$STOCK"; fresh "$NET"
  VALIDATORS=6 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  BUILDS="$STOCK $BASE $REL" bash "$PN/in_netns.sh" bash "$PN/run_random_net.sh" plain 502 2700 "$OUT/results-random-network-builds-commit-52a8b31.json" > "$X/run-randnet-plain-52a8b31.log" 2>&1; rc=$?
  finish "$X/run-randnet-plain-52a8b31.log" ;;
run35)
  head_info run35 "$VARIANT"
  export NET="$X/net35" XRPLD="$VARIANT"; fresh "$NET"
  VALIDATORS=35 MAJORITY="4 hours" LOGLEVEL=warning LEAN=1 bash "$PN/net.sh" bootstrap | tail -1
  bash "$PN/in_netns.sh" bash "$PN/run_35.sh" "$OUT/results-35-validators-commit-52a8b31.json" > "$X/run35-52a8b31.log" 2>&1; rc=$?
  finish "$X/run35-52a8b31.log" ;;
*) echo "usage: $0 listed | mixed | random | randnet-burn | randnet-plain | run35"; exit 2 ;;
esac
exit $rc
