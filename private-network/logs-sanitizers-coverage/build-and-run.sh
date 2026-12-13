#!/usr/bin/env bash
# Sanitizer and coverage run for the amendment's code.
#
# A whole-server sanitizer build needs every dependency rebuilt with instrumentation, which does
# not fit on this machine. Instead the translation units that matter are compiled a second time
# with AddressSanitizer and UndefinedBehaviorSanitizer into a separate folder, and the unit-test
# binary is linked again with those objects placed ahead of the libraries, so they are the ones
# used. Nothing in the normal build folder is changed. The four production files the amendment
# touches are also compiled for line and branch coverage (gcov).
#
# Usage: wsl_san.sh build <jobs> | run | cover
set -uo pipefail
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
# SAN_DIR: another folder for a second build; SAN_EXTRA: more compiler flags; NOCOV=1: no coverage
# objects; LINK_EXTRA: more linker flags.
SAN="${SAN_DIR:-$HOME/xrpburn/san}"; OBJ="$SAN/obj"
COV_FILES=(
  src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp
  src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp
  src/libxrpl/tx/invariants/InvariantCheck.cpp
  src/libxrpl/protocol/BurnedEscrowAccounts.cpp
)
SUITES="xrpl.app.EscrowBurn,xrpl.app.Escrow,xrpl.app.EscrowToken,xrpl.app.EscrowSmart,xrpl.app.Batch,xrpl.app.InvariantsMisc,xrpl.app.InvariantsEscrowNFT,xrpl.app.InvariantsMPT,xrpl.app.InvariantsTrustLine,xrpl.app.Sponsor"
case "${1:-}" in
build)
  JOBS="${2:-3}"
  mkdir -p "$OBJ"
  cd "$SRC"
  { ls src/libxrpl/tx/transactors/escrow/*.cpp src/libxrpl/tx/invariants/*.cpp src/libxrpl/tx/*.cpp \
       src/libxrpl/ledger/helpers/*.cpp src/libxrpl/protocol/BurnedEscrowAccounts.cpp \
       src/test/app/EscrowBurn_test.cpp src/test/app/Escrow_test.cpp src/test/app/EscrowToken_test.cpp \
       src/test/app/EscrowSmart_test.cpp src/test/app/Batch_test.cpp src/test/jtx/impl/escrow.cpp \
       src/test/jtx/impl/batch.cpp; } 2>/dev/null | sort -u > "$SAN/files.txt"
  echo "translation units to instrument: $(wc -l < "$SAN/files.txt")"
  [ "${NOCOV:-0}" = 1 ] && COV_FILES=()
  SAN_EXTRA="${SAN_EXTRA:-}" python3 - "$BUILD/compile_commands.json" "$SRC" "$OBJ" "$SAN/files.txt" "$SAN" "${COV_FILES[@]}" <<'EOF'
import json, os, shlex, sys
cc, src, obj, listing, san = sys.argv[1:6]
cover = set(sys.argv[6:])
want = [l.strip() for l in open(listing) if l.strip()]
by_file = {os.path.relpath(e["file"], src): e for e in json.load(open(cc))}
cmds, mapping, missing = [], {}, []
for f in want:
    e = by_file.get(f)
    if not e:
        missing.append(f); continue
    args = shlex.split(e["command"])
    out = args[args.index("-o") + 1]
    new = os.path.join(obj, f.replace("/", "_") + ".o")
    args[args.index("-o") + 1] = new
    extra = ["-fsanitize=address,undefined", "-fno-omit-frame-pointer", "-g1"] + os.environ.get("SAN_EXTRA", "").split()
    if f in cover:
        extra += ["--coverage", "-O0"]
    args = [a for a in args if not (f in cover and a in ("-O2", "-O3"))] + extra
    cmds.append((e["directory"], args))
    mapping[os.path.normpath(os.path.join(e["directory"], out))] = new
print("not in the build:", missing)
with open(os.path.join(san, "compile.sh"), "w") as fh:
    for d, args in cmds:
        fh.write("cd " + shlex.quote(d) + " && " + " ".join(shlex.quote(a) for a in args) + "\n")
json.dump(mapping, open(os.path.join(san, "mapping.json"), "w"), indent=1)
print("commands:", len(cmds))
EOF
  if [ "${RELINK:-0}" != 1 ]; then
  start=$(date +%s)
  xargs -P "$JOBS" -d '\n' -I{} bash -c '{}' < "$SAN/compile.sh" > "$SAN/compile.log" 2>&1; rc=$?
  echo "compiled in $(( $(date +%s) - start )) s, exit $rc, objects: $(ls "$OBJ"/*.o 2>/dev/null | wc -l)"
  grep -n "error" "$SAN/compile.log" | head -10 | cut -c1-300
  [ $rc -eq 0 ] || exit 1
  fi
  cd "$BUILD"
  ninja -t commands xrpld | tail -1 > "$SAN/link-original.sh"
  LINK_EXTRA="${LINK_EXTRA:-}" python3 - "$SAN" "$BUILD" <<'EOF'
import json, os, shlex, sys
san, build = sys.argv[1:3]
mapping = json.load(open(os.path.join(san, "mapping.json")))
line = open(os.path.join(san, "link-original.sh")).read().strip()
# The line is ": && <link command> && :"; take the link command.
link = next(p for p in line.split(" && ") if "g++" in p.split()[0])
args = shlex.split(link)
used, out = set(), []
for a in args:
    full = os.path.normpath(os.path.join(build, a))
    if full in mapping:
        out.append(mapping[full]); used.add(full)
    else:
        out.append(a)
extra = [v for k, v in mapping.items() if k not in used]   # objects that live inside the libraries
first = next(i for i, a in enumerate(out) if a.endswith(".o"))
out[first:first] = extra
o = out.index("-o")
out[o + 1] = os.path.join(san, "xrpld-san")
out += ["-fsanitize=address,undefined", "--coverage"] + os.environ.get("LINK_EXTRA", "").split()
open(os.path.join(san, "link.sh"), "w").write("cd " + shlex.quote(build) + " && " + " ".join(shlex.quote(a) for a in out) + "\n")
print("objects replaced on the link line:", len(used), "; added ahead of the libraries:", len(extra))
EOF
  start=$(date +%s)
  bash "$SAN/link.sh" > "$SAN/link.log" 2>&1; rc=$?
  echo "linked in $(( $(date +%s) - start )) s, exit $rc"; tail -5 "$SAN/link.log" | cut -c1-300
  ls -la "$SAN/xrpld-san" | cut -c24-; du -sh "$SAN"; df -h /mnt/c | tail -1
  exit $rc
  ;;
run)
  cd "$SAN"
  rm -f "$OBJ"/*.gcda
  export ASAN_OPTIONS="detect_leaks=1:halt_on_error=1:abort_on_error=0:detect_stack_use_after_return=0"
  export UBSAN_OPTIONS="print_stacktrace=1:halt_on_error=0"
  start=$(date +%s)
  ./xrpld-san --unittest="$SUITES" > "$SAN/run.log" 2>&1; rc=$?
  echo "exit $rc in $(( $(date +%s) - start )) s"
  tail -2 "$SAN/run.log" | cut -c1-200
  grep -E " had [0-9]+ failures?\." "$SAN/run.log" | cut -c1-120
  echo "sanitizer reports: $(grep -c "runtime error:" "$SAN/run.log") undefined-behaviour, $(grep -c "ERROR: AddressSanitizer" "$SAN/run.log") address, $(grep -c "ERROR: LeakSanitizer" "$SAN/run.log") leak"
  grep -n "runtime error:\|ERROR: AddressSanitizer\|ERROR: LeakSanitizer\|SUMMARY:" "$SAN/run.log" | head -20 | cut -c1-300
  ;;
cover)
  cd "$OBJ"
  for f in "${COV_FILES[@]}"; do
    o="$OBJ/$(echo "$f" | tr / _).o"
    gcov -b -c -o "$o" "$SRC/$f" > "$SAN/gcov-$(basename "$f").txt" 2>&1
    grep -A4 "File '$SRC/$f'" "$SAN/gcov-$(basename "$f").txt" | cut -c1-200
  done
  mkdir -p "$SAN/gcov"; mv "$OBJ"/*.gcov "$SAN/gcov/" 2>/dev/null
  ls "$SAN/gcov" | grep -E "EscrowFinish|EscrowCancel|InvariantCheck.cpp|BurnedEscrowAccounts.cpp"
  ;;
esac
