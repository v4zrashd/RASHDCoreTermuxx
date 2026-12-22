#!/data/data/com.termux/files/usr/bin/bash
# auto module — automation tools (n8n).

import "@/utils/log"
import "@/utils/colors"

install_auto() {
  separator; box "Installing Automation Tools"; separator; echo
  log_info "n8n runs a local automation server:  n8n start  (then open http://localhost:5678)"
  _install_auto_tools_wrapper
  log_success "Automation Tools installed"
}

_install_auto_tools_wrapper() {
  import "@/tools/auto/all"
  install_all_auto_tools
}

uninstall_auto() {
  separator; box "Uninstalling Automation Tools"; separator; echo
  _uninstall_auto_tools_wrapper
  log_success "Automation Tools uninstalled"
}

_uninstall_auto_tools_wrapper() {
  import "@/tools/auto/all"
  uninstall_all_auto_tools
}

update_auto() {
  separator; box "Updating Automation Tools"; separator; echo
  _update_auto_tools_wrapper
  log_success "Automation Tools updated"
}

_update_auto_tools_wrapper() {
  import "@/tools/auto/all"
  update_all_auto_tools
}

reinstall_auto() {
  separator; box "Reinstalling Automation Tools"; separator; echo
  _reinstall_auto_tools_wrapper
  log_success "Automation Tools reinstalled"
}

_reinstall_auto_tools_wrapper() {
  import "@/tools/auto/all"
  reinstall_all_auto_tools
}
