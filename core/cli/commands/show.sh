#!/data/data/com.termux/files/usr/bin/bash
# v4zcore show — show what a module contains and how each tool is installed.
#   v4zcore show ai

import "@/utils/log"
import "@/utils/colors"
import "@/utils/banner"

show_main() {
  local module="${1:-}"
  if [ -z "$module" ]; then
    log_error "Usage: v4zcore show <module>"
    log_info "Modules: lang, dev, editor, db, ai, shell, npm, auto, ui"
    return 1
  fi
  case "$module" in
    lang|dev|editor|db|ai|shell|npm|auto|ui) ;;
    *)
      log_error "Unknown module: $module"
      return 1
      ;;
  esac
  import "@/tools/$module/all"
  local bin_fn="tool_bin_${module}" pkg_fn="tool_pkg_${module}"
  local tools_var="${module^^}_TOOLS[@]"
  local -a tools=( "${!tools_var}" )
  banner
  log_info "Module: $module"
  echo "  $(_show_desc "$module")"
  echo
  log_info "Tools and how they get installed:"
  local t method pkg
  for t in "${tools[@]}"; do
    pkg="$("$pkg_fn" "$t")"
    if [ "$module" = "ai" ] || [ "$module" = "npm" ] || [ "$module" = "auto" ]; then
      method="npm"
    else
      method="pkg"
    fi
    printf "    %-12s via %-4s package: %s\n" "$t" "$method" "$pkg"
  done
  echo
  log_info "Install everything:   v4zcore install $module"
  log_info "Install one tool:     v4zcore install $module --<tool>"
}

_show_desc() {
  case "$1" in
    lang)   echo "Programming languages: Python, Node.js, PHP, Go, Rust, Perl, Clang" ;;
    dev)    echo "Everyday developer tools: git, curl, wget, jq, fzf, bat, lsd, gh" ;;
    editor) echo "Code editor: Neovim" ;;
    db)     echo "Databases: SQLite, PostgreSQL, MariaDB" ;;
    ai)     echo "AI coding assistants (via npm): OpenCode, Cline, Claude Code, Codex, Gemini CLI, Qwen Code, Crush, Kilo Code" ;;
    shell)  echo "Z shell with plugins (autosuggestions, syntax-highlighting)" ;;
    npm)    echo "Node.js global packages: typescript, prettier, nodemon, live-server, vercel" ;;
    auto)   echo "Automation tools (via npm): n8n" ;;
    ui)     echo "Terminal look: figlet, termux-styling" ;;
    *)      echo "" ;;
  esac
}
