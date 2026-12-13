#!/usr/bin/env bash
# The two checks of the project's CI that need no build, run on the source tree of the final
# commit: "check-rename" (.github/workflows/reusable-check-rename.yml) and "check-autogen"
# (.github/workflows/reusable-check-autogen.yml). CI runs each on a checkout and fails when
# `git status --porcelain` shows a change; here the tree is compared with an untouched copy.
# Input: final-dd183c5.tar next to this script (`git archive dd183c5`).
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
W="$HOME/xrpburn/ci-check"
rm -rf "$W"; mkdir -p "$W/orig" "$W/rename"
{
for d in orig rename; do tar -xf "$D/final-dd183c5.tar" -C "$W/$d"; done
echo "source tree: git archive dd183c5, sha256 of the tar $(sha256sum "$D/final-dd183c5.tar" | cut -c1-64)"
echo "tools: $(python3 --version 2>&1); $(cmake --version | head -1)"
echo "files in the tree: $(find "$W/orig" -type f | wc -l)"
echo
echo "=== check-rename ==="
cd "$W/rename"
for s in definitions copyright cmake binary namespace config include docs; do
  ./.github/scripts/rename/$s.sh . > "$W/rename-$s.out" 2>&1; rc=$?
  echo "$s.sh: exit $rc"; [ $rc -ne 0 ] && tail -5 "$W/rename-$s.out"
done
cd "$W"
diff -rq orig rename > "$W/rename.diff"; echo "files changed by the rename scripts: $(wc -l < "$W/rename.diff")"
head -20 "$W/rename.diff"
echo
echo "=== check-autogen ==="
bash "$D/wsl_ci_autogen.sh"
} 2>&1 | sed "s|$HOME|~|g" | tee "$HOME/xrpburn/ci-checks-dd183c5.log"
