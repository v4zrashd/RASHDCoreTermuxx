#!/data/data/com.termux/files/usr/bin/bash
# PHP — installed from the Termux package repository.

import "@/utils/log"

install_php() {
  _pkg_install_tool "PHP" "php" "php"
}

uninstall_php() {
  _pkg_uninstall_tool "PHP" "php" "php"
}

update_php() {
  _pkg_update_tool "PHP" "php" "php"
}

reinstall_php() {
  uninstall_php || true
  install_php
}
