#!/usr/bin/env bash
# The sanitizer run in two parts.
#   main   every chosen suite except xrpl.app.EscrowToken; a report stops the run
#   token  xrpl.app.EscrowToken alone, continuing after a report. One upstream case in it throws
#          an exception on purpose inside a coroutine, which AddressSanitizer cannot follow in
#          this build (Boost is not built with sanitizer support), and it says so itself.
# The first attempt's log (everything in one run, stopped in EscrowToken) is kept as run-attempt1.log.
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
SAN="$HOME/xrpburn/san"; OBJ="$SAN/obj"
cd "$SAN"
[ -f run-attempt1.log ] || cp run.log run-attempt1.log
rm -f "$OBJ"/*.gcda
summary() {
  echo "exit $2 in $3 s"
  grep -E " had [0-9]+ failures?\." "$1" | cut -c1-120
  tail -2 "$1" | cut -c1-200
  echo "sanitizer reports: $(grep -c "runtime error:" "$1") undefined-behaviour, $(grep -c "ERROR: AddressSanitizer" "$1") address, $(grep -c "ERROR: LeakSanitizer" "$1") leak; warnings that false positives may follow: $(grep -c "False positive error reports may follow" "$1")"
  grep -n "SUMMARY:" "$1" | sort -t: -k3 | cut -d: -f2- | sort | uniq -c | cut -c1-260 | head -20
}
export UBSAN_OPTIONS="print_stacktrace=1:halt_on_error=0"
MAIN="xrpl.app.EscrowBurn,xrpl.app.Escrow,xrpl.app.EscrowSmart,xrpl.app.Batch,xrpl.app.InvariantsMisc,xrpl.app.InvariantsEscrowNFT,xrpl.app.InvariantsMPT,xrpl.app.InvariantsTrustLine,xrpl.app.Sponsor"
echo "##### main part"
export ASAN_OPTIONS="detect_leaks=1:halt_on_error=1:abort_on_error=0:detect_stack_use_after_return=0"
start=$(date +%s); ./xrpld-san --unittest="$MAIN" > run-main.log 2>&1; rc=$?
summary run-main.log $rc $(( $(date +%s) - start ))
echo "##### token part"
export ASAN_OPTIONS="detect_leaks=1:halt_on_error=0:abort_on_error=0:detect_stack_use_after_return=0"
start=$(date +%s); ./xrpld-san --unittest="xrpl.app.EscrowToken" > run-token.log 2>&1; rc=$?
summary run-token.log $rc $(( $(date +%s) - start ))
echo "--- test cases named just before each report in the token part"
grep -n "^xrpl.app\|ERROR: AddressSanitizer" run-token.log | grep -B1 "ERROR: AddressSanitizer" | grep -v "^--" | cut -c1-160 | head -40
ls "$OBJ"/*.gcda 2>/dev/null | wc -l
