#!/usr/bin/env bash
# "check-autogen" of the project's CI on the final commit; called by wsl_ci_checks.sh, which
# unpacks the untouched copy. The test machine has no python3-venv package, so the virtual
# environment is made without pip and pip is taken from PyPI as a wheel (its SHA-256 is checked
# against the one PyPI publishes). After that the steps are CI's own: install requirements.txt
# (hash-pinned by the project), run the code_gen target, compare with the committed files.
D="$(dirname "${BASH_SOURCE[0]}")"
source "$D/wsl_env.sh"
W="$HOME/xrpburn/ci-check"
rm -rf "$W/autogen"; mkdir -p "$W/autogen" "$W/pip"
tar -xf "$D/final-dd183c5.tar" -C "$W/autogen"
cd "$W/pip"
python3 - <<'EOF'
import json, urllib.request, hashlib
d = json.load(urllib.request.urlopen("https://pypi.org/pypi/pip/json"))
f = [u for u in d["urls"] if u["filename"].endswith("py3-none-any.whl")][0]
b = urllib.request.urlopen(f["url"]).read()
h = hashlib.sha256(b).hexdigest()
assert h == f["digests"]["sha256"], "hash mismatch"
open("pip.whl", "wb").write(b)
print("pip", d["info"]["version"], "sha256", h, "matches PyPI")
EOF
[ -f pip.whl ] || { echo "pip wheel not fetched"; exit 1; }
cd "$W/autogen"
python3 -m venv --without-pip .venv || exit 1
.venv/bin/python "$W/pip/pip.whl/pip" install --no-cache-dir -r cmake/scripts/codegen/requirements.txt > "$W/autogen-setup.out" 2>&1; rc=$?
echo "install requirements.txt: exit $rc"; tail -1 "$W/autogen-setup.out"
[ $rc -ne 0 ] && exit 1
cmake -S cmake/codegen -B build/codegen > "$W/autogen-configure.out" 2>&1; echo "configure: exit $?"
cmake --build build/codegen --target code_gen > "$W/autogen-gen.out" 2>&1; rc=$?; echo "code_gen: exit $rc"
tail -3 "$W/autogen-gen.out"
cd "$W"
# build/, .venv/ and __pycache__ are in the project's .gitignore, so CI's `git status` does not
# count them either.
diff -rq -x build -x .venv -x __pycache__ orig autogen > "$W/autogen.diff"
echo "files changed by code generation: $(wc -l < "$W/autogen.diff")"
head -20 "$W/autogen.diff"
echo "generated files in the commit: $(find orig/include/xrpl/protocol_autogen orig/src/tests/libxrpl/protocol_autogen -type f | wc -l)"
echo "of these, written again by this run: $(find autogen/include/xrpl/protocol_autogen autogen/src/tests/libxrpl/protocol_autogen -type f -newer "$W/pip/pip.whl" | wc -l)"
