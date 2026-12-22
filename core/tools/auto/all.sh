#!/data/data/com.termux/files/usr/bin/bash
# auto tools registry.

import "@/utils/log"

LOG_FILE="$CORE_CACHE/install_auto.log"

AUTO_TOOLS=(
  "n8n"
)

source "$(dirname "$BASH_SOURCE")/n8n/install.sh"


# -------------------------
# Shared npm helpers
# -------------------------
_auto_npm_install_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if npm install -g "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "npm install failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_auto_npm_uninstall_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if npm uninstall -g "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "npm uninstall failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_auto_npm_update_impl() {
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

_auto_nodejs_impl() {
  mkdir -p "$(dirname "$LOG_FILE")"
  if pkg install -y nodejs-lts &>>"$LOG_FILE"; then
    return 0
  fi
  echo "pkg install failed for nodejs-lts — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

# _auto_install_tool <display name> <npm package> <binary>
# Installs Node.js automatically when npm is missing, then installs the
# tool and verifies it actually runs. A broken previous install is
# detected and reinstalled instead of being reported as "already installed".
_auto_install_tool() {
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
    loading "Installing Node.js" _auto_nodejs_impl || {
      log_error "Node.js install failed"
      return 1
    }
    command -v npm &>/dev/null || {
      log_error "npm is still missing after the Node.js install"
      return 1
    }
  fi
  loading "Installing $name" _auto_npm_install_impl "$pkg" || return 1
  if _verify_tool_runs "$bin"; then
    return 0
  fi
  log_error "$name installed but does not run ($bin --version failed). Details: $LOG_FILE"
  return 1
}

_auto_uninstall_tool() {
  local name="$1" pkg="$2" bin="$3"
  if ! command -v "$bin" &>/dev/null && [ "$DRY_RUN" -eq 0 ]; then
    log_warn "$name is not installed"
    return 1
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    run npm uninstall -g "$pkg"
    return 0
  fi
  loading "Uninstalling $name" _auto_npm_uninstall_impl "$pkg"
}

_auto_update_tool() {
  local name="$1" pkg="$2" bin="$3"
  if ! command -v "$bin" &>/dev/null; then
    [ "$DRY_RUN" -eq 0 ] && log_info "$name is not installed, skipped"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    run npm update -g "$pkg"
    return 0
  fi
  loading "Updating $name" _auto_npm_update_impl "$pkg"
}

# -------------------------
# Dispatch (one tool)
# -------------------------
_install_auto_tool() {
  case "$1" in
    n8n) install_n8n ;;
    *) log_warn "Unknown auto tool: --$1"; return 2 ;;
  esac
}

_uninstall_auto_tool() {
  case "$1" in
    n8n) uninstall_n8n ;;
    *) log_warn "Unknown auto tool: --$1"; return 2 ;;
  esac
}

_update_auto_tool() {
  case "$1" in
    n8n) update_n8n ;;
    *) log_warn "Unknown auto tool: --$1"; return 2 ;;
  esac
}

_reinstall_auto_tool() {
  case "$1" in
    n8n) reinstall_n8n ;;
    *) log_warn "Unknown auto tool: --$1"; return 2 ;;
  esac
}

# -------------------------
# Run one action over all tools
# -------------------------
_run_all_auto_tools() {
  local action="$1"
  local success_count=0 failed_count=0 tool
  for tool in "${AUTO_TOOLS[@]}"; do
    "_${action}_auto_tool" "$tool"
    case $? in
      0) ((success_count++)) ;;
      1) ((failed_count++)) ;;
    esac
  done
  return 0
}

install_all_auto_tools() { _run_all_auto_tools install; }
uninstall_all_auto_tools() { _run_all_auto_tools uninstall; }
update_all_auto_tools() { _run_all_auto_tools update; }
reinstall_all_auto_tools() { _run_all_auto_tools reinstall; }

# -------------------------
# Registry metadata (used by list / show)
# -------------------------
tool_pkg_auto() {
  case "$1" in
    n8n) echo "n8n" ;;
    *) echo "" ;;
  esac
}

tool_bin_auto() {
  case "$1" in
    n8n) echo "n8n" ;;
    *) echo "" ;;
  esac
}
