#!/data/data/com.termux/files/usr/bin/bash
# wget — installed from the Termux package repository.

import "@/utils/log"

install_wget() {
  _pkg_install_tool "wget" "wget" "wget"
}

uninstall_wget() {
  _pkg_uninstall_tool "wget" "wget" "wget"
}

update_wget() {
  _pkg_update_tool "wget" "wget" "wget"
}

reinstall_wget() {
  uninstall_wget || true
  install_wget
}
