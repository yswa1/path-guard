# shellcheck shell=bash
# Source from ~/.profile after PATH is assembled.
_path_guard_dir=${PATH_GUARD_ROOT:-$HOME/.local/share/path-guard}
if [[ -r $_path_guard_dir/lib/path_guard.sh ]]; then
  # shellcheck source=../lib/path_guard.sh
  . "$_path_guard_dir/lib/path_guard.sh"
  path_guard_apply || true
  path_guard_warn_missing
fi
unset _path_guard_dir
