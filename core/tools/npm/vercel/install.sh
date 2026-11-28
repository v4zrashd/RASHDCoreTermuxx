#!/data/data/com.termux/files/usr/bin/bash
# Vercel CLI — installed globally via npm.

import "@/utils/log"

install_vercel() {
  _npm_install_tool "Vercel CLI" "vercel" "vercel"
}

uninstall_vercel() {
  _npm_uninstall_tool "Vercel CLI" "vercel" "vercel"
}

update_vercel() {
  _npm_update_tool "Vercel CLI" "vercel" "vercel"
}

reinstall_vercel() {
  uninstall_vercel || true
  install_vercel
}
