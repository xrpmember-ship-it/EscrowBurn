#!/usr/bin/env python3
"""Takes the compile commands of the named source files from a build tree and points them at the
same files in another source folder. Used to run clang-tidy on the source of one commit with the
compile commands of the build of another, when the two differ only in those files.

Usage: redirect_compile_commands.py <build tree> <source folder> <output file> <file>...
"""
import json
import sys

stock, src, dest, files = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
entries = json.load(open(stock + "/.build/compile_commands.json"))
picked = []
for rel in files:
    hit = [e for e in entries if e["file"] == stock + "/" + rel]
    if len(hit) != 1:
        sys.exit("%s: %d compile commands in the build tree" % (rel, len(hit)))
    entry = dict(hit[0])
    entry["command"] = entry["command"].replace(stock + "/" + rel, src + "/" + rel)
    entry["file"] = src + "/" + rel
    picked.append(entry)
json.dump(picked, open(dest, "w"), indent=1)
print("compile commands taken from the build tree: %d" % len(picked))
