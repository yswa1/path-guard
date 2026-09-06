# shellcheck shell=bash
# Shared helpers for cleaning PATH-like strings.

path_guard_clean_path() {
  local input=${1-${PATH-}}
  local -a entries=()
  local -a output=()
  local entry
  local -A seen=()
  local IFS=:

  read -r -a entries <<< "$input"
  for entry in "${entries[@]}"; do
    [[ -z $entry ]] && continue
    while [[ $entry == */ && $entry != / ]]; do
      entry=${entry%/}
    done
    [[ -n ${seen[$entry]-} ]] && continue
    seen[$entry]=1
    output+=("$entry")
  done
  (IFS=:; printf '%s\n' "${output[*]}")
}

path_guard_raw_count() {
  local input=${1-${PATH-}}
  local -a entries=()
  local IFS=:
  read -r -a entries <<< "$input"
  printf '%s\n' "${#entries[@]}"
}

path_guard_missing_dirs() {
  local input=${1-${PATH-}}
  local -a entries=()
  local entry
  local IFS=:
  read -r -a entries <<< "$input"
  for entry in "${entries[@]}"; do
    [[ -z $entry ]] && continue
    [[ -d $entry ]] || printf '%s\n' "$entry"
  done
}

path_guard_apply() {
  local cleaned
  cleaned=$(path_guard_clean_path "${PATH-}")
  if [[ $cleaned != "${PATH-}" ]]; then
    export PATH=$cleaned
    return 0
  fi
  return 1
}

path_guard_warn_missing() {
  local missing entry
  missing=$(path_guard_missing_dirs "${PATH-}")
  [[ -z $missing ]] && return 0
  while IFS= read -r entry; do
    printf 'path-guard: missing directory: %s\n' "$entry" >&2
  done <<< "$missing"
}

path_guard_duplicate_count() {
  local input=${1-${PATH-}}
  local raw clean cleaned
  raw=$(path_guard_raw_count "$input")
  cleaned=$(path_guard_clean_path "$input")
  clean=$(path_guard_raw_count "$cleaned")
  printf '%s\n' "$((raw - clean))"
}
