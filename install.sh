#!/data/data/com.termux/files/usr/bin/bash
# V4Z Core v2 installer (Termux only)
# Installs the multi-file framework to ~/.local/share/v4zcore and links
# $PREFIX/bin/v4zcore. Re-running it updates an existing install.
set -e

REPO="https://github.com/v4zrashd/RASHDCoreTermuxx"
BRANCH="main"
INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/v4zcore"
BIN_LINK="${PREFIX:-/data/data/com.termux/files/usr}/bin/v4zcore"

TOTAL_STEPS=6
CURRENT_STEP=0

P_BORDER='\e[38;5;33m'
P_PRIMARY='\e[38;5;39m'
P_DIM='\e[38;5;244m'
P_OK='\e[38;5;42m'
P_FAIL='\e[1;31m'
P_NC='\e[0m'

_cols() { command -v tput &>/dev/null && tput cols || echo 80; }

progress_bar() {
  local current="$1" total="$2" width="${3:-40}"
  local percentage=$((current * 100 / total))
  local filled=$((current * width / total))
  local empty=$((width - filled))
  local bar space
  printf -v bar "%*s" "$filled" ""
  bar="${bar// /█}"
  printf -v space "%*s" "$empty" ""
  space="${space// /░}"
  printf "\r  ${P_BORDER}│${P_NC}${P_OK}%s${P_NC}${P_DIM}%s${P_NC}${P_BORDER}│${P_NC} ${P_PRIMARY}%3d%%${P_NC}" "$bar" "$space" "$percentage"
}

log_step() {
  CURRENT_STEP=$((CURRENT_STEP + 1))
  printf "\r%*s\r" "$(_cols)" ""
  echo -e "\n  ${P_BORDER}◆${P_NC}  ${P_PRIMARY}${CURRENT_STEP}/${TOTAL_STEPS}${P_NC}  $1"
}

log_ok()   { echo -e "  ${P_OK}✔${P_NC}  $1"; }
log_fail() { echo -e "  ${P_FAIL}✖${P_NC}  $1" >&2; }
log_info() { echo -e "  ${P_BORDER}→${P_NC}  $1"; }

banner() {
  echo
  echo -e "  ${P_BORDER}┌────────────────────────────────────┐${P_NC}"
  echo -e "  ${P_BORDER}│${P_NC}        ${P_PRIMARY}  ◈ V4Z Core v2 ◈${P_NC}             ${P_BORDER}│${P_NC}"
  echo -e "  ${P_BORDER}│${P_NC} ${P_DIM}Modular Dev Environment for Termux${P_NC} ${P_BORDER}│${P_NC}"
  echo -e "  ${P_BORDER}└────────────────────────────────────┘${P_NC}"
  echo
}

bootstrap_dependencies() {
  local missing=()
  for c in git curl tput; do
    command -v "$c" &>/dev/null || missing+=("$c")
  done
  [ "${#missing[@]}" -eq 0 ] && return 0
  log_info "Installing missing tools: ${missing[*]}"
  local pkgs=()
  for c in "${missing[@]}"; do
    case "$c" in
      git)  pkgs+=("git") ;;
      curl) pkgs+=("curl") ;;
      tput) pkgs+=("ncurses-utils") ;;
    esac
  done
  yes | pkg install "${pkgs[@]}" &>/dev/null || {
    log_fail "Could not install: ${pkgs[*]}. Install them with: pkg install ${pkgs[*]}"
    exit 1
  }
  log_ok "Dependencies installed"
}

install_framework() {
  local script_dir=""
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
  fi
  # Run from a local checkout: copy the tree instead of cloning.
  if [ -n "$script_dir" ] && [ -d "$script_dir/core" ] && [ -f "$script_dir/core/bin/v4zcore" ]; then
    log_info "Installing from local checkout: $script_dir"
    mkdir -p "$(dirname "$INSTALL_DIR")"
    rm -rf "$INSTALL_DIR"
    cp -r "$script_dir" "$INSTALL_DIR"
    rm -rf "$INSTALL_DIR/.git"
    return 0
  fi
  # Otherwise fetch from GitHub (clone, or tarball when git is unavailable).
  if command -v git &>/dev/null; then
    if [ -d "$INSTALL_DIR/.git" ]; then
      log_info "Updating existing install at $INSTALL_DIR"
      git -C "$INSTALL_DIR" fetch -q origin "$BRANCH" 2>/dev/null || true
      git -C "$INSTALL_DIR" reset -q --hard "origin/$BRANCH" 2>/dev/null || {
        rm -rf "$INSTALL_DIR"
        git clone -q --depth 1 --branch "$BRANCH" "$REPO" "$INSTALL_DIR"
      }
    else
      rm -rf "$INSTALL_DIR"
      git clone -q --depth 1 --branch "$BRANCH" "$REPO" "$INSTALL_DIR" || {
        log_fail "git clone failed. Check your connection and try again."
        exit 1
      }
    fi
    return 0
  fi
  log_info "Git not available, downloading tarball..."
  local tmp
  tmp="$(mktemp -d)"
  curl -fsSL "https://codeload.github.com/v4zrashd/RASHDCoreTermuxx/tar.gz/refs/heads/$BRANCH" -o "$tmp/v4zcore.tar.gz" || {
    log_fail "Download failed. Check your connection and try again."
    exit 1
  }
  rm -rf "$INSTALL_DIR"
  mkdir -p "$INSTALL_DIR"
  tar -xzf "$tmp/v4zcore.tar.gz" -C "$tmp"
  cp -r "$tmp"/RASHDCoreTermuxx-"$BRANCH"/* "$INSTALL_DIR"/
  rm -rf "$tmp"
}

link_binary() {
  mkdir -p "$(dirname "$BIN_LINK")"
  chmod +x "$INSTALL_DIR/core/bin/v4zcore"
  ln -sf "$INSTALL_DIR/core/bin/v4zcore" "$BIN_LINK"
}

verify_install() {
  if [ -x "$BIN_LINK" ] && "$BIN_LINK" version 2>/dev/null | grep -q "v4zcore"; then
    return 0
  fi
  log_fail "Verification failed: $BIN_LINK did not respond. Try running it once manually."
  exit 1
}

main() {
  banner
  log_step "Checking dependencies"
  bootstrap_dependencies
  log_ok "Dependencies ready"
  log_step "Installing framework"
  install_framework
  log_ok "Framework installed at $INSTALL_DIR"
  log_step "Linking binary"
  link_binary
  log_ok "Linked: $BIN_LINK"
  log_step "Verifying"
  verify_install
  echo
  log_ok "V4Z Core installed. Run: v4zcore"
  echo
  log_info "AI agents:  v4zcore install ai        (pick one, or install all)"
  log_info "Help:        v4zcore"
}

main "$@"
