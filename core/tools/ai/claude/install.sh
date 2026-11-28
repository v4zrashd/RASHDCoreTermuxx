#!/data/data/com.termux/files/usr/bin/bash
# Claude Code — Anthropic's CLI coding agent, installed globally via npm.

import "@/utils/log"

install_claude() {
  _npm_install_tool "Claude Code" "@anthropic-ai/claude-code" "claude"
}

uninstall_claude() {
  _npm_uninstall_tool "Claude Code" "@anthropic-ai/claude-code" "claude"
}

update_claude() {
  _npm_update_tool "Claude Code" "@anthropic-ai/claude-code" "claude"
}

reinstall_claude() {
  uninstall_claude || true
  install_claude
}
