#!/data/data/com.termux/files/usr/bin/bash
# MariaDB — installed from the Termux package repository.

import "@/utils/log"

install_mariadb() {
  _pkg_install_tool "MariaDB" "mariadb" "mariadb"
}

uninstall_mariadb() {
  _pkg_uninstall_tool "MariaDB" "mariadb" "mariadb"
}

update_mariadb() {
  _pkg_update_tool "MariaDB" "mariadb" "mariadb"
}

reinstall_mariadb() {
  uninstall_mariadb || true
  install_mariadb
}
