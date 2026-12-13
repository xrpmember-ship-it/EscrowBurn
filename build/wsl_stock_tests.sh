#!/usr/bin/env bash
# Stock build of the final commit WITH the unit tests, then every unit test on it.
# The source is the folder that already holds the stock server build of dd183c5 (the base
# source plus the whole code change); it is compared with the clone first. Release,
# assertions off, no source difference: the build an operator would make.
# Usage: wsl_stock_tests.sh <jobs>
set -uo pipefail
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
JOBS="${1:-2}"
BASE="$HOME/xrpburn/rippled-base"; BB="$BASE/.build"
LOG="$HOME/xrpburn/build-stock-tests.log"
OUT="$HOME/xrpburn/test-logs-stock"; mkdir -p "$OUT"
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }

echo "== source against the clone (no line expected)"
for d in include src cmake; do diff -r -q "$SRC_WIN/$d" "$BASE/$d"; done
cmp "$SRC_WIN/API-CHANGELOG.md" "$BASE/API-CHANGELOG.md"
cmp "$SRC_WIN/CMakeLists.txt" "$BASE/CMakeLists.txt"
n=$( { for d in include src cmake; do diff -r -q "$SRC_WIN/$d" "$BASE/$d"; done; } | wc -l)
[ "$n" -eq 0 ] || { echo "the source differs from the clone; stopping"; exit 1; }
echo "== clone is at: $(cd "$SRC_WIN" && git rev-parse HEAD) $(cd "$SRC_WIN" && git status --short | wc -l) changed files"

cd "$BB" || exit 1
cmake -Dtests=ON -Dassert=OFF . > "$HOME/xrpburn/configure-stock-tests.log" 2>&1 || { tail -25 "$HOME/xrpburn/configure-stock-tests.log"; echo "configure failed"; exit 1; }
grep -i "build version\|explicitly provided" "$HOME/xrpburn/configure-stock-tests.log"
grep -i -E "^(assert|CMAKE_BUILD_TYPE|xrpld|tests|CMAKE_CXX_COMPILER|CMAKE_CXX_FLAGS|CMAKE_CXX_FLAGS_RELEASE):" CMakeCache.txt

: > "$LOG"
rc=1
for attempt in 1 2 3 4 5 6; do
  echo "attempt $attempt with $JOBS jobs, C: free $(c_avail) MB, $(date -u +%H:%M:%S)"
  cmake --build . --parallel "$JOBS" --target xrpl_tests --target xrpld >> "$LOG" 2>&1 &
  pid=$!
  tripped=0
  while kill -0 $pid 2>/dev/null; do
    if [ "$(c_avail)" -lt 1000 ]; then
      echo "drive C: down to $(c_avail) MB at $(date -u +%H:%M:%S), interrupting"
      tripped=1; pkill ninja; break
    fi
    sleep 10
  done
  wait $pid; rc=$?
  [ $tripped -eq 1 ] || break
  for i in $(seq 1 60); do [ "$(c_avail)" -ge 1700 ] && break; sleep 10; done
  [ "$(c_avail)" -ge 1700 ] || { echo "space did not come back: $(c_avail) MB"; break; }
  [ "$JOBS" -gt 1 ] && JOBS=$((JOBS - 1))
done
echo "build exit code: $rc at $(date -u +%H:%M:%S)"
grep -n -E "error:|Error |FAILED:|Killed|undefined reference" "$LOG" | head -20 | cut -c1-300
tail -2 "$LOG" | cut -c1-200
[ $rc -eq 0 ] || exit $rc
./xrpld --version | head -1
sha256sum xrpld | cut -c1-64
du -sh "$BB"; df -h /mnt/c | tail -1

echo "== unit tests"
run_beast() { # <log>
  local start; start=$(date +%s)
  ./xrpld --unittest --unittest-jobs 4 > "$1" 2>&1; local r=$?
  echo "all Beast suites: exit $r, $(( $(date +%s) - start )) s, log $(basename "$1")"
  tail -2 "$1" | cut -c1-200
  grep -n -E "#[0-9]+ failed|^failed:| had [0-9]+ failure" "$1" | grep -v " had 0 failures" | head -20 | cut -c1-300
  return $r
}
run_beast "$OUT/all.log"; rcb=$?
if [ $rcb -ne 0 ]; then
  echo "first run did not finish cleanly; its log is kept, running once more"
  run_beast "$OUT/all-second-run.log"; rcb=$?
fi
TESTS=$(find . -maxdepth 4 -type f -name xrpl_tests -perm -u+x | head -1)
start=$(date +%s)
"$TESTS" > "$OUT/gtest-all.log" 2>&1; rcg=$?
echo "all xrpl_tests cases: exit $rcg, $(( $(date +%s) - start )) s"
grep -E "^\[  (PASSED|FAILED|SKIPPED)  \]|^\[==========\]" "$OUT/gtest-all.log" | tail -8
echo "escrow and invariant suites:"
last=$(ls -t "$OUT"/all*.log | head -1)
grep -E "xrpl\.(app|tx)\.(Escrow|Invariants)[A-Za-z_]* had" "$last" | cut -c1-120
df -h /mnt/c | tail -1
echo "finished at $(date -u +%H:%M:%S): Beast $rcb, gtest $rcg"
[ $rcb -eq 0 ] && [ $rcg -eq 0 ]
