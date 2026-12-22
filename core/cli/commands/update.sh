#!/data/data/com.termux/files/usr/bin/bash
# v4zcore update — update everything, a module, or specific tools.
#   v4zcore update                    -> pkg update/upgrade + installed npm tools
#   v4zcore update ai                 -> all installed AI tools
#   v4zcore update ai --claude        -> only Claude Code

import "@/utils/log"
import "@/utils/colors"
import "@/utils/banner"

update_main() {
  if [[ $# -eq 0 ]]; then
    _update_all
    return 0
  fi

  local module_target=""
  local -a tool_flags=()
  local arg
  for arg in "$@"; do
    if [[ "$arg" == --* ]]; then
      tool_flags+=("${arg#--}")
    elif [[ -z "$module_target" ]]; then
      module_target="$arg"
    fi
  done

  if [[ -z "$module_target" ]]; then
    log_error "No target specified"
    echo "Run 'v4zcore update' to update everything"
    return 1
  fi

  if [[ ${#tool_flags[@]} -eq 0 ]]; then
    _update_full_module "$module_target"
  else
    _update_specific_tools "$module_target" "${tool_flags[@]}"
  fi
}

_update_all() {
  banner
  log_info "Updating Termux package lists and installed packages..."
  run pkg update -y
  run pkg upgrade -y
  if command -v npm >/dev/null 2>&1; then
    import "@/tools/ai/all"
    import "@/tools/npm/all"
    log_info "Updating installed npm AI tools..."
    update_all_ai_tools
    log_info "Updating installed npm tools..."
    update_all_npm_tools
  fi
  log_success "Update finished."
}

_update_full_module() {
  local target="$1"
  case "$target" in
    lang)   import "@/modules/lang"; update_lang ;;
    dev)    import "@/modules/dev"; update_dev ;;
    editor) import "@/modules/editor"; update_editor ;;
    db)     import "@/modules/db"; update_db ;;
    ai)     import "@/modules/ai"; update_ai ;;
    shell)  import "@/modules/shell"; update_shell ;;
    npm)    import "@/modules/npm"; update_npm ;;
    auto)   import "@/modules/auto"; update_auto ;;
    ui)     import "@/modules/ui"; update_ui ;;
    *)
      log_warn "Unknown update target: $target"
      echo "Run 'v4zcore update' to update everything"
      ;;
  esac
}

_update_specific_tools() {
  local module="$1"
  shift
  case "$module" in
    lang|dev|editor|db|ai|shell|npm|auto|ui) ;;
    *)
      log_warn "Unknown update target: $module"
      return 1
      ;;
  esac
  import "@/tools/$module/all"
  local fn="_update_${module}_tool"
  local updated_count=0 failed_count=0
  for tool in "$@"; do
    "$fn" "$tool"
    case $? in
      0) ((updated_count++)) ;;
      1) ((failed_count++)) ;;
      *) ;;
    esac
  done
  echo
  [ "$updated_count" -gt 0 ] && log_success "$updated_count tool(s) updated"
  [ "$failed_count" -gt 0 ] && log_warn "$failed_count tool(s) failed to update"
  echo
}
