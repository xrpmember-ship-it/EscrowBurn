#!/usr/bin/env bash
# Run every automatic Beast suite and every gtest case in xrpl_tests.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/wsl_env.sh"
OUT="$HOME/xrpburn/test-logs"; mkdir -p "$OUT"
cd "$BUILD"
start=$(date +%s)
./xrpld --unittest --unittest-jobs 4 > "$OUT/all.log" 2>&1; rc=$?
echo "all Beast suites: exit $rc, $(( $(date +%s) - start )) s"
tail -3 "$OUT/all.log" | cut -c1-200
grep -n -E "#[0-9]+ failed|^failed:| had [0-9]+ failure" "$OUT/all.log" | head -40 | cut -c1-300
TESTS=$(find . -maxdepth 4 -type f -name xrpl_tests -perm -u+x | head -1)
start=$(date +%s)
"$TESTS" > "$OUT/gtest-all.log" 2>&1; rc2=$?
echo "all xrpl_tests gtest cases: exit $rc2, $(( $(date +%s) - start )) s"
grep -E "^\[  (PASSED|FAILED)  \]|^\[==========\]" "$OUT/gtest-all.log" | tail -8
df -h /mnt/c | tail -1
[ $rc -eq 0 ] && [ $rc2 -eq 0 ]
