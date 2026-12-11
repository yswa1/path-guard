#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
config=$tmp/path_guard.toml
printf 'dedupe = false\nwarn_missing = false\n' > "$config"
out=$(PATH="/alpha:/alpha" "$ROOT_DIR/bin/path-guard" --config "$config" --print)
if [[ $out != "/alpha:/alpha" ]]; then
  printf 'config default failed: %s\n' "$out" >&2
  exit 1
fi
printf 'config default ok\n'
