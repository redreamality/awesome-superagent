#!/usr/bin/env bash
# 1.6.2 step (1): clone the prototype where you will keep it, at the commit the book was checked against.
# Usage: clone.sh [directory]     (default: ./dsh-superagent)
# The book's command is: git clone <this repository> dsh-superagent && cd dsh-superagent
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
dir=${1:-dsh-superagent}
"$here/../../scripts/fetch-prototype.sh" "$dir"
echo
echo "Next: cd $dir, start your coding agent there and send it the sentence in $here/prompt.txt."
echo "Stop it after it shows the plan; do not confirm (chapter 5 installs by hand)."
