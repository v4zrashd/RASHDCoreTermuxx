#!/data/data/com.termux/files/usr/bin/bash
# SQLite — installed from the Termux package repository.

import "@/utils/log"

install_sqlite() {
  _pkg_install_tool "SQLite" "sqlite" "sqlite3"
}

uninstall_sqlite() {
  _pkg_uninstall_tool "SQLite" "sqlite" "sqlite3"
}

update_sqlite() {
  _pkg_update_tool "SQLite" "sqlite" "sqlite3"
}

reinstall_sqlite() {
  uninstall_sqlite || true
  install_sqlite
}
