#!/usr/bin/env bash
# Install CMake, Conan and Ninja into ~/xrpburn/tools (no sudo), at the versions rippled's CI uses.
set -euo pipefail
T="$HOME/xrpburn/tools"
mkdir -p "$T/dl" "$T/bin"
cd "$T/dl"

fetch() { [ -s "$2" ] || curl -fL --retry 3 -o "$2" "$1"; }

fetch https://github.com/Kitware/CMake/releases/download/v4.4.3/cmake-4.4.3-linux-x86_64.tar.gz cmake.tgz
fetch https://github.com/conan-io/conan/releases/download/2.33.0/conan-2.33.0-linux-x86_64.tgz conan.tgz
fetch https://github.com/ninja-build/ninja/releases/download/v1.13.2/ninja-linux.zip ninja.zip
sha256sum cmake.tgz conan.tgz ninja.zip

[ -d "$T/cmake" ] || { mkdir "$T/cmake" && tar -xzf cmake.tgz -C "$T/cmake" --strip-components=1; }
[ -d "$T/conan" ] || { mkdir "$T/conan" && tar -xzf conan.tgz -C "$T/conan"; }
[ -x "$T/bin/ninja" ] || { python3 -c "import zipfile,sys; zipfile.ZipFile('ninja.zip').extractall('$T/bin')" && chmod +x "$T/bin/ninja"; }

ls "$T/conan" | head
export PATH="$T/cmake/bin:$T/conan/bin:$T/conan:$T/bin:$PATH"
cmake --version | head -1
conan --version
ninja --version
df -h ~ | tail -1
