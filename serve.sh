#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if command -v rojo >/dev/null; then
  exe="$(command -v rojo)"
elif [[ -x "$HOME/.local/bin/rojo" ]]; then
  exe="$HOME/.local/bin/rojo"
else
  echo "Run bash install-rojo.sh first." >&2
  exit 1
fi
exec "$exe" serve default.project.json --address 127.0.0.1 --port 34872
