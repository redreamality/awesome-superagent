#!/usr/bin/env bash
# Static checks: bash -n and shellcheck (severity warning and above) on every shell script, sh -n on the /bin/sh
# wrappers, JSON that parses, YAML that parses, and executable bits on every script. Needs shellcheck, jq, python3.
set -uo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root" || exit 1
failed=0
mapfile -t bash_scripts < <(git ls-files '*.sh')
mapfile -t sh_scripts < <(git ls-files 'ch05/5.3-gh-agent/gh-agent' 'ch06/6.3-feishu/lark-bot')
for f in "${bash_scripts[@]}"; do bash -n "$f" || { echo "FAIL bash -n $f"; failed=1; }; done
for f in "${sh_scripts[@]}"; do sh -n "$f" || { echo "FAIL sh -n $f"; failed=1; }; done
shellcheck -S warning -x "${bash_scripts[@]}" "${sh_scripts[@]}" || failed=1
for f in $(git ls-files '*.json'); do
  jq -e . "$f" > /dev/null 2>&1 || { echo "FAIL invalid JSON: $f"; failed=1; }
done
python3 - "$(git ls-files '*.yml' '*.yaml' | tr '\n' ' ')" <<'EOF' || failed=1
import sys, yaml
bad = 0
for f in sys.argv[1].split():
    try:
        with open(f, encoding="utf-8") as fh:
            yaml.safe_load(fh)
    except Exception as e:
        print(f"FAIL invalid YAML: {f}: {e}"); bad = 1
sys.exit(bad)
EOF
for f in "${bash_scripts[@]}" "${sh_scripts[@]}" ch11/webhook-source/fake-hookq/hookq; do
  mode=$(git ls-files -s -- "$f" | cut -c1-6)
  [ "$mode" = 100755 ] || { echo "FAIL not executable in git: $f ($mode)"; failed=1; }
done
[ "$failed" = 0 ] && echo "lint: all checks passed"
exit "$failed"
