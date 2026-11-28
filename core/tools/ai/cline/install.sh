#!/data/data/com.termux/files/usr/bin/bash
# Cline — the npm package has NO Android build.
# (@cline/cli-android-arm64 does not exist on npm, so the native `cline`
#  shim can never run on Android arm64, no matter how many times it is
#  reinstalled. The platform package DOES exist for linux-arm64.)
# Cline therefore runs inside a proot Ubuntu (linux-arm64), where the
# platform package installs normally. A wrapper at $PREFIX/bin/cline
# makes the `cline` command just work from Termux.

import "@/utils/log"

CLINE_WRAPPER="${PREFIX:-/data/data/com.termux/files/usr}/bin/cline"
CLINE_SETUP_SCRIPT="/tmp/cline-ubuntu-setup.sh"

_cline_detect_ubuntu_root() {
  local candidates=(
    "$PREFIX/var/lib/proot-distro/installed-rootfs/ubuntu"
    "/data/data/com.termux/files/usr/var/lib/proot-distro/installed-rootfs/ubuntu"
    "$HOME/.local/share/proot-distro/installed-rootfs/ubuntu"
  )
  local path
  for path in "${candidates[@]}"; do
    if [ -d "$path" ] && [ -d "$path/bin" ]; then
      echo "$path"
      return 0
    fi
  done
  if command -v proot-distro &>/dev/null; then
    if proot-distro list 2>/dev/null | grep -Eiq 'ubuntu.*\(installed\)'; then
      local pd_root="$PREFIX/var/lib/proot-distro/installed-rootfs/ubuntu"
      if [ -d "$pd_root" ]; then
        echo "$pd_root"
        return 0
      fi
    fi
  fi
  return 1
}

_cline_proot() {
  proot-distro login --shared-tmp ubuntu -- "$@"
}

_cline_pkg_impl() {
  local pkg="$1"
  mkdir -p "$(dirname "$LOG_FILE")"
  if pkg install -y "$pkg" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "pkg install failed for $pkg — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_cline_proot_install_impl() {
  mkdir -p "$(dirname "$LOG_FILE")"
  if proot-distro install ubuntu &>>"$LOG_FILE"; then
    return 0
  fi
  echo "proot-distro install ubuntu failed — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

# Make sure a usable Ubuntu rootfs exists (installs proot-distro and
# Ubuntu automatically on first use).
_cline_ensure_ubuntu() {
  if _cline_detect_ubuntu_root >/dev/null 2>&1; then
    return 0
  fi
  if ! command -v proot-distro &>/dev/null; then
    log_info "proot-distro is missing — installing it (needed to run Cline on Android)..."
    if [ "$DRY_RUN" -eq 1 ]; then
      run pkg install -y proot-distro
    else
      loading "Installing proot-distro" _cline_pkg_impl proot-distro || return 1
    fi
  fi
  log_info "Installing Ubuntu (first time — large download, a few minutes)..."
  if [ "$DRY_RUN" -eq 1 ]; then
    run proot-distro install ubuntu
    return 0
  fi
  loading "Installing Ubuntu rootfs" _cline_proot_install_impl || return 1
  _cline_detect_ubuntu_root >/dev/null 2>&1
}

# Script that runs INSIDE the proot Ubuntu: Node 22 + Cline.
# Ubuntu's own nodejs is too old (18), so Node 22 comes from NodeSource.
_cline_write_ubuntu_setup() {
  cat > "$CLINE_SETUP_SCRIPT" <<'UBUNTU_SETUP_EOF'
#!/usr/bin/env bash
set -e
# Runs INSIDE the proot Ubuntu: Node 22 + Cline.
if ! command -v node >/dev/null 2>&1 || ! node --version 2>/dev/null | grep -Eq 'v(20|22|24)\.'; then
  apt-get update -y
  apt-get install -y curl ca-certificates gnupg
  curl -fsSL https://deb.nodesource.com/setup_22.x -o /tmp/nodesetup.sh
  bash /tmp/nodesetup.sh
  apt-get install -y nodejs
fi
if ! cline --version >/dev/null 2>&1; then
  npm install -g cline || npm install -g cline --allow-scripts=cline,protobufjs
fi
cline --version
UBUNTU_SETUP_EOF
  chmod +x "$CLINE_SETUP_SCRIPT"
}

_cline_ubuntu_install_impl() {
  mkdir -p "$(dirname "$LOG_FILE")"
  if _cline_proot bash "$CLINE_SETUP_SCRIPT" &>>"$LOG_FILE"; then
    return 0
  fi
  echo "Cline setup inside Ubuntu failed — last lines of $LOG_FILE:"
  tail -n 20 "$LOG_FILE"
  return 1
}

_cline_ubuntu_uninstall_impl() {
  mkdir -p "$(dirname "$LOG_FILE")"
  if _cline_proot npm uninstall -g cline &>>"$LOG_FILE"; then
    return 0
  fi
  echo "Removing Cline from Ubuntu failed — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_cline_ubuntu_update_impl() {
  mkdir -p "$(dirname "$LOG_FILE")"
  if _cline_proot npm update -g cline &>>"$LOG_FILE"; then
    return 0
  fi
  echo "Updating Cline inside Ubuntu failed — last lines of $LOG_FILE:"
  tail -n 5 "$LOG_FILE"
  return 1
}

_cline_write_wrapper() {
  cat > "$CLINE_WRAPPER" <<'WRAPPER_EOF'
#!/data/data/com.termux/files/usr/bin/bash
# Cline runs inside proot Ubuntu (no Android arm64 binary exists).
exec proot-distro login --shared-tmp ubuntu -- cline "$@"
WRAPPER_EOF
  chmod +x "$CLINE_WRAPPER"
}

install_cline() {
  if [ "$DRY_RUN" -eq 1 ]; then
    log_info "(dry-run: Cline runs inside proot Ubuntu on Android)"
    if ! command -v proot-distro &>/dev/null; then
      run pkg install -y proot-distro
    fi
    if ! _cline_detect_ubuntu_root >/dev/null 2>&1; then
      run proot-distro install ubuntu
    fi
    run proot-distro login --shared-tmp ubuntu -- bash /tmp/cline-ubuntu-setup.sh
    run "write wrapper $CLINE_WRAPPER"
    return 0
  fi
  if [ -x "$CLINE_WRAPPER" ] && _verify_tool_runs cline; then
    log_info "Cline is already installed, skipped"
    return 0
  fi
  # Remove the broken native shim (npm package without an Android binary).
  if command -v cline &>/dev/null && [ ! -x "$CLINE_WRAPPER" ]; then
    log_warn "Removing the broken native cline shim (no Android binary exists for it)..."
    npm uninstall -g cline >/dev/null 2>&1 || true
  fi
  _cline_ensure_ubuntu || {
    log_error "Ubuntu setup failed — Cline cannot run on this phone without it"
    return 1
  }
  _cline_write_ubuntu_setup
  log_info "Installing Cline inside Ubuntu (Node 22 + npm install -g cline)..."
  loading "Installing Cline inside Ubuntu" _cline_ubuntu_install_impl || return 1
  _cline_write_wrapper
  if _verify_tool_runs cline; then
    log_success "Cline installed and verified (cline --version works)"
    return 0
  fi
  log_error "Cline installed inside Ubuntu but the wrapper does not run. Details: $LOG_FILE"
  return 1
}

uninstall_cline() {
  if [ "$DRY_RUN" -eq 1 ]; then
    run "rm -f $PREFIX/bin/cline"
    run proot-distro login --shared-tmp ubuntu -- npm uninstall -g cline
    return 0
  fi
  rm -f "$CLINE_WRAPPER"
  if _cline_detect_ubuntu_root >/dev/null 2>&1; then
    loading "Removing Cline from Ubuntu" _cline_ubuntu_uninstall_impl || true
  fi
  # Also remove any broken native shim.
  npm uninstall -g cline >/dev/null 2>&1 || true
  log_success "Cline removed (Ubuntu itself is kept — remove it with: proot-distro remove ubuntu)"
}

update_cline() {
  if [ "$DRY_RUN" -eq 1 ]; then
    run proot-distro login --shared-tmp ubuntu -- npm update -g cline
    return 0
  fi
  if ! _cline_detect_ubuntu_root >/dev/null 2>&1; then
    log_info "Cline is not installed, skipped"
    return 0
  fi
  loading "Updating Cline inside Ubuntu" _cline_ubuntu_update_impl || return 1
  if _verify_tool_runs cline; then
    return 0
  fi
  log_error "Cline update finished but cline does not run. Details: $LOG_FILE"
  return 1
}

reinstall_cline() {
  uninstall_cline || true
  install_cline
}
