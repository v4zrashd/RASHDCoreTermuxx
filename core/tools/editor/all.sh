#!/data/data/com.termux/files/usr/bin/bash
# editor tools registry.

import "@/utils/log"

LOG_FILE="$CORE_CACHE/install_editor.log"

EDITOR_TOOLS=(
  "neovim"
)

source "$(dirname "$BASH_SOURCE")/neovim/install.sh"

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

# _pkg_install_tool <display name> <pkg package> <binary>
_pkg_install_tool() {
  local name="$1" pkg="$2" bin="$3"
  if command -v "$bin" &>/dev/null && [ "$DRY_RUN" -eq 0 ]; then
    log_info "$name is already installed, skipped"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    run pkg install -y "$pkg"
    return 0
  fi
  loading "Installing $name" _pkg_install_impl "$pkg"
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
_install_editor_tool() {
  case "$1" in
    neovim) install_neovim ;;
    *) log_warn "Unknown editor tool: --$1"; return 2 ;;
  esac
}

_uninstall_editor_tool() {
  case "$1" in
    neovim) uninstall_neovim ;;
    *) log_warn "Unknown editor tool: --$1"; return 2 ;;
  esac
}

_update_editor_tool() {
  case "$1" in
    neovim) update_neovim ;;
    *) log_warn "Unknown editor tool: --$1"; return 2 ;;
  esac
}

_reinstall_editor_tool() {
  case "$1" in
    neovim) reinstall_neovim ;;
    *) log_warn "Unknown editor tool: --$1"; return 2 ;;
  esac
}

# -------------------------
# Run one action over all tools
# -------------------------
_run_all_editor_tools() {
  local action="$1"
  local success_count=0 failed_count=0 tool
  for tool in "${EDITOR_TOOLS[@]}"; do
    "_${action}_editor_tool" "$tool"
    case $? in
      0) ((success_count++)) ;;
      1) ((failed_count++)) ;;
    esac
  done
  return 0
}

install_all_editor_tools() { _run_all_editor_tools install; }
uninstall_all_editor_tools() { _run_all_editor_tools uninstall; }
update_all_editor_tools() { _run_all_editor_tools update; }
reinstall_all_editor_tools() { _run_all_editor_tools reinstall; }

# -------------------------
# Registry metadata (used by list / show)
# -------------------------
tool_pkg_editor() {
  case "$1" in
    neovim) echo "neovim" ;;
    *) echo "" ;;
  esac
}

tool_bin_editor() {
  case "$1" in
    neovim) echo "nvim" ;;
    *) echo "" ;;
  esac
}
