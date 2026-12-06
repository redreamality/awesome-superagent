#!/usr/bin/env bash
# 13.4.1: print the hourly check prompt of the prototype's deployment guide with <checkout> filled in.
# Usage: hourly-prompt.sh <absolute path of the prototype checkout>
# The prompt is read from the book's block in README.md.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
checkout=${1:?usage: hourly-prompt.sh <absolute path of the prototype checkout>}
case $checkout in /*) ;; *) echo "give an absolute path, not $checkout" >&2; exit 1 ;; esac
[ -x "$checkout/scripts/dsh-superagent" ] || echo "warning: no scripts/dsh-superagent in $checkout" >&2
sed -n '/>>> book 13.4.1#1/,/<<< book/p' "$here/README.md" | grep -v -e '^<!--' -e '^```' | sed "s|<checkout>|$checkout|g"
