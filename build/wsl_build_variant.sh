#!/usr/bin/env bash
# Build the test variant used for the 35-validator network, then run every unit test on it.
#   * assert=ON: the code's internal assertions are active (the stock Release build has them off).
#   * The fixed memory blocks xrpld reserves for ledger items are reduced from 40-60 MB to 2-3 MB
#     each, in the WSL copy only, so 35 validators fit in this machine's memory. Nothing else differs.
set -uo pipefail
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
bash "$D/wsl_sync.sh" || exit 1
H="$SRC/include/xrpl/shamap/SHAMapItem.h"
sed -i -E 's/megabytes\(std::size_t\((60|56)\)\)/megabytes(std::size_t(3))/; s/megabytes\(std::size_t\((46|40)\)\)/megabytes(std::size_t(2))/' "$H"
echo "slab sizes now:"; grep -n "megabytes" "$H"
diff -r -q "$SRC_WIN/include" "$SRC/include"; diff -r -q "$SRC_WIN/src" "$SRC/src"
cd "$BUILD" && cmake -Dassert=ON . > "$HOME/xrpburn/configure-variant.log" 2>&1 || { tail -20 "$HOME/xrpburn/configure-variant.log"; exit 1; }
grep -i "^assert" CMakeCache.txt
bash "$D/wsl_build.sh" 2 xrpl_tests xrpld | tail -12
[ "${PIPESTATUS[0]}" -eq 0 ] || exit 1
bash "$D/wsl_fulltest.sh" > "$HOME/xrpburn/fulltest-variant.out" 2>&1; rc=$?
grep -E "^all |tests total|PASSED|FAILED" "$HOME/xrpburn/fulltest-variant.out" | cut -c1-200
bash "$D/wsl_summary.sh"
exit $rc
