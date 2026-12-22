#!/data/data/com.termux/files/usr/bin/bash
# v4zcore reinstall — uninstall + install, for a module or specific tools.
#   v4zcore reinstall ai              -> reinstall all AI tools
#   v4zcore reinstall ai --claude     -> reinstall only Claude Code

import "@/utils/log"
import "@/utils/colors"

reinstall_main() {
  if [[ $# -eq 0 ]]; then
    echo
    box "V4Z Core Reinstall"
    echo
    log_info "Usage: v4zcore reinstall <target> [--tool1 --tool2]"
    echo
    log_info "Available targets: lang, dev, editor, db, ai, shell, npm"
    echo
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
    echo "Run 'v4zcore reinstall' to see available targets"
    return 1
  fi

  if [[ ${#tool_flags[@]} -eq 0 ]]; then
    _reinstall_full_module "$module_target"
  else
    _reinstall_specific_tools "$module_target" "${tool_flags[@]}"
  fi
}

_reinstall_full_module() {
  local target="$1"
  case "$target" in
    lang)   import "@/modules/lang"; reinstall_lang ;;
    dev)    import "@/modules/dev"; reinstall_dev ;;
    editor) import "@/modules/editor"; reinstall_editor ;;
    db)     import "@/modules/db"; reinstall_db ;;
    ai)     import "@/modules/ai"; reinstall_ai ;;
    shell)  import "@/modules/shell"; reinstall_shell ;;
    npm)    import "@/modules/npm"; reinstall_npm ;;
    auto)   import "@/modules/auto"; reinstall_auto ;;
    ui)     import "@/modules/ui"; reinstall_ui ;;
    *)
      log_warn "Unknown reinstall target: $target"
      echo "Run 'v4zcore reinstall' to see available targets"
      ;;
  esac
}

_reinstall_specific_tools() {
  local module="$1"
  shift
  case "$module" in
    lang|dev|editor|db|ai|shell|npm|auto|ui) ;;
    *)
      log_warn "Unknown reinstall target: $module"
      return 1
      ;;
  esac
  import "@/tools/$module/all"
  local fn="_reinstall_${module}_tool"
  local done_count=0 failed_count=0
  for tool in "$@"; do
    "$fn" "$tool"
    case $? in
      0) ((done_count++)) ;;
      1) ((failed_count++)) ;;
      *) ;;
    esac
  done
  echo
  [ "$done_count" -gt 0 ] && log_success "$done_count tool(s) reinstalled"
  [ "$failed_count" -gt 0 ] && log_warn "$failed_count tool(s) failed to reinstall"
  echo
}
