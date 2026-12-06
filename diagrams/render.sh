#!/usr/bin/env bash
# Render the book's Mermaid diagrams to PNG (or SVG) with mermaid-cli, using the book's settings (mmdc-config.json).
# Usage: diagrams/render.sh [png|svg] [output directory]       (defaults: png, diagrams/out)
# Needs Node and a Chrome or Chromium that puppeteer can start; the first run downloads @mermaid-js/mermaid-cli.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
format=${1:-png}
out=${2:-$here/out}
mkdir -p "$out"
for src in "$here"/*.mmd; do
  name=$(basename "$src" .mmd)
  npx --yes @mermaid-js/mermaid-cli@12 -i "$src" -o "$out/$name.$format" -c "$here/mmdc-config.json" -b white -s 2 -q
  echo "$out/$name.$format"
done
