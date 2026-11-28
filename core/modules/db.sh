#!/data/data/com.termux/files/usr/bin/bash
# Database module — SQLite, PostgreSQL, MariaDB.

import "@/utils/log"
import "@/utils/colors"

install_db() {
  separator; box "Installing Databases"; separator; echo
  log_info "Installing databases..."
  _install_db_tools_wrapper
  log_success "Databases installed"
  echo
  log_info "PostgreSQL needs one first-time setup:  v4zcore pg init"
}

_install_db_tools_wrapper() {
  import "@/tools/db/all"
  install_all_db_tools
}

uninstall_db() {
  separator; box "Uninstalling Databases"; separator; echo
  log_info "Uninstalling databases..."
  _uninstall_db_tools_wrapper
  log_success "Databases uninstalled"
}

_uninstall_db_tools_wrapper() {
  import "@/tools/db/all"
  uninstall_all_db_tools
}

update_db() {
  separator; box "Updating Databases"; separator; echo
  log_info "Updating databases..."
  _update_db_tools_wrapper
  log_success "Databases updated"
}

_update_db_tools_wrapper() {
  import "@/tools/db/all"
  update_all_db_tools
}

reinstall_db() {
  separator; box "Reinstalling Databases"; separator; echo
  log_info "Reinstalling databases..."
  _reinstall_db_tools_wrapper
  log_success "Databases reinstalled"
}

_reinstall_db_tools_wrapper() {
  import "@/tools/db/all"
  reinstall_all_db_tools
}
