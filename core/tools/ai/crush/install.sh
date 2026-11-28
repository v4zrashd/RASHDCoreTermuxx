#!/data/data/com.termux/files/usr/bin/bash
# Crush — Charm's CLI coding agent, installed globally via npm.

import "@/utils/log"

install_crush() {
  _npm_install_tool "Crush" "@charmland/crush" "crush"
}

uninstall_crush() {
  _npm_uninstall_tool "Crush" "@charmland/crush" "crush"
}

update_crush() {
  _npm_update_tool "Crush" "@charmland/crush" "crush"
}

reinstall_crush() {
  uninstall_crush || true
  install_crush
}
