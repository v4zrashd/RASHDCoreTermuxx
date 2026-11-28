#!/data/data/com.termux/files/usr/bin/bash
# nodemon — installed globally via npm.

import "@/utils/log"

install_nodemon() {
  _npm_install_tool "nodemon" "nodemon" "nodemon"
}

uninstall_nodemon() {
  _npm_uninstall_tool "nodemon" "nodemon" "nodemon"
}

update_nodemon() {
  _npm_update_tool "nodemon" "nodemon" "nodemon"
}

reinstall_nodemon() {
  uninstall_nodemon || true
  install_nodemon
}
