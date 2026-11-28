#!/data/data/com.termux/files/usr/bin/bash
# fzf — installed from the Termux package repository.

import "@/utils/log"

install_fzf() {
  _pkg_install_tool "fzf" "fzf" "fzf"
}

uninstall_fzf() {
  _pkg_uninstall_tool "fzf" "fzf" "fzf"
}

update_fzf() {
  _pkg_update_tool "fzf" "fzf" "fzf"
}

reinstall_fzf() {
  uninstall_fzf || true
  install_fzf
}
