#!/usr/bin/env bash
# Summarize the full test run logs.
OUT="$HOME/xrpburn/test-logs"
echo "--- Beast summary:"
tail -2 "$OUT/all.log" | cut -c1-200
echo "suites with failures: $(grep -E " had [0-9]+ failures?\." "$OUT/all.log" | grep -vc " had 0 failures")"
grep -E " had [0-9]+ failures?\." "$OUT/all.log" | grep -v " had 0 failures" | head
echo "escrow and invariant suites:"
grep -E "xrpl\.(app|tx)\.(Escrow|Invariants)[A-Za-z_]* had" "$OUT/all.log" | cut -c1-120
echo "--- gtest:"
grep -E "SKIPPED|DISABLED|FAILED" "$OUT/gtest-all.log" | head -8
tail -4 "$OUT/gtest-all.log"
