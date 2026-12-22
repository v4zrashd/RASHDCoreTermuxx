#!/data/data/com.termux/files/usr/bin/bash
# CLI dispatcher: finds the command file and runs <command>_main.
# Also prints the help screen when no command is given.

import "@/utils/log"
import "@/utils/colors"
import "@/utils/banner"

core_main() {
  local cmd="${1:-}"
  shift || true

  case "$cmd" in
    version|--version|-v)
      echo "v4zcore $CORE_VERSION"
      return 0
      ;;
  esac

  if [ -z "$cmd" ]; then
    v4zcore_help
    return 0
  fi

  local command_file="$CORE_PATH/cli/commands/$cmd.sh"
  if [ -f "$command_file" ]; then
    import "@/cli/commands/$cmd"
    "${cmd}_main" "$@"
  else
    log_error "Command not found: $cmd"
    echo
    v4zcore_help
    return 1
  fi
}

v4zcore_help() {
  echo
  box "◈ V4Z Core v${CORE_VERSION} ◈"
  echo
  log_info "Usage: v4zcore <command> [options]"
  echo
  separator_section "Available Commands"
  echo
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "--version" "Show current version"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "brain" "Second brain — save and search notes"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "env" "Manage environment variables"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "install" "Install modules and packages"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "show" "Show tool documentation"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "update" "Update modules or tools"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "uninstall" "Remove modules or V4Z Core completely"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "reinstall" "Uninstall + install modules"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "open" "Open documentation in browser"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "list" "List available tools in modules"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "pg" "PostgreSQL database manager"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "init" "Create starter projects"
  printf "    ${D_CYAN}%-12s${D_NC} %s\n" "voice" "Speech-to-agent via microphone"
  echo
  separator_section "Quick Start"
  echo
  list_item "Run: ${D_CYAN}v4zcore${D_NC} to see available commands"
  list_item "Run: ${D_CYAN}v4zcore install ai${D_NC} to pick an AI agent"
  list_item "Run: ${D_CYAN}v4zcore open${D_NC} for documentation"
  echo
  separator_section "Module Targets"
  echo
  log_info "Install, update, reinstall, uninstall, list, show or open:"
  echo
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "lang" "Python, Node.js, PHP, Go, Rust, Perl, Clang"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "db" "SQLite, PostgreSQL, MariaDB"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "ai" "OpenCode, Cline, Claude Code, Codex, Gemini, Qwen, Crush, Kilo"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "editor" "Neovim"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "dev" "git, curl, wget, jq, fzf, bat, lsd, gh"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "npm" "Node.js global packages (typescript, prettier, ...)"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "shell" "ZSH + plugins"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "auto" "Automation tools (n8n)"
  printf "    ${D_GREEN}%-10s${D_NC} %s\n" "ui" "Terminal look (figlet, termux-styling)"
  echo
  separator_section "Help"
  echo
  list_item "Run ${D_CYAN}v4zcore <command>${D_NC} for command-specific help"
  list_item "Example: ${D_CYAN}v4zcore install${D_NC}, ${D_CYAN}v4zcore pg${D_NC}"
  list_item "Add ${D_CYAN}--dry-run${D_NC} anywhere to print commands without running them"
  echo
  banner_tip
  echo
}
