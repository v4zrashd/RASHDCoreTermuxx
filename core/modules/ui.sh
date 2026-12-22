#!/data/data/com.termux/files/usr/bin/bash
# ui module — terminal look and banner tools.

import "@/utils/log"
import "@/utils/colors"

install_ui() {
  separator; box "Installing UI Tools"; separator; echo
  log_info "Banner and styling tools for your Termux screen..."
  _install_ui_tools_wrapper
  log_success "UI Tools installed"
  log_info "Try:  figlet RASHD   or   termux-style (from termux-styling)"
}

_install_ui_tools_wrapper() {
  import "@/tools/ui/all"
  install_all_ui_tools
}

uninstall_ui() {
  separator; box "Uninstalling UI Tools"; separator; echo
  _uninstall_ui_tools_wrapper
  log_success "UI Tools uninstalled"
}

_uninstall_ui_tools_wrapper() {
  import "@/tools/ui/all"
  uninstall_all_ui_tools
}

update_ui() {
  separator; box "Updating UI Tools"; separator; echo
  _update_ui_tools_wrapper
  log_success "UI Tools updated"
}

_update_ui_tools_wrapper() {
  import "@/tools/ui/all"
  update_all_ui_tools
}

reinstall_ui() {
  separator; box "Reinstalling UI Tools"; separator; echo
  _reinstall_ui_tools_wrapper
  log_success "UI Tools reinstalled"
}

_reinstall_ui_tools_wrapper() {
  import "@/tools/ui/all"
  reinstall_all_ui_tools
}
