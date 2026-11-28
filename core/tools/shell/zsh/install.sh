#!/data/data/com.termux/files/usr/bin/bash
# ZSH — installed from the Termux package repository.

import "@/utils/log"

install_zsh() {
  _pkg_install_tool "ZSH" "zsh" "zsh"
}

uninstall_zsh() {
  _pkg_uninstall_tool "ZSH" "zsh" "zsh"
}

update_zsh() {
  _pkg_update_tool "ZSH" "zsh" "zsh"
}

reinstall_zsh() {
  uninstall_zsh || true
  install_zsh
}
