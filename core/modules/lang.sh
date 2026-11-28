#!/data/data/com.termux/files/usr/bin/bash
# Language module — Python, Node.js, PHP, Go, Rust, Perl, Clang.

import "@/utils/log"
import "@/utils/colors"

install_lang() {
  separator; box "Installing Languages"; separator; echo
  log_info "Installing language packages..."
  _install_lang_tools_wrapper
  log_success "Languages installed"
}

_install_lang_tools_wrapper() {
  import "@/tools/lang/all"
  install_all_lang_tools
}

uninstall_lang() {
  separator; box "Uninstalling Languages"; separator; echo
  log_info "Uninstalling language packages..."
  _uninstall_lang_tools_wrapper
  log_success "Languages uninstalled"
}

_uninstall_lang_tools_wrapper() {
  import "@/tools/lang/all"
  uninstall_all_lang_tools
}

update_lang() {
  separator; box "Updating Languages"; separator; echo
  log_info "Updating language packages..."
  _update_lang_tools_wrapper
  log_success "Languages updated"
}

_update_lang_tools_wrapper() {
  import "@/tools/lang/all"
  update_all_lang_tools
}

reinstall_lang() {
  separator; box "Reinstalling Languages"; separator; echo
  log_info "Reinstalling language packages..."
  _reinstall_lang_tools_wrapper
  log_success "Languages reinstalled"
}

_reinstall_lang_tools_wrapper() {
  import "@/tools/lang/all"
  reinstall_all_lang_tools
}
