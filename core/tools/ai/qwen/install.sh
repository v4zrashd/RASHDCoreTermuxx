#!/data/data/com.termux/files/usr/bin/bash
# Qwen Code — Alibaba's CLI coding agent, installed globally via npm.

import "@/utils/log"

install_qwen() {
  _npm_install_tool "Qwen Code" "@qwen-code/qwen-code" "qwen"
}

uninstall_qwen() {
  _npm_uninstall_tool "Qwen Code" "@qwen-code/qwen-code" "qwen"
}

update_qwen() {
  _npm_update_tool "Qwen Code" "@qwen-code/qwen-code" "qwen"
}

reinstall_qwen() {
  uninstall_qwen || true
  install_qwen
}
