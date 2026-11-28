#!/data/data/com.termux/files/usr/bin/bash
# PostgreSQL — installed from the Termux package repository.

import "@/utils/log"

install_postgresql() {
  _pkg_install_tool "PostgreSQL" "postgresql" "psql"
}

uninstall_postgresql() {
  _pkg_uninstall_tool "PostgreSQL" "postgresql" "psql"
}

update_postgresql() {
  _pkg_update_tool "PostgreSQL" "postgresql" "psql"
}

reinstall_postgresql() {
  uninstall_postgresql || true
  install_postgresql
}
