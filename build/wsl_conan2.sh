#!/usr/bin/env bash
# Second pass: build the two missing tool packages (grpc, protobuf) in Release instead of Debug.
# Stops if drive C: runs low, because the WSL disk file lives there.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/wsl_env.sh"
LOG="$HOME/xrpburn/conan-install2.log"
mkdir -p "$BUILD" && cd "$BUILD"
conan install .. --output-folder . --build missing --settings build_type=Release \
  --settings:build "grpc/*:build_type=Release" --settings:build "protobuf/*:build_type=Release" \
  -c tools.build:jobs=4 > "$LOG" 2>&1 &
pid=$!
while kill -0 $pid 2>/dev/null; do
  avail=$(df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9)
  if [ "$avail" -lt 2500 ]; then
    echo "drive C: down to ${avail} MB, stopping"; pkill -P $pid; kill $pid; pkill -f cc1plus; break
  fi
  sleep 20
done
wait $pid; rc=$?
echo "conan install exit code: $rc"
grep -E "^[a-zA-Z0-9_.+-]+/[^ ]+: Package '[0-9a-f]+' built|ERROR|No space" "$LOG" | tail -20 | cut -c1-200
tail -6 "$LOG" | cut -c1-200
# Temporary build folders are no longer needed once the packages exist.
[ $rc -eq 0 ] && conan cache clean "*" --build --source --download --temp > /dev/null 2>&1
du -sh "$CONAN_HOME"; df -h "$HOME" | tail -1; df -h /mnt/c | tail -1
ls "$BUILD/build/generators/conan_toolchain.cmake" 2>&1
exit $rc
