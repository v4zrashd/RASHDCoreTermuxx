#!/data/data/com.termux/files/usr/bin/bash
# Go — installed from the Termux package repository.

import "@/utils/log"

install_golang() {
  _pkg_install_tool "Go" "golang" "go"
}

uninstall_golang() {
  _pkg_uninstall_tool "Go" "golang" "go"
}

update_golang() {
  _pkg_update_tool "Go" "golang" "go"
}

reinstall_golang() {
  uninstall_golang || true
  install_golang
}
