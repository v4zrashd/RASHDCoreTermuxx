#!/data/data/com.termux/files/usr/bin/bash
# Codex — OpenAI's CLI coding agent, installed globally via npm.

import "@/utils/log"

install_codex() {
  _npm_install_tool "Codex" "@openai/codex" "codex"
}

uninstall_codex() {
  _npm_uninstall_tool "Codex" "@openai/codex" "codex"
}

update_codex() {
  _npm_update_tool "Codex" "@openai/codex" "codex"
}

reinstall_codex() {
  uninstall_codex || true
  install_codex
}
