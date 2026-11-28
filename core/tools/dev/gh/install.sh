#!/data/data/com.termux/files/usr/bin/bash
# GitHub CLI — installed from the Termux package repository.

import "@/utils/log"

install_gh() {
  _pkg_install_tool "GitHub CLI" "gh" "gh"
}

uninstall_gh() {
  _pkg_uninstall_tool "GitHub CLI" "gh" "gh"
}

update_gh() {
  _pkg_update_tool "GitHub CLI" "gh" "gh"
}

reinstall_gh() {
  uninstall_gh || true
  install_gh
}
