#!/data/data/com.termux/files/usr/bin/bash
# curl — installed from the Termux package repository.

import "@/utils/log"

install_curl() {
  _pkg_install_tool "curl" "curl" "curl"
}

uninstall_curl() {
  _pkg_uninstall_tool "curl" "curl" "curl"
}

update_curl() {
  _pkg_update_tool "curl" "curl" "curl"
}

reinstall_curl() {
  uninstall_curl || true
  install_curl
}
