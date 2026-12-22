#!/data/data/com.termux/files/usr/bin/bash
# ZSH Syntax Highlighting — ZSH plugin from the Termux package repository.
# After install, source it from ~/.zshrc (v4zcore prints the line).

import "@/utils/log"

install_zsh_syntax_highlighting() {
  _pkg_install_plugin "ZSH Syntax Highlighting" "zsh-syntax-highlighting"
}

uninstall_zsh_syntax_highlighting() {
  _pkg_uninstall_plugin "ZSH Syntax Highlighting" "zsh-syntax-highlighting"
}

update_zsh_syntax_highlighting() {
  _pkg_update_plugin "ZSH Syntax Highlighting" "zsh-syntax-highlighting"
}

reinstall_zsh_syntax_highlighting() {
  uninstall_zsh_syntax_highlighting || true
  install_zsh_syntax_highlighting
}
