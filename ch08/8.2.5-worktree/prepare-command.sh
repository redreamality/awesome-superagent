#!/usr/bin/env bash
# 8.2.5 step (3): print the worktree prepare command of 8.2.2 with your local clone in place of /home/me/src/widgets.
# Usage: prepare-command.sh <absolute path of the target repository's local clone>
# Paste the output into Settings > Execution > Prepare command. Do not run it in a terminal: the prototype supplies
# the DSH_SUPERAGENT_* variables when it runs the command for a Ticket.
# The command is read from the book's block in README.md, so the two cannot drift apart.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
clone=${1:?usage: prepare-command.sh <absolute path of the local clone>}
case $clone in /*) ;; *) echo "give an absolute path, not $clone" >&2; exit 1 ;; esac
git -C "$clone" rev-parse --git-dir > /dev/null 2>&1 || { echo "$clone is not a Git repository" >&2; exit 1; }
sed -n '/>>> book 8.2.2#1/,/<<< book/p' "$here/README.md" | grep -v -e '^<!--' -e '^```' | sed "s|/home/me/src/widgets|$clone|g"
