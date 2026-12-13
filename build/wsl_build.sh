#!/usr/bin/env bash
# Configure (if needed) and build the given targets. Usage: wsl_build.sh <jobs> <target>...
# Memory spikes in the WSL VM make Windows grow its page file on drive C:, where the WSL disk
# file also lives. When C: runs low the build is interrupted, waits for the space to come back,
# and resumes with one job fewer.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/wsl_env.sh"
JOBS="${1:-3}"; shift || true
LOG="$HOME/xrpburn/build.log"
cd "$BUILD"
if [ ! -f build.ninja ]; then
  cmake -G Ninja -DCMAKE_TOOLCHAIN_FILE:FILEPATH=build/generators/conan_toolchain.cmake \
    -DCMAKE_BUILD_TYPE=Release -Dxrpld=ON -Dtests=ON .. > "$HOME/xrpburn/configure.log" 2>&1
  rc=$?
  tail -25 "$HOME/xrpburn/configure.log"
  [ $rc -eq 0 ] || { echo "configure failed: $rc"; exit $rc; }
fi
TARGETS=()
for t in "$@"; do TARGETS+=(--target "$t"); done
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }
: > "$LOG"
rc=1
for attempt in 1 2 3 4 5 6; do
  echo "attempt $attempt with $JOBS jobs, C: free $(c_avail) MB, $(date -u +%H:%M:%S)"
  cmake --build . --parallel "$JOBS" "${TARGETS[@]}" >> "$LOG" 2>&1 &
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
  # Wait up to ten minutes for Windows to hand the space back.
  for i in $(seq 1 60); do [ "$(c_avail)" -ge 5000 ] && break; sleep 10; done
  [ "$(c_avail)" -ge 5000 ] || { echo "space did not come back: $(c_avail) MB"; break; }
  [ "$JOBS" -gt 1 ] && JOBS=$((JOBS - 1))
done
echo "build exit code: $rc at $(date -u +%H:%M:%S)"
# First errors are the useful ones.
grep -n -E "error:|Error |FAILED:|Killed|undefined reference" "$LOG" | head -40 | cut -c1-400
tail -5 "$LOG" | cut -c1-300
du -sh "$BUILD"
df -h "$HOME" | tail -1
df -h /mnt/c | tail -1
free -m | sed -n 2,3p
exit $rc
