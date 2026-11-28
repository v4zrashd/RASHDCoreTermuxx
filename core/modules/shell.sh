#!/data/data/com.termux/files/usr/bin/bash
# Shell module — ZSH with plugin guidance.

import "@/utils/log"
import "@/utils/colors"

install_shell() {
  separator; box "Installing Shell"; separator; echo
  log_info "Installing ZSH..."
  _install_shell_tools_wrapper
  log_success "ZSH installed"
  _shell_plugins_note
}

_install_shell_tools_wrapper() {
  import "@/tools/shell/all"
  install_all_shell_tools
}

_shell_plugins_note() {
  echo
  log_info "Optional ZSH plugins (install with pkg):"
  list_item "zsh-autosuggestions:  pkg install zsh-autosuggestions"
  list_item "zsh-syntax-highlighting:  pkg install zsh-syntax-highlighting"
  echo
  log_info "Then add them to your ~/.zshrc, or switch shells with:  chsh -s zsh"
}

uninstall_shell() {
  separator; box "Uninstalling Shell"; separator; echo
  log_info "Uninstalling ZSH..."
  _uninstall_shell_tools_wrapper
  log_success "ZSH uninstalled"
}

_uninstall_shell_tools_wrapper() {
  import "@/tools/shell/all"
  uninstall_all_shell_tools
}

update_shell() {
  separator; box "Updating Shell"; separator; echo
  log_info "Updating ZSH..."
  _update_shell_tools_wrapper
  log_success "ZSH updated"
}

_update_shell_tools_wrapper() {
  import "@/tools/shell/all"
  update_all_shell_tools
}

reinstall_shell() {
  separator; box "Reinstalling Shell"; separator; echo
  log_info "Reinstalling ZSH..."
  _reinstall_shell_tools_wrapper
  log_success "ZSH reinstalled"
}

_reinstall_shell_tools_wrapper() {
  import "@/tools/shell/all"
  reinstall_all_shell_tools
}
