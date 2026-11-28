#!/data/data/com.termux/files/usr/bin/bash
# Python — installed from the Termux package repository.

import "@/utils/log"

install_python() {
  _pkg_install_tool "Python" "python" "python"
}

uninstall_python() {
  _pkg_uninstall_tool "Python" "python" "python"
}

update_python() {
  _pkg_update_tool "Python" "python" "python"
}

reinstall_python() {
  uninstall_python || true
  install_python
}
