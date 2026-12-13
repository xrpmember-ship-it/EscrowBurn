#!/usr/bin/env bash
# Coverage of the four production files the amendment touches, from the sanitizer run's main part,
# and of the lines the amendment added or changed in them.
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
SAN="$HOME/xrpburn/san"; OBJ="$SAN/obj"
PATCH="$D/../amendment.patch"
bash "$D/wsl_san.sh" cover 2>&1 | cut -c1-200
python3 - "$SAN/gcov" "$PATCH" "$SAN/coverage-of-changed-lines.txt" <<'EOF'
import os, re, sys
gdir, patch, out = sys.argv[1:4]
files = ["src/libxrpl/tx/transactors/escrow/EscrowFinish.cpp", "src/libxrpl/tx/transactors/escrow/EscrowCancel.cpp",
         "src/libxrpl/tx/invariants/InvariantCheck.cpp", "src/libxrpl/protocol/BurnedEscrowAccounts.cpp"]
# Lines each file gained in the amendment (new-file line numbers of "+" lines in the patch).
added, cur, n = {}, None, 0
for line in open(patch, errors="replace"):
    if line.startswith("+++ "):
        cur = line[6:].strip(); added.setdefault(cur, set()); continue
    m = re.match(r"@@ -\d+(?:,\d+)? \+(\d+)", line)
    if m: n = int(m.group(1)); continue
    if cur is None or line.startswith("---") or line.startswith("diff ") or line.startswith("index "): continue
    if line.startswith("+"): added[cur].add(n); n += 1
    elif line.startswith("-"): pass
    else: n += 1
report = []
for f in files:
    g = os.path.join(gdir, os.path.basename(f) + ".gcov")
    if not os.path.exists(g):
        report.append(f"{f}: no gcov file"); continue
    lines, branches = {}, {}
    last = None
    for l in open(g, errors="replace"):
        m = re.match(r"\s*([^:]+):\s*(\d+):(.*)", l)
        if m:
            cnt, no, text = m.group(1).strip(), int(m.group(2)), m.group(3)
            if no == 0: continue
            # A line can appear several times (template or inline instances); keep the best count.
            prev = lines.get(no)
            val = None if cnt == "-" else (0 if cnt.startswith("#") or cnt.startswith("=") else int(cnt.rstrip("*")))
            if prev is None or prev[0] is None or (val is not None and val > prev[0]):
                lines[no] = (val, text)
            last = no; continue
        m = re.match(r"branch\s+\d+\s+(taken (\d+)|never executed)(.*)", l)
        if m and last:
            taken = int(m.group(2)) if m.group(2) else 0
            fall = "(fallthrough)" in m.group(3) or "(throw)" in m.group(3)
            branches.setdefault(last, []).append((taken, "(throw)" in m.group(3)))
    exe = {k: v for k, v in lines.items() if v[0] is not None}
    hit = sum(1 for v in exe.values() if v[0] > 0)
    mine = sorted(k for k in added.get(f, ()) if k in exe)
    mine_hit = [k for k in mine if exe[k][0] > 0]
    report.append(f"{f}: executable lines {len(exe)}, executed {hit} ({100*hit/max(1,len(exe)):.1f}%); "
                  f"lines added by the amendment: {len(added.get(f, ()))}, of which executable {len(mine)}, executed {len(mine_hit)}")
    for k in mine:
        if exe[k][0] == 0:
            report.append(f"   NOT EXECUTED {k}: {exe[k][1].strip()[:110]}")
    # Branches on the amendment's lines, leaving out the compiler's exception edges.
    tot = nev = 0; detail = []
    for k in mine:
        bs = [b for b in branches.get(k, []) if not b[1]]
        for i, (taken, _) in enumerate(bs):
            tot += 1
            if taken == 0:
                nev += 1; detail.append(f"   branch never taken at {k} (#{i}): {exe[k][1].strip()[:100]}")
    report.append(f"   branches on those lines (exception edges left out): {tot}, never taken {nev}")
    report += detail
open(out, "w").write("\n".join(report) + "\n")
print("\n".join(report))
EOF
