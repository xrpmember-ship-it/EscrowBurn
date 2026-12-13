#!/usr/bin/env bash
# Shows whether a change to one source file changes the code the compiler produces for it.
# Compiles the old and the new version of the file with the exact command of the given build
# tree, both from standard input so that neither object file carries a file name or a
# modification time, and compares the two object files.
# Usage: wsl_compare_object.sh <build tree> <source file, relative> <old version of the file> [<new version>]
# Without a fourth argument the new version is the file in the build tree.
set -uo pipefail
TREE="${1:?build tree}"; REL="${2:?source file}"; OLD="${3:?old version of the file}"
NEW="${4:-$TREE/$REL}"
W="$(mktemp -d)"
python3 - "$TREE/.build/compile_commands.json" "$REL" > "$W/cmd" <<'PY'
import json, shlex, sys
for entry in json.load(open(sys.argv[1])):
    if entry["file"].endswith(sys.argv[2]):
        args = shlex.split(entry["command"])
        out = []
        skip = False
        for a in args:
            if skip:
                skip = False
                continue
            if a in ("-o", "-MF", "-MT"):
                skip = True
                continue
            if a in ("-c", "-MD") or a == entry["file"]:
                continue
            out.append(a)
        print(shlex.join(out))
        break
PY
[ -s "$W/cmd" ] || { echo "no compile command found for $REL"; exit 1; }
echo "compiler and flags: $(cut -c1-120 "$W/cmd") ..."
cd "$TREE/.build" || exit 1
for v in old new; do
  src="$OLD"; [ $v = new ] && src="$NEW"
  eval "$(cat "$W/cmd") -x c++ -c - -o '$W/$v.o'" < "$src" || { echo "compile of the $v version failed"; exit 1; }
  echo "$v: $(sha256sum "$W/$v.o" | cut -c1-64)  $(stat -c %s "$W/$v.o") bytes  ($(wc -l < "$src") source lines)"
done
if cmp -s "$W/old.o" "$W/new.o"; then
  echo "RESULT: the two object files are identical, byte for byte"
else
  echo "RESULT: the object files differ"
  objdump -d --no-show-raw-insn "$W/old.o" | sed '1,3d' > "$W/old.dis"
  objdump -d --no-show-raw-insn "$W/new.o" | sed '1,3d' > "$W/new.dis"
  strip --strip-debug -o "$W/old.nodebug.o" "$W/old.o"; strip --strip-debug -o "$W/new.nodebug.o" "$W/new.o"
  if cmp -s "$W/old.nodebug.o" "$W/new.nodebug.o"; then
    echo "without their debug information the two object files are identical, byte for byte:"
    echo "  $(sha256sum "$W/new.nodebug.o" | cut -c1-64)  $(stat -c %s "$W/new.nodebug.o") bytes"
  else
    echo "they also differ without their debug information"
  fi
  if cmp -s "$W/old.dis" "$W/new.dis"; then echo "the machine code is identical; only other sections differ"
  else echo "machine code lines that differ: $(diff "$W/old.dis" "$W/new.dis" | grep -c '^[<>]')"; diff "$W/old.dis" "$W/new.dis" | head -20 | cut -c1-160; fi
fi
rm -rf "$W"
