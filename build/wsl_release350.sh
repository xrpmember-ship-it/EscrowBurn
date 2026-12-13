#!/usr/bin/env bash
# The servers on upstream release 3.5.0, built from clean build folders:
#   base    upstream tag 3.5.0, without the amendment (stock Release, unit tests compiled in)
#   stock   the same source plus the amendment (branch feat/escrow-burn-3.5.0), stock Release
#   variant the same source plus the amendment as test variant: assertions on, and the fixed
#           memory blocks reduced by build/test-variant.patch so that 35 validators fit in memory
# Every unit test is run on each of the three.
# Usage: wsl_release35.sh keep | base | stock | variant | patched | all | tidy
#   keep: moves the two tested servers of 350rc1-6fc9450 out of the build folders first; they are kept.
#   patched: stock, then variant.
#   tidy: clang-tidy on the translation units the amendment changes; needs the finished stock
#         build. TIDY_TIP=<commit> checks the archive of another commit with that build's
#         compile commands.
# Inputs next to this folder (see README.md): release-3.5.0.tar (git archive 3.5.0) and
# escrowburn-3.5.0-<commit>.tar (git archive of the branch tip).
set -uo pipefail
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export SRC_WIN="${SRC_WIN:-unused}"
source "$D/wsl_env.sh"
TIP="${TIP:-1cb8ea4}"
V_BASE="3.5.0"
V_AMD="3.5.0+escrowburn.$TIP"
TAR_BASE="$D/../release-3.5.0.tar"
TAR_AMD="$D/../escrowburn-3.5.0-$TIP.tar"
X="$HOME/xrpburn"
VAR="$X/rippled"; STOCK="$X/rippled-base"; REF="$X/src-escrowburn-350"; KEEP="$X/kept-350rc1-6fc9450"
JOBS="${JOBS:-2}"
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }
stamp() { date -u +%F_%T; }
idle() { [ "$(pgrep -c -x xrpld)" = 0 ] && [ "$(pgrep -c ninja)" = 0 ] || { echo "an xrpld or a build is running: not started"; exit 1; }; }

# Builds the given targets; stops and waits when drive C: runs short, because the WSL disk file
# and its swap file live there.
build() { # <build dir> <log> <targets...>
  local bb="$1" log="$2" jobs="$JOBS"; shift 2
  local targets=(); for t in "$@"; do targets+=(--target "$t"); done
  local rc=1
  : > "$log"
  for attempt in 1 2 3 4 5 6; do
    echo "attempt $attempt with $jobs jobs, C: free $(c_avail) MB, $(stamp) UTC"
    cmake --build "$bb" --parallel "$jobs" "${targets[@]}" >> "$log" 2>&1 &
    local pid=$! tripped=0
    while kill -0 $pid 2>/dev/null; do
      if [ "$(c_avail)" -lt 1000 ]; then
        echo "drive C: down to $(c_avail) MB at $(stamp), interrupting"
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
  echo "build exit code: $rc at $(stamp) UTC"
  grep -n -E "error:|Error |FAILED:|Killed|undefined reference" "$log" | head -20 | cut -c1-300
  tail -1 "$log" | cut -c1-200
  return $rc
}

deps() { # <source dir> <log>: the dependencies the source's own lock file names
  mkdir -p "$1/.build" && cd "$1/.build" || return 1
  conan install .. --output-folder . --build missing --settings build_type=Release \
    --settings:build "grpc/*:build_type=Release" --settings:build "protobuf/*:build_type=Release" \
    -c tools.build:jobs=4 > "$2" 2>&1
  local rc=$?
  grep -E "^[a-zA-Z0-9_.+-]+/[^ ]+: (Package '[0-9a-f]+' built|Downloaded package)|ERROR" "$2" | tail -12 | cut -c1-200
  tail -2 "$2" | cut -c1-200
  echo "conan install exit code: $rc"
  return $rc
}

configure() { # <source dir> <version> <assert ON|OFF> <log>
  cd "$1/.build" || return 1
  FORCE_XRPLD_VERSION="$2" cmake -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE:FILEPATH=build/generators/conan_toolchain.cmake \
    -DCMAKE_BUILD_TYPE=Release -Dxrpld=ON -Dtests=ON -Dassert="$3" .. > "$4" 2>&1
  local rc=$?
  grep -i "build version\|explicitly provided" "$4"
  grep -i -E "^(assert|CMAKE_BUILD_TYPE|xrpld|tests|CMAKE_CXX_COMPILER):" CMakeCache.txt
  [ $rc -eq 0 ] || { tail -25 "$4"; echo "configure failed: $rc"; }
  return $rc
}

unit() { # <build dir> <log dir>: every Beast suite and every xrpl_tests case
  local out="$2"; mkdir -p "$out"; cd "$1" || return 1
  sleep 60   # the test runner ends its child processes when the machine stalls right after a link
  run_beast() {
    local start; start=$(date +%s)
    ./xrpld --unittest --unittest-jobs 4 > "$1" 2>&1; local r=$?
    echo "all Beast suites: exit $r, $(( $(date +%s) - start )) s, log $(basename "$1")"
    tail -2 "$1" | cut -c1-200
    grep -n -E "#[0-9]+ failed|^failed:| had [0-9]+ failure" "$1" | grep -v " had 0 failures" | head -20 | cut -c1-300
    return $r
  }
  run_beast "$out/all.log"; local rcb=$?
  if [ $rcb -ne 0 ]; then
    echo "first run did not finish cleanly; its log is kept, running once more"
    run_beast "$out/all-second-run.log"; rcb=$?
  fi
  local tests; tests=$(find . -maxdepth 4 -type f -name xrpl_tests -perm -u+x | head -1)
  local start; start=$(date +%s)
  "$tests" > "$out/gtest-all.log" 2>&1; local rcg=$?
  echo "all xrpl_tests cases: exit $rcg, $(( $(date +%s) - start )) s"
  grep -E "^\[  (PASSED|FAILED|SKIPPED)  \]|^\[==========\]" "$out/gtest-all.log" | tail -6
  echo "escrow and invariant suites:"
  grep -h -E "xrpl\.(app|tx)\.(Escrow|Invariants)[A-Za-z_]* had" "$(ls -t "$out"/all*.log | head -1)" | cut -c1-120
  echo "unit tests finished at $(stamp) UTC: Beast $rcb, gtest $rcg"
  [ $rcb -eq 0 ] && [ $rcg -eq 0 ]
}

fresh_source() { # <dir> <tar>: an empty folder with the archive's files, dated now
  rm -rf "$1" && mkdir -p "$1" && tar -xmf "$2" -C "$1" || return 1
  echo "extracted into $(basename "$1"): $(find "$1" -type f | wc -l) files," \
       "$(grep -rl $'\r' "$1/src" "$1/include" 2>/dev/null | wc -l) with CR line ends," \
       "EscrowBurn mentioned in $(grep -rl EscrowBurn "$1" | wc -l) files"
}

report() { # <build dir> <label>
  echo "$2: $("$1/xrpld" --version | head -1) | sha256 $(sha256sum "$1/xrpld" | cut -c1-64) | $(stat -c %s "$1/xrpld") bytes"
  du -sh "$1" | cut -f1; df -h /mnt/c | tail -1
}

stage_keep() {
  idle; mkdir -p "$KEEP"
  [ -f "$VAR/.build/xrpld" ] && mv "$VAR/.build/xrpld" "$KEEP/xrpld-variant-350rc1-6fc9450"
  [ -f "$STOCK/.build/xrpld" ] && mv "$STOCK/.build/xrpld" "$KEEP/xrpld-stock-350rc1-6fc9450"
  for f in xrpld-variant-350rc1-6fc9450 xrpld-stock-350rc1-6fc9450; do
    echo "$f: $("$KEEP/$f" --version | head -1) | sha256 $(sha256sum "$KEEP/$f" | cut -c1-64)"
  done
}

stage_base() {
  idle; echo "##### base: upstream $V_BASE without the amendment, started $(stamp) UTC"
  [ -f "$KEEP/xrpld-stock-350rc1-6fc9450" ] || { echo "run 'keep' first"; return 1; }
  fresh_source "$STOCK" "$TAR_BASE" || return 1
  deps "$STOCK" "$X/conan-install-350-base.log" || return 1
  configure "$STOCK" "$V_BASE" OFF "$X/configure-350-base.log" || return 1
  build "$STOCK/.build" "$X/build-350-base.log" xrpl_tests xrpld || return 1
  report "$STOCK/.build" "base with unit tests"
  cp "$STOCK/.build/xrpld" "$X/xrpld-350" && strip "$X/xrpld-350"
  echo "stripped copy xrpld-350: sha256 $(sha256sum "$X/xrpld-350" | cut -c1-64), knows EscrowBurn: $(grep -c EscrowBurn "$X/xrpld-350")"
  unit "$STOCK/.build" "$X/test-logs-350-base"
}

stage_stock() {
  idle; echo "##### stock: $V_AMD, started $(stamp) UTC"
  [ -f "$X/xrpld-350" ] || { echo "run 'base' first"; return 1; }
  fresh_source "$REF" "$TAR_AMD" || return 1
  # Only the files the amendment changes are copied, so that only they are compiled again.
  local n=0
  while IFS= read -r f; do
    mkdir -p "$STOCK/$(dirname "$f")" && cp "$REF/$f" "$STOCK/$f" && n=$((n + 1)) && echo "  copied $f"
  done < <(cd "$REF" && find . -type f | sed 's|^\./||' | while IFS= read -r f; do cmp -s "$REF/$f" "$STOCK/$f" || echo "$f"; done)
  echo "files copied: $n"
  # CMakeUserPresets.json is written into the source folder by "conan install"; it is not source.
  diff -r -q -x .build -x CMakeUserPresets.json "$REF" "$STOCK"
  local left; left=$(diff -r -q -x .build -x CMakeUserPresets.json "$REF" "$STOCK" | wc -l)
  echo "differences left between the branch tip and the build tree: $left"
  [ "$left" -eq 0 ] || return 1
  configure "$STOCK" "$V_AMD" OFF "$X/configure-350-stock.log" || return 1
  build "$STOCK/.build" "$X/build-350-stock.log" xrpl_tests xrpld || return 1
  report "$STOCK/.build" "stock with unit tests"
  unit "$STOCK/.build" "$X/test-logs-350-stock"
}

stage_variant() {
  idle; echo "##### variant: $V_AMD with assertions and reduced memory blocks, started $(stamp) UTC"
  # RC1_GONE=1: the kept release-candidate servers were deleted on 2026-12-12 to free disk space,
  # after the first variant build was stopped by a full drive C:. Nothing is left to protect.
  [ -f "$KEEP/xrpld-variant-350rc1-6fc9450" ] || [ "${RC1_GONE:-0}" = 1 ] || { echo "run 'keep' first"; return 1; }
  [ -d "$REF" ] || fresh_source "$REF" "$TAR_AMD" || return 1
  fresh_source "$VAR" "$TAR_AMD" || return 1
  (cd "$VAR" && patch -p1 --no-backup-if-mismatch < "$D/test-variant.patch") || return 1
  echo "files that differ from the branch tip (one expected):"
  diff -r -q -x .build "$REF" "$VAR"
  [ "$(diff -r -q -x .build "$REF" "$VAR" | wc -l)" -eq 1 ] || return 1
  deps "$VAR" "$X/conan-install-350-variant.log" || return 1
  configure "$VAR" "$V_AMD" ON "$X/configure-350-variant.log" || return 1
  build "$VAR/.build" "$X/build-350-variant.log" xrpl_tests xrpld || return 1
  report "$VAR/.build" "variant with unit tests"
  unit "$VAR/.build" "$X/test-logs-350-variant"
}

# clang-tidy with the project's own .clang-tidy (warnings are errors) on every translation unit
# the amendment changes or adds. The source checked is the archive of commit TIDY_TIP (default:
# TIP), unpacked into a folder of its own. The compile commands and the headers are those of the
# stock build tree of TIP, so the two may differ only in the translation units themselves; the
# stage stops if they differ anywhere else. The changed headers are checked through the files
# that include them.
# A diagnostic counts against the amendment when it is in one of the amendment's files. A
# diagnostic in another file is accepted only if that file is, byte for byte, the file of the
# upstream tag. One upstream translation unit that the amendment does not touch is checked too,
# for comparison.
stage_tidy() {
  idle
  local tip="${TIDY_TIP:-$TIP}"
  local tar="$D/../escrowburn-3.5.0-$tip.tar" src="$X/src-tidy-350-$tip" out="$X/tidy-350-$tip"
  local ct="$X/tools/llvm/clang-tidy/clang_tidy/data/bin/clang-tidy"
  echo "##### tidy: clang-tidy on commit $tip with the compile commands of the stock build of $TIP, started $(stamp) UTC"
  local units=(
    src/libxrpl/protocol/BurnedEscrowAccounts.cpp
    src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp
    src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp
    src/libxrpl/tx/invariants/InvariantCheck.cpp
    src/test/jtx/impl/escrow.cpp
    src/test/app/EscrowBurn_test.cpp
    src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp
  )
  local headers=(
    include/xrpl/protocol/BurnedEscrowAccounts.h
    include/xrpl/tx/invariants/InvariantCheck.h
    src/test/jtx/escrow.h
  )
  local control=(src/libxrpl/tx/transactors/escrow/EscrowCreate.cpp)
  [ -x "$ct" ] || { echo "clang-tidy not found: run wsl_lint_setup.sh first"; return 1; }
  [ -f "$STOCK/.build/compile_commands.json" ] || { echo "no compile_commands.json in the stock build folder"; return 1; }
  [ -f "$tar" ] || { echo "missing $tar"; return 1; }
  fresh_source "$src" "$tar" || return 1
  echo "files in which commit $tip differs from the stock build tree:"
  local d outside=0
  while IFS= read -r d; do
    echo "  $d"
    printf '%s\n' "${units[@]}" | grep -q -x -F "$d" || outside=$((outside + 1))
  done < <(diff -r -q -x .build -x CMakeUserPresets.json "$src" "$STOCK" \
             | sed -E "s|^Files $src/(.*) and .* differ\$|\1|")
  echo "of them outside the translation units checked: $outside"
  [ "$outside" -eq 0 ] || return 1
  local c
  for c in "${control[@]}"; do
    tar -xOf "$TAR_BASE" "$c" | cmp -s - "$src/$c" \
      && echo "comparison unit $c: identical to the file of tag $V_BASE" \
      || { echo "comparison unit $c is not the file of tag $V_BASE"; return 1; }
  done
  "$ct" --version | grep -i "version" | cut -c1-80
  echo ".clang-tidy: sha256 $(sha256sum "$src/.clang-tidy" | cut -c1-64)"
  rm -rf "$out"; mkdir -p "$out"
  python3 "$D/redirect_compile_commands.py" "$STOCK" "$src" "$out/compile_commands.json" \
    "${units[@]}" "${control[@]}" || return 1
  cd "$src" || return 1
  local f o rc n start unparsed=0
  : > "$out/diagnostics.txt"
  for f in "${units[@]}" "${control[@]}"; do
    o="$out/$(echo "$f" | tr / _).log"; start=$(date +%s)
    "$ct" -p "$out" --extra-arg=-Wno-unknown-warning-option \
      --extra-arg=-Wno-unused-command-line-argument "$src/$f" > "$o" 2>&1; rc=$?
    n=$(grep -c -E "(warning|error):" "$o")
    echo "$f: exit $rc in $(( $(date +%s) - start )) s, $n diagnostics, C: free $(c_avail) MB"
    grep -E "(warning|error):" "$o" | cut -c1-250
    grep -E "(warning|error):" "$o" | sed "s|^|$f\t|" >> "$out/diagnostics.txt"
    # Proof that the file was parsed: the count of warnings from headers outside the project.
    grep -E "warnings? generated|Suppressed|Error while processing" "$o" | cut -c1-200
    if ! grep -q -E "^[0-9]+ warnings? generated" "$o" || grep -q "Error while processing" "$o"; then
      unparsed=$((unparsed + 1))
    fi
  done
  echo "== where the diagnostics are"
  local unit line path real rel kind mine=0 upstream=0 unexplained=0 incontrol=0
  while IFS=$'\t' read -r unit line; do
    path="${line%%:*}"; real="$(realpath "$path" 2>/dev/null || echo "$path")"
    rel="${real#"$src"/}"; rel="${rel#"$STOCK"/}"
    if printf '%s\n' "${units[@]}" "${headers[@]}" | grep -q -x -F "$rel"; then
      kind="IN A FILE OF THE AMENDMENT"; mine=$((mine + 1))
    elif tar -xOf "$TAR_BASE" "$rel" 2>/dev/null | cmp -s - "$real"; then
      kind="in an upstream file, identical to tag $V_BASE"
      if printf '%s\n' "${control[@]}" | grep -q -x -F "$unit"; then
        incontrol=$((incontrol + 1))
      else
        upstream=$((upstream + 1))
      fi
    else
      kind="IN A FILE THAT IS NEITHER"; unexplained=$((unexplained + 1))
    fi
    echo "  $unit -> $rel:$(echo "$line" | cut -d: -f2,3) $(echo "$line" | grep -o -E '\[[^]]+\]$') | $kind"
  done < "$out/diagnostics.txt"
  echo "clang-tidy on commit $tip: ${#units[@]} translation units; diagnostics in the amendment's files: $mine;" \
       "in unchanged upstream files: $upstream; elsewhere: $unexplained; units not parsed: $unparsed;" \
       "in the comparison unit (upstream's own, untouched): $incontrol; logs in $out"
  [ "$mine" -eq 0 ] && [ "$unexplained" -eq 0 ] && [ "$unparsed" -eq 0 ]
}

case "${1:-}" in
  keep)    stage_keep ;;
  tidy)    stage_tidy ;;
  base)    stage_base ;;
  stock)   stage_stock ;;
  variant) stage_variant ;;
  all)     stage_base && stage_stock && stage_variant ;;
  patched) stage_stock && stage_variant ;;
  *) echo "usage: $0 keep | base | stock | variant | patched | all | tidy"; exit 2 ;;
esac
rc=$?
echo "##### stage ${1:-} ended with $rc at $(stamp) UTC"
exit $rc
