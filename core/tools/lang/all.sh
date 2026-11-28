#!/data/data/com.termux/files/usr/bin/bash
# lang tools registry.

import "@/utils/log"

LOG_FILE="$CORE_CACHE/install_lang.log"

LANG_TOOLS=(
  "python"
  "nodejs"
  "php"
  "golang"
  "rust"
  "perl"
  "clang"
)

source "$(dirname "$BASH_SOURCE")/python/install.sh"
source "$(dirname "$BASH_SOURCE")/nodejs/install.sh"
source "$(dirname "$BASH_SOURCE")/php/install.sh"
source "$(dirname "$BASH_SOURCE")/golang/install.sh"
source "$(dirname "$BASH_SOURCE")/rust/install.sh"
source "$(dirname "$BASH_SOURCE")/perl/install.sh"
source "$(dirname "$BASH_SOURCE")/clang/install.sh"

# -------------------------
# Shared pkg helpers
# -------------------------
_pkg_install_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if pkg install -y "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "pkg install failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_pkg_uninstall_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if pkg uninstall -y "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "pkg uninstall failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_pkg_update_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if pkg install -y "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "pkg update failed for $pkg — last lines of $LOG_FILE:"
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

# _pkg_install_tool <display name> <pkg package> <binary>
# Verifies the tool actually runs after install; a broken previous
# install is detected and reinstalled instead of being skipped.
_pkg_install_tool() {
  local name="$1" pkg="$2" bin="$3"
  if [ "$DRY_RUN" -eq 1 ]; then
    run pkg install -y "$pkg"
    return 0
  fi
  if _verify_tool_runs "$bin"; then
    log_info "$name is already installed, skipped"
    return 0
  fi
  if command -v "$bin" &>/dev/null; then
    log_warn "$name is present but does not run — reinstalling"
  fi
  loading "Installing $name" _pkg_install_impl "$pkg" || return 1
  if _verify_tool_runs "$bin"; then
    return 0
  fi
  log_error "$name installed but does not run ($bin --version failed). Details: $LOG_FILE"
  return 1
}

_pkg_uninstall_tool() {
  local name="$1" pkg="$2" bin="$3"
  if ! command -v "$bin" &>/dev/null && [ "$DRY_RUN" -eq 0 ]; then
    log_warn "$name is not installed"
    return 1
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    run pkg uninstall -y "$pkg"
    return 0
  fi
  loading "Uninstalling $name" _pkg_uninstall_impl "$pkg"
}

_pkg_update_tool() {
  local name="$1" pkg="$2" bin="$3"
  if ! command -v "$bin" &>/dev/null; then
    [ "$DRY_RUN" -eq 0 ] && log_info "$name is not installed, skipped"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    run pkg install -y "$pkg"
    return 0
  fi
  loading "Updating $name" _pkg_update_impl "$pkg"
}

# -------------------------
# Dispatch (one tool)
# -------------------------
_install_lang_tool() {
  case "$1" in
    python) install_python ;;
    nodejs) install_nodejs ;;
    php) install_php ;;
    golang) install_golang ;;
    rust) install_rust ;;
    perl) install_perl ;;
    clang) install_clang ;;
    *) log_warn "Unknown lang tool: --$1"; return 2 ;;
  esac
}

_uninstall_lang_tool() {
  case "$1" in
    python) uninstall_python ;;
    nodejs) uninstall_nodejs ;;
    php) uninstall_php ;;
    golang) uninstall_golang ;;
    rust) uninstall_rust ;;
    perl) uninstall_perl ;;
    clang) uninstall_clang ;;
    *) log_warn "Unknown lang tool: --$1"; return 2 ;;
  esac
}

_update_lang_tool() {
  case "$1" in
    python) update_python ;;
    nodejs) update_nodejs ;;
    php) update_php ;;
    golang) update_golang ;;
    rust) update_rust ;;
    perl) update_perl ;;
    clang) update_clang ;;
    *) log_warn "Unknown lang tool: --$1"; return 2 ;;
  esac
}

_reinstall_lang_tool() {
  case "$1" in
    python) reinstall_python ;;
    nodejs) reinstall_nodejs ;;
    php) reinstall_php ;;
    golang) reinstall_golang ;;
    rust) reinstall_rust ;;
    perl) reinstall_perl ;;
    clang) reinstall_clang ;;
    *) log_warn "Unknown lang tool: --$1"; return 2 ;;
  esac
}

# -------------------------
# Run one action over all tools
# -------------------------
_run_all_lang_tools() {
  local action="$1"
  local success_count=0 failed_count=0 tool
  for tool in "${LANG_TOOLS[@]}"; do
    "_${action}_lang_tool" "$tool"
    case $? in
      0) ((success_count++)) ;;
      1) ((failed_count++)) ;;
    esac
  done
  return 0
}

install_all_lang_tools() { _run_all_lang_tools install; }
uninstall_all_lang_tools() { _run_all_lang_tools uninstall; }
update_all_lang_tools() { _run_all_lang_tools update; }
reinstall_all_lang_tools() { _run_all_lang_tools reinstall; }

# -------------------------
# Registry metadata (used by list / show)
# -------------------------
tool_pkg_lang() {
  case "$1" in
    python) echo "python" ;;
    nodejs) echo "nodejs" ;;
    php) echo "php" ;;
    golang) echo "golang" ;;
    rust) echo "rust" ;;
    perl) echo "perl" ;;
    clang) echo "clang" ;;
    *) echo "" ;;
  esac
}

tool_bin_lang() {
  case "$1" in
    python) echo "python" ;;
    nodejs) echo "node" ;;
    php) echo "php" ;;
    golang) echo "go" ;;
    rust) echo "rustc" ;;
    perl) echo "perl" ;;
    clang) echo "clang" ;;
    *) echo "" ;;
  esac
}
