#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/path_guard.sh
. "$ROOT_DIR/lib/path_guard.sh"

failures=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/keep"

assert_eq() {
  local label=$1 expected=$2 actual=$3
  if [[ $expected != "$actual" ]]; then
    printf 'not ok: %s\nexpected: %s\nactual: %s\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  else
    printf 'ok: %s\n' "$label"
  fi
}

assert_eq "dedupe and trim" "a:b:c" "$(path_guard_clean_path "a:b:a::c/")"
assert_eq "missing directories" "$tmp/gone" "$(path_guard_missing_dirs "$tmp/keep:$tmp/gone:$tmp/keep")"
assert_eq "raw count" "4" "$(path_guard_raw_count "a:b:a:c")"
cleaned=$(path_guard_clean_path "a:b:a:c")
assert_eq "clean count" "3" "$(path_guard_raw_count "$cleaned")"

PATH_BEFORE=$PATH
PATH="$tmp/keep:$tmp/keep"
path_guard_apply || true
assert_eq "apply dedupes" "$tmp/keep" "$PATH"
PATH=$PATH_BEFORE

python3 - "$ROOT_DIR/config/path_guard.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], 'rb') as handle:
    data = tomllib.load(handle)
assert data['dedupe'] is True
assert data['warn_missing'] is True
PY

assert_eq "cli print" "$tmp/keep" "$(PATH="$tmp/keep:$tmp/keep" "$ROOT_DIR/bin/path-guard" --config "$ROOT_DIR/config/path_guard.toml" --print)"

if PATH="$tmp/keep:$tmp/keep" "$ROOT_DIR/bin/path-guard" --config "$ROOT_DIR/config/path_guard.toml" --check --quiet; then
  printf 'not ok: check exits 1 on duplicates\n' >&2
  failures=$((failures + 1))
else
  printf 'ok: check exits 1 on duplicates\n'
fi

if [[ $failures -ne 0 ]]; then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all tests passed\n'
