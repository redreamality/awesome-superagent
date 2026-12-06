#!/usr/bin/env bash
# 6.3.3: enable the Feishu Source in the superagent profile by uncommenting the sample's last two lines:
#   # - id: dsh-superagent-feishu        ->   - id: dsh-superagent-feishu
#   #   disabled: false                  ->     disabled: false
# Then restart (or start) the service: scripts/dsh-superagent restart
set -euo pipefail
target="${DSH_HOME:-$HOME/.dsh}/profiles/superagent/cordis.patch.yml"
[ -f "$target" ] || { echo "no $target; write the machine configuration first (ch05/5.4-install)" >&2; exit 1; }
if grep -q '^- id: dsh-superagent-feishu' "$target"; then
  echo "the Feishu Source is already enabled in $target"; exit 0
fi
grep -q '^# - id: dsh-superagent-feishu' "$target" || { echo "$target has no commented Feishu entry; add the two lines by hand" >&2; exit 1; }
cp "$target" "$target.bak"
sed -i.tmp -e 's/^# - id: dsh-superagent-feishu$/- id: dsh-superagent-feishu/' \
  -e '/^- id: dsh-superagent-feishu$/{n;s/^#   disabled: false$/  disabled: false/;}' "$target"
rm -f "$target.tmp"
tail -3 "$target"
echo "next: scripts/dsh-superagent restart   (or start, when it is not running)"
