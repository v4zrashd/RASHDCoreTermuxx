#!/data/data/com.termux/files/usr/bin/bash
# Termux Styling — installed from the Termux package repository.

import "@/utils/log"

install_termux_styling() {
  _pkg_install_tool "Termux Styling" "termux-styling" "termux-style"
}

uninstall_termux_styling() {
  _pkg_uninstall_tool "Termux Styling" "termux-styling" "termux-style"
}

update_termux_styling() {
  _pkg_update_tool "Termux Styling" "termux-styling" "termux-style"
}

reinstall_termux_styling() {
  uninstall_termux_styling || true
  install_termux_styling
}
