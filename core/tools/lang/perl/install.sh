#!/data/data/com.termux/files/usr/bin/bash
# Perl — installed from the Termux package repository.

import "@/utils/log"

install_perl() {
  _pkg_install_tool "Perl" "perl" "perl"
}

uninstall_perl() {
  _pkg_uninstall_tool "Perl" "perl" "perl"
}

update_perl() {
  _pkg_update_tool "Perl" "perl" "perl"
}

reinstall_perl() {
  uninstall_perl || true
  install_perl
}
