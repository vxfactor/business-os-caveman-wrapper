#!/usr/bin/env bash
#
# caveman_wrapper.sh. pipe text through the caveman compressor with safe defaults.
#
# Caveman compresses prose to engineer-shorthand for token savings inside multi-step
# pipelines. Use it on handoff files (Layer 2 of skill chaining) where the next step
# only needs the shape of the previous step's output, not its full language.
#
# Source: https://github.com/juliusbrussee/caveman
#
# Usage:
#   caveman_wrapper.sh < input.txt > compressed.txt
#   cat profile.json | caveman_wrapper.sh > profile.cave
#
# What this script adds on top of plain `caveman`:
#   1. Detects whether caveman is installed; gives an actionable error if not.
#   2. Picks safe-default compression flags suited to pipeline handoff (not chat).
#   3. Streams stdin to stdout, so it composes cleanly with `|` and `<` shells.

set -euo pipefail

if ! command -v caveman >/dev/null 2>&1; then
  cat >&2 <<'EOF'
caveman is not installed.

Install from source:
    git clone https://github.com/juliusbrussee/caveman
    cd caveman && make install

Or via your language package manager if the upstream repo publishes one.
Then re-run this wrapper.
EOF
  exit 127
fi

# Default flags. Tune per your own use:
#   --level high       favor token savings over readability (good for pipeline handoff)
#   --preserve-json    keep JSON-shaped values readable on the other side
#
# If you find yourself wanting different defaults often, edit them here.
exec caveman --level high --preserve-json
