#!/data/data/com.termux/files/usr/bin/bash
# git — installed from the Termux package repository.

import "@/utils/log"

install_git() {
  _pkg_install_tool "git" "git" "git"
}

uninstall_git() {
  _pkg_uninstall_tool "git" "git" "git"
}

update_git() {
  _pkg_update_tool "git" "git" "git"
}

reinstall_git() {
  uninstall_git || true
  install_git
}
