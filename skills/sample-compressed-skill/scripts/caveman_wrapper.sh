#!/usr/bin/env bash
#
# caveman_wrapper.sh (per-skill copy)
#
# Same as the top-level wrapper. Lives inside the skill so the skill stays
# self-contained when shared.

set -euo pipefail

if ! command -v caveman >/dev/null 2>&1; then
  echo "caveman not installed. See https://github.com/juliusbrussee/caveman" >&2
  exit 127
fi

exec caveman --level high --preserve-json
