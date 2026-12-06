#!/usr/bin/env bash
# 5.4.2 steps (1)-(3): write the superagent profile's machine configuration.
# Usage: write-profile.sh <absolute stateDir>     e.g. write-profile.sh "$HOME/.dsh/state/superagent"
# Copies profile.cordis.patch.yml (the prototype's examples/profile.cordis.patch.yml) into the profile, puts the
# state directory in place of its placeholder and checks that no <placeholder> is left. An existing file is kept as .bak.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
state_dir=${1:?usage: write-profile.sh <absolute stateDir>}
case $state_dir in
  /*) ;;
  *) echo "stateDir must be an absolute path starting with /, not $state_dir (~ is not expanded there either)" >&2; exit 1 ;;
esac
target="${DSH_HOME:-$HOME/.dsh}/profiles/superagent/cordis.patch.yml"
[ -d "$(dirname "$target")" ] || { echo "no superagent profile at $(dirname "$target"); run the five install commands first" >&2; exit 1; }

[ -f "$target" ] && cp "$target" "$target.bak"
# The sample's stateDir line holds the only placeholder outside comments.
# The sample carries this repository's book markers as comments; they are left out of the profile.
grep -v -e '>>> book' -e '<<< book' "$here/profile.cordis.patch.yml" | sed "s|stateDir: <[^>]*>|stateDir: $state_dir|" > "$target"
if grep -v '^[[:space:]]*#' "$target" | grep -n '<[^>]*>'; then
  echo "placeholders are left in $target" >&2; exit 1
fi
grep -n stateDir "$target"
