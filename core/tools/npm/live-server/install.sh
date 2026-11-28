#!/data/data/com.termux/files/usr/bin/bash
# live-server — installed globally via npm.

import "@/utils/log"

install_live_server() {
  _npm_install_tool "live-server" "live-server" "live-server"
}

uninstall_live_server() {
  _npm_uninstall_tool "live-server" "live-server" "live-server"
}

update_live_server() {
  _npm_update_tool "live-server" "live-server" "live-server"
}

reinstall_live_server() {
  uninstall_live_server || true
  install_live_server
}
