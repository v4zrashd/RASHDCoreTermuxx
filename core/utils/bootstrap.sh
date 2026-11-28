#!/data/data/com.termux/files/usr/bin/bash
# import() — load a framework file once, using the @/ alias.
#   import "@/utils/log"   ->  $CORE_PATH/utils/log.sh
# Re-importing the same file is a no-op.

[[ -n "${__V4Z_BOOTSTRAP_LOADED:-}" ]] && return
__V4Z_BOOTSTRAP_LOADED=1

declare -A __V4Z_IMPORTED

import() {
  local path="${1//@/$CORE_PATH}.sh"
  if [ -n "${__V4Z_IMPORTED[$path]:-}" ]; then
    return 0
  fi
  if [ ! -f "$path" ]; then
    echo "v4zcore: import error: $path not found" >&2
    exit 1
  fi
  __V4Z_IMPORTED[$path]=1
  # shellcheck disable=SC1090
  source "$path"
}
