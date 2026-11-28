#!/data/data/com.termux/files/usr/bin/bash
# Gemini CLI — Google's CLI coding agent, installed globally via npm.

import "@/utils/log"

install_gemini() {
  _npm_install_tool "Gemini CLI" "@google/gemini-cli" "gemini"
}

uninstall_gemini() {
  _npm_uninstall_tool "Gemini CLI" "@google/gemini-cli" "gemini"
}

update_gemini() {
  _npm_update_tool "Gemini CLI" "@google/gemini-cli" "gemini"
}

reinstall_gemini() {
  uninstall_gemini || true
  install_gemini
}
