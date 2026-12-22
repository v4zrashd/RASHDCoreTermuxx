#!/data/data/com.termux/files/usr/bin/bash
# v4zcore install — install a whole module, or specific tools with --flags.
#   v4zcore install ai                 -> AI selector (pick one, or all)
#   v4zcore install ai --claude        -> only Claude Code
#   v4zcore install db --postgresql --sqlite

import "@/utils/log"
import "@/utils/colors"

install_main() {
  if [[ $# -eq 0 ]]; then
    echo
    box "V4Z Core Install"
    echo
    log_info "Usage: v4zcore install <target>"
    log_info "Usage: v4zcore install <target> --tool1 --tool2"
    echo
    log_info "Available targets:"
    echo
    list_item "lang       - Language packages (Python, Node.js, PHP, Go, Rust, Perl, Clang)"
    list_item "db         - Databases (SQLite, PostgreSQL, MariaDB)"
    list_item "ai         - AI tools (OpenCode, Cline, Claude Code, Codex, Gemini, Qwen, Crush, Kilo)"
    list_item "editor     - Code editor (Neovim)"
    list_item "dev        - Development tools (git, curl, wget, jq, fzf, bat, lsd, gh)"
    list_item "npm        - Node.js global packages (typescript, prettier, ...)"
    list_item "shell      - ZSH + plugins"
    list_item "auto       - Automation tools (n8n)"
    list_item "ui         - Terminal look (figlet, termux-styling)"
    echo
    log_info "Install specific tools with flags:"
    echo
    list_item "v4zcore install ai"
    list_item "v4zcore install ai --opencode --claude"
    list_item "v4zcore install db --postgresql --sqlite"
    list_item "v4zcore install dev --gh --fzf --jq"
    list_item "Run ${D_CYAN}v4zcore list <target>${D_NC} to see all available tools"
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
    echo "Run 'v4zcore install' to see available targets"
    return 1
  fi

  if [[ ${#tool_flags[@]} -eq 0 ]]; then
    _install_full_module "$module_target"
  else
    _install_specific_tools "$module_target" "${tool_flags[@]}"
  fi
}

_install_full_module() {
  local target="$1"
  case "$target" in
    lang)   import "@/modules/lang"; install_lang ;;
    dev)    import "@/modules/dev"; install_dev ;;
    editor) import "@/modules/editor"; install_editor ;;
    db)     import "@/modules/db"; install_db ;;
    ai)     import "@/modules/ai"; install_ai ;;
    shell)  import "@/modules/shell"; install_shell ;;
    npm)    import "@/modules/npm"; install_npm ;;
    auto)   import "@/modules/auto"; install_auto ;;
    ui)     import "@/modules/ui"; install_ui ;;
    *)
      log_warn "Unknown install target: $target"
      echo "Run 'v4zcore install' to see available targets"
      ;;
  esac
}

_install_specific_tools() {
  local module="$1"
  shift
  case "$module" in
    lang|dev|editor|db|ai|shell|npm|auto|ui) ;;
    *)
      log_warn "Unknown install target: $module"
      return 1
      ;;
  esac
  import "@/tools/$module/all"
  local fn="_install_${module}_tool"
  local installed_count=0 failed_count=0
  for tool in "$@"; do
    "$fn" "$tool"
    case $? in
      0) ((installed_count++)) ;;
      1) ((failed_count++)) ;;
      *) ;; # 2 = unknown tool, already warned inside
    esac
  done
  echo
  [ "$installed_count" -gt 0 ] && log_success "$installed_count tool(s) installed"
  [ "$failed_count" -gt 0 ] && log_warn "$failed_count tool(s) failed to install"
  echo
}
