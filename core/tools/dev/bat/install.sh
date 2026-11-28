#!/data/data/com.termux/files/usr/bin/bash
# bat — installed from the Termux package repository.

import "@/utils/log"

install_bat() {
  _pkg_install_tool "bat" "bat" "bat"
}

uninstall_bat() {
  _pkg_uninstall_tool "bat" "bat" "bat"
}

update_bat() {
  _pkg_update_tool "bat" "bat" "bat"
}

reinstall_bat() {
  uninstall_bat || true
  install_bat
}
