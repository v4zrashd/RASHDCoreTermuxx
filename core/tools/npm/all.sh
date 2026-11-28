#!/data/data/com.termux/files/usr/bin/bash
# npm tools registry.

import "@/utils/log"

LOG_FILE="$CORE_CACHE/install_npm.log"

NPM_TOOLS=(
  "typescript"
  "prettier"
  "nodemon"
  "live-server"
  "vercel"
)

source "$(dirname "$BASH_SOURCE")/typescript/install.sh"
source "$(dirname "$BASH_SOURCE")/prettier/install.sh"
source "$(dirname "$BASH_SOURCE")/nodemon/install.sh"
source "$(dirname "$BASH_SOURCE")/live-server/install.sh"
source "$(dirname "$BASH_SOURCE")/vercel/install.sh"

# -------------------------
# Shared npm helpers
# -------------------------
_npm_install_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if npm install -g "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "npm install failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_npm_uninstall_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if npm uninstall -g "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "npm uninstall failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_npm_update_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if npm update -g "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "npm update failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

# _verify_tool_runs <binary> — the binary must exist AND actually run
# (--version must exit 0). A shim that exists but crashes counts as
# "not installed", so a broken install is never reported as success.
_verify_tool_runs() {
  local bin="$1"
  command -v "$bin" &>/dev/null || return 1
  if command -v timeout &>/dev/null; then
    case "$bin" in
      go) timeout 20 "$bin" version >/dev/null 2>&1 ;;
      *)  timeout 20 "$bin" --version >/dev/null 2>&1 ;;
    esac
  else
    case "$bin" in
      go) "$bin" version >/dev/null 2>&1 ;;
      *)  "$bin" --version >/dev/null 2>&1 ;;
    esac
  fi
}

_npm_install_nodejs_impl() {
  mkdir -p "$(dirname "$LOG_FILE")"
  if pkg install -y nodejs-lts &>>"$LOG_FILE"; then
    return 0
  fi
  echo "pkg install failed for nodejs-lts — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

# _npm_install_tool <display name> <npm package> <binary>
# Installs Node.js automatically when npm is missing, then installs the
# tool and verifies it actually runs. A broken previous install is
# detected and reinstalled instead of being reported as "already installed".
_npm_install_tool() {
  local name="$1" pkg="$2" bin="$3"
  if [ "$DRY_RUN" -eq 1 ]; then
    if ! command -v npm &>/dev/null; then
      run pkg install -y nodejs-lts
    fi
    run npm install -g "$pkg"
    return 0
  fi
  if _verify_tool_runs "$bin"; then
    log_info "$name is already installed, skipped"
    return 0
  fi
  if command -v "$bin" &>/dev/null; then
    log_warn "$name is present but does not run — reinstalling"
  fi
  if ! command -v npm &>/dev/null; then
    log_info "Node.js is missing — installing it first (needed by $name)..."
    loading "Installing Node.js" _npm_install_nodejs_impl || {
      log_error "Node.js install failed"
      return 1
    }
    command -v npm &>/dev/null || {
      log_error "npm is still missing after the Node.js install"
      return 1
    }
  fi
  loading "Installing $name" _npm_install_impl "$pkg" || return 1
  if _verify_tool_runs "$bin"; then
    return 0
  fi
  log_error "$name installed but does not run ($bin --version failed). Details: $LOG_FILE"
  return 1
}

_npm_uninstall_tool() {
  local name="$1" pkg="$2" bin="$3"
  if ! command -v "$bin" &>/dev/null && [ "$DRY_RUN" -eq 0 ]; then
    log_warn "$name is not installed"
    return 1
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    run npm uninstall -g "$pkg"
    return 0
  fi
  loading "Uninstalling $name" _npm_uninstall_impl "$pkg"
}

_npm_update_tool() {
  local name="$1" pkg="$2" bin="$3"
  if ! command -v "$bin" &>/dev/null; then
    [ "$DRY_RUN" -eq 0 ] && log_info "$name is not installed, skipped"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    run npm update -g "$pkg"
    return 0
  fi
  loading "Updating $name" _npm_update_impl "$pkg"
}

# -------------------------
# Dispatch (one tool)
# -------------------------
_install_npm_tool() {
  case "$1" in
    typescript) install_typescript ;;
    prettier) install_prettier ;;
    nodemon) install_nodemon ;;
    live-server) install_live_server ;;
    vercel) install_vercel ;;
    *) log_warn "Unknown npm tool: --$1"; return 2 ;;
  esac
}

_uninstall_npm_tool() {
  case "$1" in
    typescript) uninstall_typescript ;;
    prettier) uninstall_prettier ;;
    nodemon) uninstall_nodemon ;;
    live-server) uninstall_live_server ;;
    vercel) uninstall_vercel ;;
    *) log_warn "Unknown npm tool: --$1"; return 2 ;;
  esac
}

_update_npm_tool() {
  case "$1" in
    typescript) update_typescript ;;
    prettier) update_prettier ;;
    nodemon) update_nodemon ;;
    live-server) update_live_server ;;
    vercel) update_vercel ;;
    *) log_warn "Unknown npm tool: --$1"; return 2 ;;
  esac
}

_reinstall_npm_tool() {
  case "$1" in
    typescript) reinstall_typescript ;;
    prettier) reinstall_prettier ;;
    nodemon) reinstall_nodemon ;;
    live-server) reinstall_live_server ;;
    vercel) reinstall_vercel ;;
    *) log_warn "Unknown npm tool: --$1"; return 2 ;;
  esac
}

# -------------------------
# Run one action over all tools
# -------------------------
_run_all_npm_tools() {
  local action="$1"
  local success_count=0 failed_count=0 tool
  for tool in "${NPM_TOOLS[@]}"; do
    "_${action}_npm_tool" "$tool"
    case $? in
      0) ((success_count++)) ;;
      1) ((failed_count++)) ;;
    esac
  done
  return 0
}

install_all_npm_tools() { _run_all_npm_tools install; }
uninstall_all_npm_tools() { _run_all_npm_tools uninstall; }
update_all_npm_tools() { _run_all_npm_tools update; }
reinstall_all_npm_tools() { _run_all_npm_tools reinstall; }

# -------------------------
# Registry metadata (used by list / show)
# -------------------------
tool_pkg_npm() {
  case "$1" in
    typescript) echo "typescript" ;;
    prettier) echo "prettier" ;;
    nodemon) echo "nodemon" ;;
    live-server) echo "live-server" ;;
    vercel) echo "vercel" ;;
    *) echo "" ;;
  esac
}

tool_bin_npm() {
  case "$1" in
    typescript) echo "tsc" ;;
    prettier) echo "prettier" ;;
    nodemon) echo "nodemon" ;;
    live-server) echo "live-server" ;;
    vercel) echo "vercel" ;;
    *) echo "" ;;
  esac
}
