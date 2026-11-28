#!/data/data/com.termux/files/usr/bin/bash
# Kilo Code CLI — open-source coding agent CLI, installed globally via npm.

import "@/utils/log"

install_kilocode() {
  _npm_install_tool "Kilo Code CLI" "@kilocode/cli" "kilo"
}

uninstall_kilocode() {
  _npm_uninstall_tool "Kilo Code CLI" "@kilocode/cli" "kilo"
}

update_kilocode() {
  _npm_update_tool "Kilo Code CLI" "@kilocode/cli" "kilo"
}

reinstall_kilocode() {
  uninstall_kilocode || true
  install_kilocode
}
