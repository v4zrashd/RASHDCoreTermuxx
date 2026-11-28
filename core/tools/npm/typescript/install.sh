#!/data/data/com.termux/files/usr/bin/bash
# TypeScript — installed globally via npm.

import "@/utils/log"

install_typescript() {
  _npm_install_tool "TypeScript" "typescript" "tsc"
}

uninstall_typescript() {
  _npm_uninstall_tool "TypeScript" "typescript" "tsc"
}

update_typescript() {
  _npm_update_tool "TypeScript" "typescript" "tsc"
}

reinstall_typescript() {
  uninstall_typescript || true
  install_typescript
}
