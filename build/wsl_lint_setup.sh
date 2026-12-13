#!/usr/bin/env bash
# Fetch clang-format and clang-tidy as PyPI wheels (no pip here) and unpack them.
set -uo pipefail
T="$HOME/xrpburn/tools/llvm"; mkdir -p "$T/dl"; cd "$T"
fetch() { # <package> <version or empty for newest 23.x / newest>
  python3 - "$1" "${2:-}" <<'EOF'
import json, sys, urllib.request
pkg, want = sys.argv[1], sys.argv[2]
meta = json.load(urllib.request.urlopen(f"https://pypi.org/pypi/{pkg}/json"))
versions = sorted(meta["releases"], key=lambda v: [int(x) if x.isdigit() else 0 for x in v.split(".")])
print("available (last 6):", versions[-6:], file=sys.stderr)
version = want or versions[-1]
for f in meta["releases"][version]:
    n = f["filename"]
    if n.endswith(".whl") and "x86_64" in n and "manylinux" in n:
        print(f["url"], n, f["digests"]["sha256"]); break
EOF
}
for spec in "clang-format 23.1.3" "clang-tidy ${TIDY_VERSION:-}"; do
  set -- $spec
  read -r url name sha < <(fetch "$1" "${2:-}")
  echo "$1: $name"
  [ -f "dl/$name" ] || curl -sSL -o "dl/$name" "$url"
  echo "$sha  dl/$name" | sha256sum -c - || exit 1
  rm -rf "$1"; mkdir "$1"; python3 -m zipfile -e "dl/$name" "$1" > /dev/null
  find "$1" -path '*/bin/*' -type f -exec chmod +x {} \;
done
find . -path '*/bin/*' -type f | head
./clang-format/clang_format/data/bin/clang-format --version
./clang-tidy/clang_tidy/data/bin/clang-tidy --version | head -3
ls clang-tidy/clang_tidy/data/ ; ls clang-tidy/clang_tidy/data/lib 2>/dev/null | head
du -sh "$T"
