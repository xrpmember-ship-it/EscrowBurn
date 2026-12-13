#!/usr/bin/env bash
# A follow-up commit that changes only a few files: copy those files from the clone into the two
# build trees (the test variant and the stock build), check them, rebuild, and run every unit
# test on both builds. A full sync is avoided on purpose: it would touch the one header the test
# variant changes and so rebuild everything.
# Usage: wsl_followup.sh prep | quick | tidy | full <version string>
#   prep:  copy the files, compare both trees with the clone, run clang-format and the style scripts
#   quick: build the stock server and run the escrow-related suites, as a first check
#   tidy:  clang-tidy on the changed translation units
#   full:  set the version string, build both trees, run every unit test on both
set -uo pipefail
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
FILES=(
  include/xrpl/tx/invariants/InvariantCheck.h
  src/libxrpl/tx/invariants/InvariantCheck.cpp
  src/libxrpl/protocol/BurnedEscrowAccounts.cpp
  src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp
  src/test/app/EscrowBurn_test.cpp
  src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp
)
VAR="$HOME/xrpburn/rippled"
STOCK="$HOME/xrpburn/rippled-base"
L="$HOME/xrpburn/tools/llvm"
CF="$L/clang-format/clang_format/data/bin/clang-format"
CT="$L/clang-tidy/clang_tidy/data/bin/clang-tidy"
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }

# Builds the given targets in the given build folder; stops and waits when drive C: runs short,
# because WSL's swap file grows there while compiling.
build() { # <build dir> <log> <jobs> <targets...>
  local bb="$1" log="$2" jobs="$3"; shift 3
  local targets=(); for t in "$@"; do targets+=(--target "$t"); done
  local rc=1
  : > "$log"
  for attempt in 1 2 3 4 5 6; do
    echo "attempt $attempt with $jobs jobs, C: free $(c_avail) MB, $(date -u +%H:%M:%S)"
    cmake --build "$bb" --parallel "$jobs" "${targets[@]}" >> "$log" 2>&1 &
    local pid=$! tripped=0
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
    [ "$jobs" -gt 1 ] && jobs=$((jobs - 1))
  done
  echo "build exit code: $rc at $(date -u +%H:%M:%S)"
  grep -n -E "error:|Error |FAILED:|Killed|undefined reference" "$log" | head -20 | cut -c1-300
  tail -1 "$log" | cut -c1-200
  return $rc
}

case "${1:-}" in
prep)
  # Only files that differ are copied, so an unchanged file is not compiled again.
  for f in "${FILES[@]}"; do
    for tree in "$VAR" "$STOCK"; do
      cmp -s "$SRC_WIN/$f" "$tree/$f" || { cp "$SRC_WIN/$f" "$tree/$f" && echo "copied $f to $(basename "$tree")"; }
    done
  done
  echo "== test variant against the clone (expected: SHAMapItem.h only)"
  for d in include src cmake; do diff -r -q "$SRC_WIN/$d" "$VAR/$d"; done
  echo "== stock tree against the clone (expected: no line)"
  for d in include src cmake; do diff -r -q "$SRC_WIN/$d" "$STOCK/$d"; done
  cd "$VAR"
  echo "== clang-format $("$CF" --version)"
  "$CF" --style=file --dry-run --Werror "${FILES[@]}"; echo "exit $?"
  for hook in fix_include_style check_doxygen_style fix_gtest_names; do
    echo "== $hook"; python3 "bin/pre-commit/$hook.py" "${FILES[@]}" 2>&1 | tail -20; echo "exit ${PIPESTATUS[0]}"
  done
  echo "== trailing whitespace"; grep -n -E '[[:space:]]+$' "${FILES[@]}" | head
  echo "== missing final newline"; for f in "${FILES[@]}"; do [ -n "$(tail -c1 "$f")" ] && echo "$f"; done
  echo "== files the style scripts changed (expected: none)"
  for f in "${FILES[@]}"; do cmp -s "$VAR/$f" "$SRC_WIN/$f" || echo "$f"; done
  ;;
quick)
  build "$STOCK/.build" "$HOME/xrpburn/build-followup-quick.log" 2 xrpld || exit 1
  cd "$STOCK/.build" && sleep 30
  for s in xrpl.app.EscrowBurn xrpl.app.Escrow xrpl.app.Sponsor; do
    ./xrpld --unittest="$s" --unittest-jobs 1 2>&1 | grep -v -E "^xrpl\.app\." | tail -4 | cut -c1-200
  done
  ./xrpld --unittest=xrpl.app.EscrowBurn --unittest-jobs 1 2>&1 | grep -n -i -E "sponsor|MPT|expired|takes its burn|adds up|nothing else|#[0-9]+ failed"
  ;;
tidy)
  cd "$VAR"
  out="$HOME/xrpburn/tidy-followup"; rm -rf "$out"; mkdir -p "$out"
  for f in "${FILES[@]}"; do
    o="$out/$(echo "$f" | tr / _).log"; start=$(date +%s)
    "$CT" -p "$VAR/.build" --extra-arg=-Wno-unknown-warning-option --extra-arg=-Wno-unused-command-line-argument "$f" > "$o" 2>&1
    echo "$f: exit $? in $(( $(date +%s) - start ))s, $(grep -c -E "(warning|error):" "$o") diagnostics"
    grep -E "(warning|error):" "$o" | head -10 | cut -c1-250
    grep -E "warnings? generated|Suppressed|Error while processing|errors? generated" "$o" | cut -c1-200
  done
  ;;
full)
  export FORCE_XRPLD_VERSION="${2:?give the version string, for example 0.0.0-dev+abc1234}"
  OUT="$HOME/xrpburn/test-logs-followup"; mkdir -p "$OUT"
  overall=0
  for name in stock variant; do
    if [ $name = stock ]; then tree="$STOCK"; assert=OFF; else tree="$VAR"; assert=ON; fi
    bb="$tree/.build"
    echo "=================== $name ($tree), $(date -u +%H:%M:%S)"
    for f in "${FILES[@]}"; do cmp "$SRC_WIN/$f" "$tree/$f" || { echo "source differs from the clone"; exit 1; }; done
    (cd "$bb" && cmake -Dtests=ON -Dassert=$assert . > "$HOME/xrpburn/configure-followup-$name.log" 2>&1) \
      || { tail -25 "$HOME/xrpburn/configure-followup-$name.log"; echo "configure failed"; exit 1; }
    grep -i "build version\|explicitly provided" "$HOME/xrpburn/configure-followup-$name.log"
    grep -i -E "^(assert|CMAKE_BUILD_TYPE|tests):" "$bb/CMakeCache.txt"
    build "$bb" "$HOME/xrpburn/build-followup-$name.log" 2 xrpl_tests xrpld || { overall=1; continue; }
    cd "$bb"
    ./xrpld --version | head -1
    sha256sum xrpld | cut -c1-64
    # Not straight after the link step: the test runner ends its child processes when the
    # parent stalls for a few seconds.
    sleep 90
    for run in 1 2; do
      log="$OUT/$name-all-run$run.log"; start=$(date +%s)
      ./xrpld --unittest --unittest-jobs 4 > "$log" 2>&1; rcb=$?
      echo "all Beast suites, run $run: exit $rcb, $(( $(date +%s) - start )) s, log $(basename "$log")"
      tail -1 "$log" | cut -c1-200
      grep -n -E "#[0-9]+ failed|^failed:| had [0-9]+ failure" "$log" | grep -v " had 0 failures" | head -20 | cut -c1-300
      [ $rcb -eq 0 ] && break
      echo "the run did not finish cleanly; its log is kept, running once more"
    done
    tests=$(find . -maxdepth 4 -type f -name xrpl_tests -perm -u+x | head -1)
    start=$(date +%s)
    "$tests" > "$OUT/$name-gtest.log" 2>&1; rcg=$?
    echo "all xrpl_tests cases: exit $rcg, $(( $(date +%s) - start )) s"
    grep -E "^\[  (PASSED|FAILED|SKIPPED)  \]|^\[==========\]" "$OUT/$name-gtest.log" | tail -6
    last=$(ls -t "$OUT/$name"-all-run*.log | head -1)
    grep -E "xrpl\.app\.(Escrow|Invariants|Sponsor|Batch)[A-Za-z_]* had" "$last" | cut -c1-120
    grep -c -E "^[0-9]+> xrpl\.app\.EscrowBurn .|^xrpl\.app\.EscrowBurn ." "$last"
    [ $rcb -eq 0 ] && [ $rcg -eq 0 ] || overall=1
    df -h /mnt/c | tail -1
  done
  echo "finished at $(date -u +%H:%M:%S): overall $overall"
  exit $overall
  ;;
*)
  echo "usage: $0 prep | quick | tidy | full <version string>"; exit 2 ;;
esac
