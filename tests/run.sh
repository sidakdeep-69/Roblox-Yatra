#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
runtime="${LUA:-lua5.4}"
for spec in tests/*.spec.lua; do
    echo "Running $spec"
    "$runtime" "$spec"
done
