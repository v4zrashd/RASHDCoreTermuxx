#!/data/data/com.termux/files/usr/bin/bash
# db tools registry.

import "@/utils/log"

LOG_FILE="$CORE_CACHE/install_db.log"

DB_TOOLS=(
  "sqlite"
  "postgresql"
  "mariadb"
)

source "$(dirname "$BASH_SOURCE")/sqlite/install.sh"
source "$(dirname "$BASH_SOURCE")/postgresql/install.sh"
source "$(dirname "$BASH_SOURCE")/mariadb/install.sh"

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
_install_db_tool() {
  case "$1" in
    sqlite) install_sqlite ;;
    postgresql) install_postgresql ;;
    mariadb) install_mariadb ;;
    *) log_warn "Unknown db tool: --$1"; return 2 ;;
  esac
}

_uninstall_db_tool() {
  case "$1" in
    sqlite) uninstall_sqlite ;;
    postgresql) uninstall_postgresql ;;
    mariadb) uninstall_mariadb ;;
    *) log_warn "Unknown db tool: --$1"; return 2 ;;
  esac
}

_update_db_tool() {
  case "$1" in
    sqlite) update_sqlite ;;
    postgresql) update_postgresql ;;
    mariadb) update_mariadb ;;
    *) log_warn "Unknown db tool: --$1"; return 2 ;;
  esac
}

_reinstall_db_tool() {
  case "$1" in
    sqlite) reinstall_sqlite ;;
    postgresql) reinstall_postgresql ;;
    mariadb) reinstall_mariadb ;;
    *) log_warn "Unknown db tool: --$1"; return 2 ;;
  esac
}

# -------------------------
# Run one action over all tools
# -------------------------
_run_all_db_tools() {
  local action="$1"
  local success_count=0 failed_count=0 tool
  for tool in "${DB_TOOLS[@]}"; do
    "_${action}_db_tool" "$tool"
    case $? in
      0) ((success_count++)) ;;
      1) ((failed_count++)) ;;
    esac
  done
  return 0
}

install_all_db_tools() { _run_all_db_tools install; }
uninstall_all_db_tools() { _run_all_db_tools uninstall; }
update_all_db_tools() { _run_all_db_tools update; }
reinstall_all_db_tools() { _run_all_db_tools reinstall; }

# -------------------------
# Registry metadata (used by list / show)
# -------------------------
tool_pkg_db() {
  case "$1" in
    sqlite) echo "sqlite" ;;
    postgresql) echo "postgresql" ;;
    mariadb) echo "mariadb" ;;
    *) echo "" ;;
  esac
}

tool_bin_db() {
  case "$1" in
    sqlite) echo "sqlite3" ;;
    postgresql) echo "psql" ;;
    mariadb) echo "mariadb" ;;
    *) echo "" ;;
  esac
}
