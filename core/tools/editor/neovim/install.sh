#!/data/data/com.termux/files/usr/bin/bash
# Neovim — installed from the Termux package repository.

import "@/utils/log"

install_neovim() {
  _pkg_install_tool "Neovim" "neovim" "nvim"
}

uninstall_neovim() {
  _pkg_uninstall_tool "Neovim" "neovim" "nvim"
}

update_neovim() {
  _pkg_update_tool "Neovim" "neovim" "nvim"
}

reinstall_neovim() {
  uninstall_neovim || true
  install_neovim
}
