#!/data/data/com.termux/files/usr/bin/bash
# npm module — Node.js global packages.

import "@/utils/log"
import "@/utils/colors"

install_npm() {
  separator; box "Installing npm Packages"; separator; echo
  if ! command -v npm >/dev/null 2>&1; then
    log_error "npm is not installed. Install Node.js first:  v4zcore install lang --nodejs"
    return 1
  fi
  log_info "Installing global npm packages..."
  _install_npm_tools_wrapper
  log_success "npm packages installed"
}

_install_npm_tools_wrapper() {
  import "@/tools/npm/all"
  install_all_npm_tools
}

uninstall_npm() {
  separator; box "Uninstalling npm Packages"; separator; echo
  log_info "Uninstalling global npm packages..."
  _uninstall_npm_tools_wrapper
  log_success "npm packages uninstalled"
}

_uninstall_npm_tools_wrapper() {
  import "@/tools/npm/all"
  uninstall_all_npm_tools
}

update_npm() {
  separator; box "Updating npm Packages"; separator; echo
  log_info "Updating global npm packages..."
  _update_npm_tools_wrapper
  log_success "npm packages updated"
}

_update_npm_tools_wrapper() {
  import "@/tools/npm/all"
  update_all_npm_tools
}

reinstall_npm() {
  separator; box "Reinstalling npm Packages"; separator; echo
  log_info "Reinstalling global npm packages..."
  _reinstall_npm_tools_wrapper
  log_success "npm packages reinstalled"
}

_reinstall_npm_tools_wrapper() {
  import "@/tools/npm/all"
  reinstall_all_npm_tools
}
