#!/usr/bin/env bash
# Run the project's pre-commit checks, by hand, on the files the amendment changes.
# Usage: wsl_lint.sh format | tidy | back
#   format: sync, then clang-format and the project's own style scripts, in the WSL copy
#   tidy:   clang-tidy on the changed translation units
#   back:   copy files that the tools changed back to the Windows clone
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/wsl_env.sh"
L="$HOME/xrpburn/tools/llvm"
CF="$L/clang-format/clang_format/data/bin/clang-format"
CT="$L/clang-tidy/clang_tidy/data/bin/clang-tidy"
CPP=(
  include/xrpl/protocol/BurnedEscrowAccounts.h
  src/libxrpl/protocol/BurnedEscrowAccounts.cpp
  src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp
  src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp
  src/libxrpl/tx/invariants/InvariantCheck.cpp
  include/xrpl/tx/invariants/InvariantCheck.h
  src/test/jtx/escrow.h
  src/test/jtx/impl/escrow.cpp
  src/test/app/EscrowBurn_test.cpp
  src/tests/libxrpl/protocol/BurnedEscrowAccounts.cpp
)
ALL=("${CPP[@]}" include/xrpl/protocol/detail/features.macro)
changed() { for f in "${ALL[@]}"; do cmp -s "$SRC/$f" "$SRC_WIN/$f" || echo "$f"; done; }

case "${1:-}" in
format)
  bash "$(dirname "${BASH_SOURCE[0]}")/wsl_sync.sh"
  cd "$SRC"
  echo "== clang-format $("$CF" --version)"
  "$CF" --style=file -i "${CPP[@]}"; echo "exit $?"
  for hook in fix_include_style fix_pragma_once check_doxygen_style fix_gtest_names; do
    files=("${CPP[@]}")
    [ $hook = fix_pragma_once ] && files=(include/xrpl/protocol/BurnedEscrowAccounts.h include/xrpl/tx/invariants/InvariantCheck.h src/test/jtx/escrow.h)
    echo "== $hook"; python3 "bin/pre-commit/$hook.py" "${files[@]}" 2>&1 | tail -30; echo "exit ${PIPESTATUS[0]}"
  done
  echo "== trailing whitespace"; grep -n -E '[[:space:]]+$' "${ALL[@]}" | head; echo "== missing final newline"
  for f in "${ALL[@]}"; do [ -n "$(tail -c1 "$f")" ] && echo "$f"; done
  echo "== files the tools changed"; changed
  for f in $(changed); do diff -u "$SRC_WIN/$f" "$SRC/$f" | head -150; done
  ;;
tidy)
  cd "$SRC"
  out="$HOME/xrpburn/tidy"; rm -rf "$out"; mkdir -p "$out"
  printf '%s\n' "${CPP[@]}" | grep '\.cpp$' | xargs -P 3 -I{} sh -c '
    f="{}"; o="'"$out"'/$(echo "$f" | tr / _).log"
    start=$(date +%s)
    "'"$CT"'" -p "'"$BUILD"'" --extra-arg=-Wno-unknown-warning-option --extra-arg=-Wno-unused-command-line-argument "$f" > "$o" 2>&1
    echo "$f: exit $? in $(( $(date +%s) - start ))s, $(grep -c -E "(warning|error):" "$o") diagnostics"'
  echo "== proof each file was parsed (suppressed warnings come from headers outside the project)"
  grep -H -E "warnings? generated|Suppressed|Error while processing|errors? generated" "$out"/*.log | sed "s#$out/##" | cut -c1-200
  echo "== diagnostics by check"
  cat "$out"/*.log | grep -E '(warning|error):' | sed -E 's/.*\[([^]]+)\]$/\1/' | sort | uniq -c | sort -rn | head -30
  echo "== diagnostics by file"
  cat "$out"/*.log | grep -E '(warning|error):' | cut -d: -f1 | sort | uniq -c | sort -rn | head -20
  ;;
back)
  for f in $(changed); do cp "$SRC/$f" "$SRC_WIN/$f" && echo "copied back $f"; done
  ;;
*) echo "usage: wsl_lint.sh format|tidy|back"; exit 2 ;;
esac
