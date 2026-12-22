#!/data/data/com.termux/files/usr/bin/bash
# v4zcore open — open documentation in the browser.
#   v4zcore open              -> list of docs
#   v4zcore open <tool>       -> that tool's official docs
#   v4zcore open repo         -> the V4Z Core repository

import "@/utils/log"
import "@/utils/colors"

open_main() {
  local target="${1:-}"
  if [ -z "$target" ]; then
    open_help
    return 0
  fi
  local url
  url="$(_open_url "$target")"
  if [ -z "$url" ]; then
    log_error "No docs known for: $target"
    open_help
    return 1
  fi
  log_info "Opening: $url"
  if command -v termux-open-url &>/dev/null; then
    run termux-open-url "$url"
  elif command -v termux-open &>/dev/null; then
    run termux-open "$url"
  elif command -v xdg-open &>/dev/null; then
    run xdg-open "$url"
  else
    log_warn "No browser opener found. Open this URL yourself:"
    echo "  $url"
  fi
}

_open_url() {
  case "$1" in
    repo|v4zcore) echo "https://github.com/v4zrashd/RASHDCoreTermuxx" ;;
    opencode)  echo "https://opencode.ai" ;;
    cline)     echo "https://docs.cline.bot" ;;
    claude)    echo "https://code.claude.com/docs" ;;
    codex)     echo "https://github.com/openai/codex" ;;
    gemini)    echo "https://github.com/google-gemini/gemini-cli" ;;
    qwen)      echo "https://github.com/QwenLM/qwen-code" ;;
    crush)     echo "https://github.com/charmbracelet/crush" ;;
    kilocode)  echo "https://kilocode.ai" ;;
    neovim)    echo "https://neovim.io/doc" ;;
    zsh)       echo "https://zsh.sourceforge.io/Doc" ;;
    n8n)       echo "https://docs.n8n.io" ;;
    next|nextjs) echo "https://nextjs.org/docs" ;;
    nest|nestjs) echo "https://docs.nestjs.com" ;;
    react)     echo "https://react.dev" ;;
    express)   echo "https://expressjs.com" ;;
    figlet)    echo "http://www.figlet.org" ;;
    *)         echo "" ;;
  esac
}

open_help() {
  echo
  box "V4Z Core Docs"
  echo
  log_info "Usage: v4zcore open <tool>"
  echo
  log_info "Available docs:"
  echo
  list_item "repo       - V4Z Core repository"
  list_item "opencode   - OpenCode docs"
  list_item "cline      - Cline docs"
  list_item "claude     - Claude Code docs"
  list_item "codex      - Codex (OpenAI) repo"
  list_item "gemini     - Gemini CLI repo"
  list_item "qwen       - Qwen Code repo"
  list_item "crush      - Crush repo"
  list_item "kilocode   - Kilo Code docs"
  list_item "neovim     - Neovim docs"
  list_item "zsh        - ZSH docs"
  list_item "n8n        - n8n automation docs"
  list_item "next       - Next.js docs"
  list_item "nest       - NestJS docs"
  list_item "react      - React docs"
  list_item "express    - Express docs"
  list_item "figlet     - Figlet banner tool"
  echo
}
