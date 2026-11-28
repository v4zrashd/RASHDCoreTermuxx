#!/data/data/com.termux/files/usr/bin/bash
# Prettier — installed globally via npm.

import "@/utils/log"

install_prettier() {
  _npm_install_tool "Prettier" "prettier" "prettier"
}

uninstall_prettier() {
  _npm_uninstall_tool "Prettier" "prettier" "prettier"
}

update_prettier() {
  _npm_update_tool "Prettier" "prettier" "prettier"
}

reinstall_prettier() {
  uninstall_prettier || true
  install_prettier
}
