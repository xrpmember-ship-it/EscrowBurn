#!/usr/bin/env bash
# Build the released server 3.4.1 from its tagged source: the version validators run today.
# Server only (no unit tests), stock Release configuration, its own source and build folders.
# Usage: wsl_build_release.sh plan            which dependency packages are already built
#        wsl_build_release.sh build <jobs>
set -uo pipefail
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
unset FORCE_XRPLD_VERSION   # the release takes its version from its own source
R="$HOME/xrpburn/rippled-341"; RB="$R/.build"
TAR="$D/../release-3.4.1.tar"
LOG="$HOME/xrpburn/build-341.log"
c_avail() { df --output=avail -BM /mnt/c | tail -1 | tr -dc 0-9; }
if [ ! -f "$R/CMakeLists.txt" ]; then
  mkdir -p "$R" && tar -xf "$TAR" -C "$R" || exit 1
  echo "extracted: $(find "$R" -type f | wc -l) files; EscrowBurn mentioned in $(grep -rl EscrowBurn "$R" | wc -l) files"
  grep -n "versionString =" "$R/src/libxrpl/protocol/BuildInfo.cpp"
fi
mkdir -p "$RB" && cd "$RB"
CONAN_ARGS=(.. --settings build_type=Release --settings:build "grpc/*:build_type=Release" --settings:build "protobuf/*:build_type=Release")
case "${1:-}" in
plan)
  for lock in with without; do
    [ $lock = without ] && mv ../conan.lock ../conan.lock.release 2>/dev/null
    echo "=== $lock the release's lock file"
    conan graph info "${CONAN_ARGS[@]}" 2> "$HOME/xrpburn/conan-plan-341-$lock.log" > "$HOME/xrpburn/conan-plan-341-$lock.out"
    echo "exit $?"
    python3 - "$HOME/xrpburn/conan-plan-341-$lock.out" <<'EOF'
import re, sys
text = open(sys.argv[1]).read()
ref = None
for line in text.splitlines():
    m = re.match(r"^\s{2}(\S+/\S+?)(#\S+)?:\s*$", line)
    if m:
        ref = m.group(1)
    m = re.match(r"^\s+binary: (\S+)", line)
    if m and ref and m.group(1) not in ("Cache", "Skip", "None"):
        print("  ", ref, "->", m.group(1))
EOF
    tail -4 "$HOME/xrpburn/conan-plan-341-$lock.log" | cut -c1-240
    [ $lock = without ] && mv ../conan.lock.release ../conan.lock 2>/dev/null
  done
  ;;
build)
  JOBS="${2:-3}"
  [ "${NOLOCK:-0}" = 1 ] && mv ../conan.lock ../conan.lock.release 2>/dev/null
  if [ ! -f build/generators/conan_toolchain.cmake ]; then
    conan install "${CONAN_ARGS[@]}" --output-folder . --build missing -c tools.build:jobs=4 > "$HOME/xrpburn/conan-install-341.log" 2>&1
    rc=$?; tail -3 "$HOME/xrpburn/conan-install-341.log" | cut -c1-200
    [ $rc -eq 0 ] || { grep -n "ERROR" "$HOME/xrpburn/conan-install-341.log" | head -10 | cut -c1-300; echo "conan install failed: $rc"; exit $rc; }
  fi
  if [ ! -f build.ninja ]; then
    cmake -G Ninja -DCMAKE_TOOLCHAIN_FILE:FILEPATH=build/generators/conan_toolchain.cmake \
      -DCMAKE_BUILD_TYPE=Release -Dxrpld=ON -Dtests=OFF .. > "$HOME/xrpburn/configure-341.log" 2>&1
    rc=$?; tail -4 "$HOME/xrpburn/configure-341.log"
    [ $rc -eq 0 ] || { grep -n "Error" -A6 "$HOME/xrpburn/configure-341.log" | head -30; echo "configure failed: $rc"; exit $rc; }
  fi
  : > "$LOG"
  echo "building with $JOBS jobs, C: free $(c_avail) MB, $(date -u +%H:%M:%S)"
  cmake --build . --parallel "$JOBS" --target xrpld >> "$LOG" 2>&1; rc=$?
  echo "build exit code: $rc at $(date -u +%H:%M:%S)"
  grep -n -E "error:|Error |FAILED:|Killed|undefined reference" "$LOG" | head -20 | cut -c1-300
  tail -3 "$LOG" | cut -c1-200
  if [ $rc -eq 0 ]; then
    bin=$(find . -maxdepth 2 -type f \( -name xrpld -o -name rippled \) -perm -u+x | head -1)
    cp "$bin" "$HOME/xrpburn/xrpld-341" && strip "$HOME/xrpburn/xrpld-341"
    ls -la "$HOME/xrpburn/xrpld-341" | cut -c24-
    "$HOME/xrpburn/xrpld-341" --version
    echo "knows EscrowBurn: $(grep -c EscrowBurn "$HOME/xrpburn/xrpld-341")"
  fi
  du -sh "$RB"; du -sh "$CONAN_HOME"; df -h /mnt/c | tail -1
  exit $rc
  ;;
esac
