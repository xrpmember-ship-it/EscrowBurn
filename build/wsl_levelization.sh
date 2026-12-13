#!/usr/bin/env bash
# The project's module-dependency check: regenerate its results in the WSL copy and compare
# them with the committed ones.
source "$(dirname "${BASH_SOURCE[0]}")/wsl_env.sh"
cd "$SRC" || exit 1
cp -r .github/scripts/levelization/results /tmp/levelization-before
python3 .github/scripts/levelization/generate.py > /tmp/levelization.log 2>&1; echo "generate exit $?"; tail -3 /tmp/levelization.log
diff -r /tmp/levelization-before .github/scripts/levelization/results && echo "levelization results unchanged"
rm -rf /tmp/levelization-before
sed -n '1,40p' .github/workflows/reusable-check-rename.yml | grep -n "run:\|\.sh\|scripts" | head
