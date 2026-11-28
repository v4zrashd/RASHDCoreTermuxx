#!/data/data/com.termux/files/usr/bin/bash
# Rust — installed from the Termux package repository.

import "@/utils/log"

install_rust() {
  _pkg_install_tool "Rust" "rust" "rustc"
}

uninstall_rust() {
  _pkg_uninstall_tool "Rust" "rust" "rustc"
}

update_rust() {
  _pkg_update_tool "Rust" "rust" "rustc"
}

reinstall_rust() {
  uninstall_rust || true
  install_rust
}
