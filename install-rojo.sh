#!/usr/bin/env bash
set -euo pipefail
version=7.7.0
if [[ "$(uname -s)" != Linux || "$(uname -m)" != x86_64 ]]; then
  echo "This installer targets Linux x86_64." >&2
  exit 1
fi
for cmd in curl unzip install mktemp; do
  command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }
done
if [[ -x "$HOME/.local/bin/rojo" ]]; then
  "$HOME/.local/bin/rojo" --version
  exit 0
fi
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl --fail --location --retry 2 "https://github.com/rojo-rbx/rojo/releases/download/v$version/rojo-$version-linux-x86_64.zip" -o "$tmp/rojo.zip"
unzip -q "$tmp/rojo.zip" -d "$tmp"
mkdir -p "$HOME/.local/bin"
install -m 0755 "$tmp/rojo" "$HOME/.local/bin/rojo"
"$HOME/.local/bin/rojo" --version
