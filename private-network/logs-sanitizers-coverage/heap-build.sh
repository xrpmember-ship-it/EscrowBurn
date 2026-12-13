#!/usr/bin/env bash
# Second sanitizer build for the one suite the first cannot finish (xrpl.app.EscrowToken): the same
# translation units with AddressSanitizer's stack checks left out (--param asan-stack=0), so that
# the upstream case that throws inside a coroutine leaves no stale stack markings. Heap checks
# (overflow, use after free, leaks) and all undefined-behaviour checks stay on.
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
export SAN_DIR="$HOME/xrpburn/san-heap" SAN_EXTRA="--param asan-stack=0" NOCOV=1 LINK_EXTRA="-Wl,--strip-debug"
ls -la "$BUILD/xrpld" | cut -c24-
bash "$D/wsl_san.sh" build 3 || exit 1
cd "$SAN_DIR"
export ASAN_OPTIONS="detect_leaks=1:halt_on_error=1:abort_on_error=0:detect_stack_use_after_return=0"
export UBSAN_OPTIONS="print_stacktrace=1:halt_on_error=0"
for part in "xrpl.app.EscrowToken" "xrpl.app.EscrowBurn,xrpl.app.Escrow,xrpl.app.EscrowSmart,xrpl.app.Batch"; do
  log="run-$(echo "$part" | cut -d, -f1 | cut -d. -f3).log"
  start=$(date +%s); ./xrpld-san --unittest="$part" > "$log" 2>&1; rc=$?
  echo "$part: exit $rc in $(( $(date +%s) - start )) s"
  grep -E " had [0-9]+ failures?\." "$log" | cut -c1-120; tail -1 "$log" | cut -c1-200
  echo "sanitizer reports: $(grep -c "runtime error:" "$log") undefined-behaviour, $(grep -c "ERROR: AddressSanitizer" "$log") address, $(grep -c "ERROR: LeakSanitizer" "$log") leak; false-positive warnings: $(grep -c "False positive error reports may follow" "$log")"
  grep -n "SUMMARY:" "$log" | head -5 | cut -c1-260
done
du -sh "$SAN_DIR"; df -h /mnt/c | tail -1
