#!/data/data/com.termux/files/usr/bin/bash
# Figlet — installed from the Termux package repository.

import "@/utils/log"

install_figlet() {
  _pkg_install_tool "Figlet" "figlet" "figlet"
}

uninstall_figlet() {
  _pkg_uninstall_tool "Figlet" "figlet" "figlet"
}

update_figlet() {
  _pkg_update_tool "Figlet" "figlet" "figlet"
}

reinstall_figlet() {
  uninstall_figlet || true
  install_figlet
}
