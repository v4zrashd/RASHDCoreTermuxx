#!/data/data/com.termux/files/usr/bin/bash
# n8n — workflow automation, installed globally via npm.
# Run it with:  n8n start   then open http://localhost:5678

import "@/utils/log"

install_n8n() {
  _auto_install_tool "n8n" "n8n" "n8n"
}

uninstall_n8n() {
  _auto_uninstall_tool "n8n" "n8n" "n8n"
}

update_n8n() {
  _auto_update_tool "n8n" "n8n" "n8n"
}

reinstall_n8n() {
  uninstall_n8n || true
  install_n8n
}
