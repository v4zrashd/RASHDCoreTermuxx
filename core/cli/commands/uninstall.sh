#!/data/data/com.termux/files/usr/bin/bash
# v4zcore uninstall — remove a module, specific tools, or V4Z Core itself.
#   v4zcore uninstall ai              -> remove all AI tools
#   v4zcore uninstall ai --claude     -> remove only Claude Code
#   v4zcore uninstall self            -> remove V4Z Core completely (asks first)

import "@/utils/log"
import "@/utils/colors"

uninstall_main() {
  if [[ $# -eq 0 ]]; then
    echo
    box "V4Z Core Uninstall"
    echo
    log_info "Usage: v4zcore uninstall <target> [--tool1 --tool2]"
    log_info "Usage: v4zcore uninstall self   (remove V4Z Core completely)"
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

  if [[ "$module_target" == "self" ]]; then
    _uninstall_self
    return 0
  fi

  if [[ -z "$module_target" ]]; then
    log_error "No target specified"
    echo "Run 'v4zcore uninstall' to see available targets"
    return 1
  fi

  if [[ ${#tool_flags[@]} -eq 0 ]]; then
    _uninstall_full_module "$module_target"
  else
    _uninstall_specific_tools "$module_target" "${tool_flags[@]}"
  fi
}

_uninstall_full_module() {
  local target="$1"
  case "$target" in
    lang)   import "@/modules/lang"; uninstall_lang ;;
    dev)    import "@/modules/dev"; uninstall_dev ;;
    editor) import "@/modules/editor"; uninstall_editor ;;
    db)     import "@/modules/db"; uninstall_db ;;
    ai)     import "@/modules/ai"; uninstall_ai ;;
    shell)  import "@/modules/shell"; uninstall_shell ;;
    npm)    import "@/modules/npm"; uninstall_npm ;;
    auto)   import "@/modules/auto"; uninstall_auto ;;
    ui)     import "@/modules/ui"; uninstall_ui ;;
    *)
      log_warn "Unknown uninstall target: $target"
      echo "Run 'v4zcore uninstall' to see available targets"
      ;;
  esac
}

_uninstall_specific_tools() {
  local module="$1"
  shift
  case "$module" in
    lang|dev|editor|db|ai|shell|npm|auto|ui) ;;
    *)
      log_warn "Unknown uninstall target: $module"
      return 1
      ;;
  esac
  import "@/tools/$module/all"
  local fn="_uninstall_${module}_tool"
  local removed_count=0 failed_count=0
  for tool in "$@"; do
    "$fn" "$tool"
    case $? in
      0) ((removed_count++)) ;;
      1) ((failed_count++)) ;;
      *) ;;
    esac
  done
  echo
  [ "$removed_count" -gt 0 ] && log_success "$removed_count tool(s) removed"
  [ "$failed_count" -gt 0 ] && log_warn "$failed_count tool(s) failed to remove"
  echo
}

_uninstall_self() {
  echo
  log_warn "This removes the v4zcore binary and the whole framework."
  log_info "Your notes stay in ~/.v4zcore/brain"
  echo
  read_confirm "Remove V4Z Core completely?" || {
    log_info "Cancelled."
    return 0
  }
  local cleanup="$CORE_CACHE/self-remove.sh"
  mkdir -p "$CORE_CACHE"
  cat > "$cleanup" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
sleep 1
rm -f "$PREFIX/bin/v4zcore"
rm -rf "$CORE_PATH"
echo "V4Z Core removed. Your notes are still in ~/.v4zcore/brain"
EOF
  chmod +x "$cleanup"
  log_info "Removing V4Z Core..."
  exec "$cleanup"
}
