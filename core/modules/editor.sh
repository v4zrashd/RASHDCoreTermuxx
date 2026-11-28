#!/data/data/com.termux/files/usr/bin/bash
# Editor module — Neovim.

import "@/utils/log"
import "@/utils/colors"

install_editor() {
  separator; box "Installing Editor"; separator; echo
  log_info "Installing Neovim..."
  _install_editor_tools_wrapper
  log_success "Editor installed"
}

_install_editor_tools_wrapper() {
  import "@/tools/editor/all"
  install_all_editor_tools
}

uninstall_editor() {
  separator; box "Uninstalling Editor"; separator; echo
  log_info "Uninstalling Neovim..."
  _uninstall_editor_tools_wrapper
  log_success "Editor uninstalled"
}

_uninstall_editor_tools_wrapper() {
  import "@/tools/editor/all"
  uninstall_all_editor_tools
}

update_editor() {
  separator; box "Updating Editor"; separator; echo
  log_info "Updating Neovim..."
  _update_editor_tools_wrapper
  log_success "Editor updated"
}

_update_editor_tools_wrapper() {
  import "@/tools/editor/all"
  update_all_editor_tools
}

reinstall_editor() {
  separator; box "Reinstalling Editor"; separator; echo
  log_info "Reinstalling Neovim..."
  _reinstall_editor_tools_wrapper
  log_success "Editor reinstalled"
}

_reinstall_editor_tools_wrapper() {
  import "@/tools/editor/all"
  reinstall_all_editor_tools
}
