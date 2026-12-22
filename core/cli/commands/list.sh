#!/data/data/com.termux/files/usr/bin/bash
# v4zcore list — list modules, or the tools inside one module with status.
#   v4zcore list        -> all modules
#   v4zcore list ai     -> AI tools with installed / not-installed status

import "@/utils/log"
import "@/utils/colors"
import "@/utils/banner"

list_main() {
  local module="${1:-}"
  if [ -z "$module" ]; then
    banner
    log_info "Modules:"
    echo
    _list_module_row "lang"   "Python, Node.js, PHP, Go, Rust, Perl, Clang"
    _list_module_row "dev"    "git, curl, wget, jq, fzf, bat, lsd, gh"
    _list_module_row "editor" "Neovim"
    _list_module_row "db"     "SQLite, PostgreSQL, MariaDB"
    _list_module_row "ai"     "OpenCode, Cline, Claude Code, Codex, Gemini, Qwen, Crush, Kilo"
    _list_module_row "shell"  "ZSH + plugins"
    _list_module_row "npm"    "Node.js global packages"
    _list_module_row "auto"   "Automation tools (n8n)"
    _list_module_row "ui"     "Terminal look (figlet, termux-styling)"
    echo
    log_info "Run: v4zcore list <module>  to see the tools inside a module"
    return 0
  fi
  case "$module" in
    lang|dev|editor|db|ai|shell|npm|auto|ui) _list_module "$module" ;;
    *)
      log_error "Unknown module: $module"
      log_info "Modules: lang, dev, editor, db, ai, shell, npm, auto, ui"
      return 1
      ;;
  esac
}

_list_module_row() {
  printf "  ${D_GREEN}%-8s${D_NC} %s\n" "$1" "$2"
}

_list_module() {
  local module="$1"
  import "@/tools/$module/all"
  local bin_fn="tool_bin_${module}"
  local tools_var="${module^^}_TOOLS[@]"
  local -a tools=( "${!tools_var}" )
  banner
  log_info "Module: $module - $(_module_desc "$module")"
  local t bin
  for t in "${tools[@]}"; do
    bin="$("$bin_fn" "$t")"
    if [ -n "$bin" ] && command -v "$bin" >/dev/null 2>&1; then
      printf "  %-12s ${D_GREEN}installed${D_NC}\n" "$t"
    else
      printf "  %-12s ${D_DIM}not installed${D_NC}\n" "$t"
    fi
  done
}

_module_desc() {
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
