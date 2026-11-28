#!/data/data/com.termux/files/usr/bin/bash
# Clang — installed from the Termux package repository.

import "@/utils/log"

install_clang() {
  _pkg_install_tool "Clang" "clang" "clang"
}

uninstall_clang() {
  _pkg_uninstall_tool "Clang" "clang" "clang"
}

update_clang() {
  _pkg_update_tool "Clang" "clang" "clang"
}

reinstall_clang() {
  uninstall_clang || true
  install_clang
}
