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
port="${1:-34872}"
if [[ ! "$port" =~ ^[1-9][0-9]{0,4}$ ]] || (( port > 65535 )); then
  echo "Use bash serve.sh [port], with a port from 1 to 65535." >&2
  exit 2
fi
echo "Connect Studio to 127.0.0.1:$port"
exec "$exe" serve default.project.json --address 127.0.0.1 --port "$port"
