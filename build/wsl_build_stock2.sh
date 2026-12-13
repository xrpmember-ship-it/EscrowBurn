#!/usr/bin/env bash
# Stock build of the amendment's current commit: the source exactly as committed, Release, server
# only. It is made in the folder that held the base build (whose server is kept as xrpld-base),
# by applying the amendment's whole difference from the base commit to that source.
# Usage: wsl_build_stock2.sh <jobs> <version string, e.g. 0.0.0-dev+abc1234>
set -uo pipefail
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
JOBS="${1:-3}"
export FORCE_XRPLD_VERSION="$2"
BASE="$HOME/xrpburn/rippled-base"; BB="$BASE/.build"
PATCH="$D/../amendment.patch"
LOG="$HOME/xrpburn/build-stock2.log"
cd "$BASE"
if [ ! -f .patched-with ] || ! cmp -s .patched-with "$PATCH"; then
  [ -f .patched-with ] && { echo "undoing the previous patch"; patch -p1 -R -s < .patched-with || exit 1; }
  patch -p1 --dry-run -s < "$PATCH" || { echo "the patch does not apply"; exit 1; }
  patch -p1 -s < "$PATCH" && cp "$PATCH" .patched-with
  echo "patched: EscrowBurn mentioned in $(grep -rl EscrowBurn include src API-CHANGELOG.md | wc -l) files"
fi
echo "differences from the Windows clone (none expected):"
for d in include src cmake; do diff -r -q "$SRC_WIN/$d" "$BASE/$d"; done
cmp "$SRC_WIN/API-CHANGELOG.md" "$BASE/API-CHANGELOG.md"
cd "$BB"
cmake . > "$HOME/xrpburn/configure-stock2.log" 2>&1 || { tail -20 "$HOME/xrpburn/configure-stock2.log"; exit 1; }
grep -i "build version\|explicitly provided" "$HOME/xrpburn/configure-stock2.log"
: > "$LOG"
echo "building with $JOBS jobs, $(date -u +%H:%M:%S)"
cmake --build . --parallel "$JOBS" --target xrpld >> "$LOG" 2>&1; rc=$?
echo "build exit code: $rc at $(date -u +%H:%M:%S)"
grep -n -E "error:|Error |FAILED:|Killed|undefined reference" "$LOG" | head -20 | cut -c1-300
tail -2 "$LOG" | cut -c1-200
if [ $rc -eq 0 ]; then
  cp "$BB/xrpld" "$HOME/xrpburn/xrpld-stock2" && strip "$HOME/xrpburn/xrpld-stock2"
  ls -la "$HOME/xrpburn/xrpld-stock2" | cut -c24-
  "$HOME/xrpburn/xrpld-stock2" --version
  echo "knows EscrowBurn: $(grep -c EscrowBurn "$HOME/xrpburn/xrpld-stock2")"
fi
du -sh "$BB"; df -h /mnt/c | tail -1
exit $rc
