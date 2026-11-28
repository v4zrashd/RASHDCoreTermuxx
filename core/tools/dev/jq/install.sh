#!/data/data/com.termux/files/usr/bin/bash
# jq — installed from the Termux package repository.

import "@/utils/log"

install_jq() {
  _pkg_install_tool "jq" "jq" "jq"
}

uninstall_jq() {
  _pkg_uninstall_tool "jq" "jq" "jq"
}

update_jq() {
  _pkg_update_tool "jq" "jq" "jq"
}

reinstall_jq() {
  uninstall_jq || true
  install_jq
}
