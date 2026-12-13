#!/usr/bin/env bash
# Format, copy back, then lint. Prints only what matters.
D="$(dirname "${BASH_SOURCE[0]}")"
bash "$D/wsl_lint.sh" format 2>&1 | sed -n '1,/== files the tools changed/p;/^[-+][^-+]/p' | cut -c1-200 | head -80
bash "$D/wsl_lint.sh" back
bash "$D/wsl_lint.sh" tidy
grep -h -E '(warning|error):' -A 3 "$HOME"/xrpburn/tidy/*.log | cut -c1-230 | head -60
