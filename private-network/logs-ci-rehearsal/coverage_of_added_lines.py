"""Coverage of the lines the amendment added, from the rehearsal's Cobertura report.

usage: ci_coverage.py <coverage.xml> <git clone> <base commit> <final commit>
Prints, for every production file the amendment touches, the whole-file line
coverage and the added lines that the report marks as executable, with the
ones no test executed listed with their source text.
"""
import re, subprocess, sys
import xml.etree.ElementTree as ET

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
XML, CLONE, BASE, TIP = sys.argv[1:5]


def git(*a):
    return subprocess.run(["git", "-C", CLONE] + list(a), capture_output=True, text=True, encoding="utf-8", check=True).stdout


files = [f for f in git("diff", "--name-only", BASE, TIP).split() if re.search(r"\.(cpp|h|ipp)$", f)]
added = {}
for f in files:
    lines = set()
    for m in re.finditer(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@", git("diff", "-U0", BASE, TIP, "--", f), re.M):
        start, n = int(m.group(1)), int(m.group(2) or 1)
        lines.update(range(start, start + n))
    added[f] = lines

cov = {}
head = None
for ev, el in ET.iterparse(XML, events=("start", "end")):
    if ev == "start" and el.tag == "coverage":
        head = dict(el.attrib)
    if ev == "end" and el.tag == "class":
        name = el.attrib["filename"].replace("\\", "/")
        for f in files:
            if name == f or name.endswith("/" + f):
                d = cov.setdefault(f, {})
                for ln in el.iter("line"):
                    n = int(ln.attrib["number"])
                    d[n] = max(d.get(n, 0), int(ln.attrib["hits"]))
        el.clear()

print("report totals: lines-covered=%s lines-valid=%s line-rate=%s branch-rate=%s" % (
    head.get("lines-covered"), head.get("lines-valid"), head.get("line-rate"), head.get("branch-rate")))
for f in files:
    d = cov.get(f)
    if d is None:
        print("\n%s\n   not in the coverage report (added lines: %d)" % (f, len(added[f])))
        continue
    hit = sum(1 for h in d.values() if h)
    a = sorted(n for n in added[f] if n in d)
    miss = [n for n in a if d[n] == 0]
    print("\n%s\n   whole file: %d of %d lines executed (%.1f%%)" % (f, hit, len(d), 100.0 * hit / max(1, len(d))))
    print("   added lines: %d in the diff, %d executable, %d executed, %d not executed" % (len(added[f]), len(a), len(a) - len(miss), len(miss)))
    if miss:
        src = git("show", "%s:%s" % (TIP, f)).splitlines()
        for n in miss:
            print("      %5d: %s" % (n, src[n - 1].rstrip()))
