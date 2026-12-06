#!/usr/bin/env bash
# 13.5.5: a consistent online backup of the state database with SQLite's .backup (safe while the service runs).
# Usage: backup.sh <stateDir> <backup file>
set -euo pipefail
state_dir=${1:?usage: backup.sh <stateDir> <backup file>}
backup=${2:?usage: backup.sh <stateDir> <backup file>}
command -v sqlite3 > /dev/null || { echo "sqlite3 is not installed" >&2; exit 1; }
[ -f "$state_dir/orchestrator.sqlite" ] || { echo "no $state_dir/orchestrator.sqlite" >&2; exit 1; }
[ -e "$backup" ] && { echo "$backup exists; choose a new file name" >&2; exit 1; }
mkdir -p "$(dirname "$backup")"
# The book's three lines, with <stateDir> and <backup file> filled in:
umask 077
sqlite3 "$state_dir/orchestrator.sqlite" ".backup '$backup'"
ls -l "$backup"
sqlite3 "$backup" 'PRAGMA integrity_check;'
