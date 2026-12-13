#!/usr/bin/env bash
# Build the server from the upstream base commit 4d9c957, which does not contain the amendment.
# Stock Release configuration, server only (no unit tests). Its own source and build folders,
# so the builds of the amendment are left as they are.
# Usage: wsl_build_base.sh <jobs>
set -uo pipefail
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
export FORCE_XRPLD_VERSION="0.0.0-base+4d9c957"
JOBS="${1:-3}"
BASE="$HOME/xrpburn/rippled-base"; BB="$BASE/.build"
TAR="$D/../base-4d9c957.tar"
LOG="$HOME/xrpburn/build-base.log"
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }
if [ ! -f "$BASE/CMakeLists.txt" ]; then
  mkdir -p "$BASE" && tar -xf "$TAR" -C "$BASE" || exit 1
  echo "extracted: $(find "$BASE" -type f | wc -l) files; EscrowBurn mentioned in $(grep -rl EscrowBurn "$BASE" | wc -l) files"
fi
mkdir -p "$BB" && cd "$BB"
if [ ! -f build/generators/conan_toolchain.cmake ]; then
  conan install .. --output-folder . --build missing --settings build_type=Release \
    --settings:build "grpc/*:build_type=Release" --settings:build "protobuf/*:build_type=Release" \
    -c tools.build:jobs=4 > "$HOME/xrpburn/conan-install-base.log" 2>&1
  rc=$?; tail -3 "$HOME/xrpburn/conan-install-base.log" | cut -c1-200
  [ $rc -eq 0 ] || { echo "conan install failed: $rc"; exit $rc; }
fi
if [ ! -f build.ninja ]; then
  cmake -G Ninja -DCMAKE_TOOLCHAIN_FILE:FILEPATH=build/generators/conan_toolchain.cmake \
    -DCMAKE_BUILD_TYPE=Release -Dxrpld=ON -Dtests=OFF .. > "$HOME/xrpburn/configure-base.log" 2>&1
  rc=$?; tail -4 "$HOME/xrpburn/configure-base.log"
  [ $rc -eq 0 ] || { echo "configure failed: $rc"; exit $rc; }
fi
: > "$LOG"
rc=1
for attempt in 1 2 3 4 5 6; do
  echo "attempt $attempt with $JOBS jobs, C: free $(c_avail) MB, $(date -u +%H:%M:%S)"
  cmake --build . --parallel "$JOBS" --target xrpld >> "$LOG" 2>&1 &
  pid=$!
  tripped=0
  while kill -0 $pid 2>/dev/null; do
    if [ "$(c_avail)" -lt 1500 ]; then
      echo "drive C: down to $(c_avail) MB at $(date -u +%H:%M:%S), interrupting"
      tripped=1; pkill ninja; break
    fi
    sleep 10
  done
  wait $pid; rc=$?
  [ $tripped -eq 1 ] || break
  for i in $(seq 1 60); do [ "$(c_avail)" -ge 5000 ] && break; sleep 10; done
  [ "$(c_avail)" -ge 5000 ] || { echo "space did not come back: $(c_avail) MB"; break; }
  [ "$JOBS" -gt 1 ] && JOBS=$((JOBS - 1))
done
echo "build exit code: $rc at $(date -u +%H:%M:%S)"
grep -n -E "error:|Error |FAILED:|Killed|undefined reference" "$LOG" | head -20 | cut -c1-300
tail -3 "$LOG" | cut -c1-200
if [ $rc -eq 0 ]; then
  cp "$BB/xrpld" "$HOME/xrpburn/xrpld-base" && strip "$HOME/xrpburn/xrpld-base"
  ls -la "$HOME/xrpburn/xrpld-base" | cut -c24-
  "$HOME/xrpburn/xrpld-base" --version
  echo "knows EscrowBurn: $(grep -c EscrowBurn "$HOME/xrpburn/xrpld-base")"
fi
du -sh "$BB"; df -h /mnt/c | tail -1; free -m | sed -n 2,3p
exit $rc
