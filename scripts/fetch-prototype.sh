#!/usr/bin/env bash
# Clone the dsh-superagent prototype at the commit this repository pins (upstream.lock), and check its tree.
#
# Usage: scripts/fetch-prototype.sh [directory]      (default: ./dsh-superagent)
# An existing clone in that directory is reused: the script fetches and checks out the pinned commit.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
lock() { sed -n "s/^$1=//p" "$root/upstream.lock"; }
url=$(lock PROTOTYPE_URL)
commit=$(lock PROTOTYPE_COMMIT)
tree=$(lock PROTOTYPE_TREE)
dir=${1:-dsh-superagent}

if [ -d "$dir/.git" ]; then
  git -C "$dir" fetch --quiet origin
else
  git clone --quiet "$url" "$dir"
fi
git -C "$dir" -c advice.detachedHead=false checkout --quiet "$commit"

actual=$(git -C "$dir" rev-parse "HEAD^{tree}")
if [ "$actual" != "$tree" ]; then
  echo "The prototype at $commit has tree $actual, not $tree as upstream.lock says." >&2
  echo "The upstream history may have changed; compare it with the book before you go on." >&2
  exit 1
fi
echo "dsh-superagent prototype at ${commit:0:7} (tree ${tree:0:7}) in $dir"
