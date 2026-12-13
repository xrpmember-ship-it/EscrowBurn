#!/usr/bin/env bash
# Network and randomized tests on the release candidate: the amendment on upstream 3.5.0-rc1
# (branch feat/escrow-burn-3.5.0-rc1). One stage per call:
#   run_stage_350rc1.sh listed | mixed | mixed-same | random | randnet-burn | randnet-plain | run35
# The stages are those of run_stage_52a8b31.sh, on the new servers, plus one:
#   mixed-same  the mixed network again, but the servers without the amendment run the same
#               release, 3.5.0-rc1, unpatched (server 11 runs release 3.4.1)
# Each stage bootstraps its own network folder, runs the project's run script, and leaves the run
# log in ~/xrpburn and the results in ~/xrpburn/results-350rc1. Run the stages one after another,
# never two at a time. build/wsl_release35.sh builds the three servers named first below.
set -uo pipefail
PN="$(cd "$(dirname "$0")" && pwd)"
X="$HOME/xrpburn"
TIP="${TIP:-6fc9450}"
VARIANT="$X/rippled/.build/xrpld"       # 3.5.0-rc1 plus the amendment, assertions on, smaller memory blocks
STOCK="$X/rippled-base/.build/xrpld"    # 3.5.0-rc1 plus the amendment, as committed
BASE="$X/xrpld-350rc1"                  # upstream 3.5.0-rc1, without the amendment
REL="$X/xrpld-341"                      # release 3.4.1
OUT="$X/results-350rc1"; mkdir -p "$OUT"
T="350rc1-$TIP"
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }
head_info() {
  echo "stage $1 started $(date -u +%F_%T) UTC; drive C: free $(c_avail) MB; memory available $(free -m | awk '/Mem:/{print $7}') MB"
  shift
  for b in "$@"; do [ -x "$b" ] && echo "${b#"$X"/}: $("$b" --version | head -1), sha256 $(sha256sum "$b" | cut -c1-64)"; done
  [ "$(pgrep -c xrpld)" = 0 ] || { echo "an xrpld is already running: stopped"; exit 1; }
}
fresh() { # <net dir>: a network folder left by an earlier run is moved aside, not deleted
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
  bash "$PN/in_netns.sh" bash "$PN/run_listed.sh" "$OUT/results-listed-wallets-$T.json" > "$X/run-listed-$T.log" 2>&1; rc=$?
  finish "$X/run-listed-$T.log" ;;
mixed)
  head_info mixed "$STOCK" "$REL" "$BASE"
  export NET="$X/netmixed" XRPLD="$STOCK"; fresh "$NET"
  VALIDATORS=10 TRACKERS=1 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  NEW="$STOCK" OLD="$REL" OLD2="$BASE" bash "$PN/in_netns.sh" bash "$PN/run_mixed.sh" "$OUT/results-mixed-release-$T.json" > "$X/run-mixed-$T.log" 2>&1; rc=$?
  finish "$X/run-mixed-$T.log" ;;
mixed-same)
  head_info mixed-same "$STOCK" "$BASE" "$REL"
  export NET="$X/netmixed-same" XRPLD="$STOCK"; fresh "$NET"
  VALIDATORS=10 TRACKERS=1 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  NEW="$STOCK" OLD="$BASE" OLD2="$REL" bash "$PN/in_netns.sh" bash "$PN/run_mixed.sh" "$OUT/results-mixed-same-release-$T.json" > "$X/run-mixed-same-$T.log" 2>&1; rc=$?
  finish "$X/run-mixed-same-$T.log" ;;
random)
  head_info random "$STOCK" "$BASE" "$REL"
  export RANDOM_DIR="$X/random-350rc1"; fresh "$RANDOM_DIR"
  NEW="$STOCK" OLD="$BASE $REL" bash "$PN/run_random.sh" 1 100 1500 "$OUT/results-random-$T.json" > "$X/run-random-$T.log" 2>&1; rc=$?
  finish "$X/run-random-$T.log" ;;
randnet-burn)
  head_info randnet-burn "$VARIANT"
  export NET="$X/netrandom-burn" XRPLD="$VARIANT"; fresh "$NET"
  VALIDATORS=5 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  bash "$PN/in_netns.sh" bash "$PN/run_random_net.sh" burn 501 7200 "$OUT/results-random-network-enabled-$T.json" > "$X/run-randnet-burn-$T.log" 2>&1; rc=$?
  finish "$X/run-randnet-burn-$T.log" ;;
randnet-plain)
  head_info randnet-plain "$STOCK" "$BASE" "$REL"
  export NET="$X/netrandom-plain" XRPLD="$STOCK"; fresh "$NET"
  VALIDATORS=6 LOGLEVEL=warning bash "$PN/net.sh" bootstrap | tail -1
  BUILDS="$STOCK $BASE $REL" bash "$PN/in_netns.sh" bash "$PN/run_random_net.sh" plain 502 2700 "$OUT/results-random-network-builds-$T.json" > "$X/run-randnet-plain-$T.log" 2>&1; rc=$?
  finish "$X/run-randnet-plain-$T.log" ;;
run35)
  head_info run35 "$VARIANT"
  export NET="$X/net35" XRPLD="$VARIANT"; fresh "$NET"
  VALIDATORS=35 MAJORITY="4 hours" LOGLEVEL=warning LEAN=1 bash "$PN/net.sh" bootstrap | tail -1
  bash "$PN/in_netns.sh" bash "$PN/run_35.sh" "$OUT/results-35-validators-$T.json" > "$X/run35-$T.log" 2>&1; rc=$?
  finish "$X/run35-$T.log" ;;
*) echo "usage: $0 listed | mixed | mixed-same | random | randnet-burn | randnet-plain | run35"; exit 2 ;;
esac
exit $rc
