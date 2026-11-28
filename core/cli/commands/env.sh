#!/data/data/com.termux/files/usr/bin/bash
# v4zcore env — manage variables in ~/.bashrc or ~/.zshrc.
# Values are typed hidden and never printed back.
#   v4zcore env set           add/update a variable
#   v4zcore env unset [NAME]  remove a variable
#   v4zcore env ls            list managed variable names (values hidden)

import "@/utils/log"
import "@/utils/colors"

_rc_file() {
  if [ -f "$HOME/.zshrc" ]; then
    echo "$HOME/.zshrc"
  else
    echo "$HOME/.bashrc"
  fi
}

_env_set() {
  local rc name value
  rc="$(_rc_file)"
  printf 'Variable name: '
  read -r name
  if ! printf '%s' "$name" | grep -Eq '^[A-Za-z_][A-Za-z0-9_]*$'; then
    log_error "Invalid variable name."
    return 1
  fi
  printf 'Value (hidden): '
  read -rs value
  echo
  touch "$rc"
  sed -i "/^export ${name}=.*# v4zcore\$/d" "$rc"
  local esc
  esc="$(printf '%s' "$value" | sed "s/'/'\\\\''/g")"
  printf "export %s='%s' # v4zcore\n" "$name" "$esc" >> "$rc"
  log_success "Set $name in $(basename "$rc"). Apply with:  source $(basename "$rc")"
}

_env_unset() {
  local rc name="${1:-}"
  rc="$(_rc_file)"
  if [ -z "$name" ]; then
    log_info "Variables managed by v4zcore in $(basename "$rc"):"
    grep '# v4zcore$' "$rc" 2>/dev/null | sed -E 's/^export ([A-Za-z_][A-Za-z0-9_]*)=.*/\1/' | nl -ba
    printf 'Variable name to remove: '
    read -r name
  fi
  if grep -q "^export ${name}=.*# v4zcore\$" "$rc" 2>/dev/null; then
    sed -i "/^export ${name}=.*# v4zcore\$/d" "$rc"
    log_success "Removed $name from $(basename "$rc")."
  else
    log_warn "$name is not managed by v4zcore (nothing removed)."
  fi
}

_env_ls() {
  local rc count
  rc="$(_rc_file)"
  log_info "Variables managed by v4zcore ($(basename "$rc")):"
  grep '# v4zcore$' "$rc" 2>/dev/null | sed -E 's/^export ([A-Za-z_][A-Za-z0-9_]*)=.*/\1=<redacted>/'
  count="$(grep -c '# v4zcore$' "$rc" 2>/dev/null || true)"
  echo -e "  ${DIM}${count} variable(s). Values stay hidden.${NC}"
}

env_main() {
  case "${1:-}" in
    set)   _env_set ;;
    unset) _env_unset "${2:-}" ;;
    ls)    _env_ls ;;
    *)
      echo "Usage:"
      echo "  v4zcore env set           add/update a variable (value typed hidden)"
      echo "  v4zcore env unset [NAME]  remove a variable"
      echo "  v4zcore env ls            list managed variables (values hidden)"
      ;;
  esac
}
