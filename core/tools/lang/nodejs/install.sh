#!/data/data/com.termux/files/usr/bin/bash
# Node.js — installed from the Termux package repository.

import "@/utils/log"

install_nodejs() {
  _pkg_install_tool "Node.js" "nodejs" "node"
}

uninstall_nodejs() {
  _pkg_uninstall_tool "Node.js" "nodejs" "node"
}

update_nodejs() {
  _pkg_update_tool "Node.js" "nodejs" "node"
}

reinstall_nodejs() {
  uninstall_nodejs || true
  install_nodejs
}
