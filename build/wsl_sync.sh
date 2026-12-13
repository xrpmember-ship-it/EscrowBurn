#!/usr/bin/env bash
# Mirror the Windows working tree into the WSL filesystem (builds on /mnt/c are very slow).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/wsl_env.sh"
mkdir -p "$SRC"
if command -v rsync >/dev/null; then
  rsync -a --delete --exclude '/.build' --exclude '/.git' "$SRC_WIN/" "$SRC/"
else
  # No rsync: replace everything except the build directory.
  find "$SRC" -mindepth 1 -maxdepth 1 ! -name .build -exec rm -rf {} +
  (cd "$SRC_WIN" && tar -cf - --exclude=./.build --exclude=./.git .) | (cd "$SRC" && tar -xf -)
fi
echo "synced: $(find "$SRC" -path "$SRC/.build" -prune -o -type f -print | wc -l) files"
grep -c $'\r' "$SRC/src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp" || true
