#!/data/data/com.termux/files/usr/bin/bash
# Dev module — everyday developer tools.

import "@/utils/log"
import "@/utils/colors"

install_dev() {
  separator; box "Installing Dev Tools"; separator; echo
  log_info "Installing developer tools..."
  _install_dev_tools_wrapper
  log_success "Dev tools installed"
}

_install_dev_tools_wrapper() {
  import "@/tools/dev/all"
  install_all_dev_tools
}

uninstall_dev() {
  separator; box "Uninstalling Dev Tools"; separator; echo
  log_info "Uninstalling developer tools..."
  _uninstall_dev_tools_wrapper
  log_success "Dev tools uninstalled"
}

_uninstall_dev_tools_wrapper() {
  import "@/tools/dev/all"
  uninstall_all_dev_tools
}

update_dev() {
  separator; box "Updating Dev Tools"; separator; echo
  log_info "Updating developer tools..."
  _update_dev_tools_wrapper
  log_success "Dev tools updated"
}

_update_dev_tools_wrapper() {
  import "@/tools/dev/all"
  update_all_dev_tools
}

reinstall_dev() {
  separator; box "Reinstalling Dev Tools"; separator; echo
  log_info "Reinstalling developer tools..."
  _reinstall_dev_tools_wrapper
  log_success "Dev tools reinstalled"
}

_reinstall_dev_tools_wrapper() {
  import "@/tools/dev/all"
  reinstall_all_dev_tools
}
