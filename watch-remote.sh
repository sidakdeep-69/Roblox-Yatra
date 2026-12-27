#!/usr/bin/env bash
# Optional. Pull only clean, fast-forward updates from your configured upstream.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
git rev-parse --is-inside-work-tree >/dev/null
git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' >/dev/null
while true; do
  if [[ -z "$(git status --porcelain)" ]]; then
    if ! git pull --ff-only; then
      echo "Pull failed. Check Git authentication or branch divergence." >&2
      exit 1
    fi
  else
    echo "Local changes present. Pausing sync until clean."
  fi
  sleep 20
done
