#!/data/data/com.termux/files/usr/bin/bash
# lsd — installed from the Termux package repository.

import "@/utils/log"

install_lsd() {
  _pkg_install_tool "lsd" "lsd" "lsd"
}

uninstall_lsd() {
  _pkg_uninstall_tool "lsd" "lsd" "lsd"
}

update_lsd() {
  _pkg_update_tool "lsd" "lsd" "lsd"
}

reinstall_lsd() {
  uninstall_lsd || true
  install_lsd
}
