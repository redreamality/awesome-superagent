#!/usr/bin/env bash
# Install the repository's fake hookq as ~/.local/bin/hookq (a stand-in for the imaginary queue CLI of chapter 11).
# Its state lives in ~/.hookq; see ch11/webhook-source/fake-hookq/hookq for the commands it answers.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
command -v node > /dev/null || { echo "node is not installed" >&2; exit 1; }
mkdir -p ~/.local/bin
install -m 755 "$here/../webhook-source/fake-hookq/hookq" ~/.local/bin/hookq
echo "installed ~/.local/bin/hookq"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "note: ~/.local/bin is not on PATH in this shell" ;; esac
