#!/usr/bin/env bash
# Set Conan up for the repository and build/download the dependencies (Release).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/wsl_env.sh"
LOG="$HOME/xrpburn/conan-install.log"
cd "$SRC"
./conan/init.sh
conan profile show 2>&1 | sed -n 1,25p
mkdir -p "$BUILD" && cd "$BUILD"
# Four jobs: WSL has about 7 GB of RAM.
set +e
conan install .. --output-folder . --build missing --settings build_type=Release \
  -c tools.build:jobs=4 > "$LOG" 2>&1
rc=$?
set -e
echo "conan install exit code: $rc"
grep -E "^[a-z0-9_.-]+/[^ ]+: (Building|Package '|Already installed|Downloaded)|ERROR|error:" "$LOG" | tail -60
tail -15 "$LOG"
df -h ~ | tail -1
du -sh "$CONAN_HOME" 2>/dev/null
exit $rc
