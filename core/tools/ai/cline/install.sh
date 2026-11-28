#!/data/data/com.termux/files/usr/bin/bash
# Cline — autonomous coding agent CLI, installed globally via npm.

import "@/utils/log"

install_cline() {
  _npm_install_tool "Cline" "cline" "cline"
}

uninstall_cline() {
  _npm_uninstall_tool "Cline" "cline" "cline"
}

update_cline() {
  _npm_update_tool "Cline" "cline" "cline"
}

reinstall_cline() {
  uninstall_cline || true
  install_cline
}
