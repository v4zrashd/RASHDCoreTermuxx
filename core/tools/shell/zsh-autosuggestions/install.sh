#!/data/data/com.termux/files/usr/bin/bash
# ZSH Autosuggestions — ZSH plugin from the Termux package repository.
# After install, source it from ~/.zshrc (v4zcore prints the line).

import "@/utils/log"

install_zsh_autosuggestions() {
  _pkg_install_plugin "ZSH Autosuggestions" "zsh-autosuggestions"
}

uninstall_zsh_autosuggestions() {
  _pkg_uninstall_plugin "ZSH Autosuggestions" "zsh-autosuggestions"
}

update_zsh_autosuggestions() {
  _pkg_update_plugin "ZSH Autosuggestions" "zsh-autosuggestions"
}

reinstall_zsh_autosuggestions() {
  uninstall_zsh_autosuggestions || true
  install_zsh_autosuggestions
}
