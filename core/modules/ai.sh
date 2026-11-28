#!/data/data/com.termux/files/usr/bin/bash
# AI module — install/update/uninstall/reinstall AI coding assistants.
# `v4zcore install ai` shows a selector (pick one, or all 8).
# `v4zcore install ai --claude` installs one tool directly.

import "@/utils/log"
import "@/utils/colors"

install_ai() {
  separator
  box "Installing AI Tools"
  separator
  echo

  # No terminal (piped / scripted) -> install everything, like before.
  if [[ ! -t 0 ]]; then
    log_info "No terminal detected — installing all AI tools."
    _install_ai_tools_wrapper
    return $?
  fi

  log_info "Select AI tool to install:"
  echo

  read_select "AI tool" SELECTED_AI_TOOL \
    "OpenCode (recommended)" \
    "Claude Code" \
    "Codex" \
    "Gemini CLI" \
    "Qwen Code" \
    "Crush" \
    "Kilo Code CLI" \
    "Cline (proot Ubuntu)" \
    "All 8 tools"

  local install_rc=0
  case "$SELECTED_AI_TOOL" in
    *OpenCode*) _install_selected_ai_tool "opencode" ;;
    *Claude*)   _install_selected_ai_tool "claude" ;;
    *Codex*)    _install_selected_ai_tool "codex" ;;
    *Gemini*)   _install_selected_ai_tool "gemini" ;;
    *Qwen*)     _install_selected_ai_tool "qwen" ;;
    *Crush*)    _install_selected_ai_tool "crush" ;;
    *Kilo*)     _install_selected_ai_tool "kilocode" ;;
    *Cline*)    _install_selected_ai_tool "cline" ;;
    *All*)      _install_ai_tools_wrapper ;;
  esac
  install_rc=$?

  separator
  echo
  if [[ $install_rc -eq 0 ]]; then
    log_success "$SELECTED_AI_TOOL installed successfully"
  else
    log_error "$SELECTED_AI_TOOL failed to install"
  fi
  return $install_rc
}

_install_selected_ai_tool() {
  import "@/tools/ai/all"
  _install_ai_tool "$1"
  local rc=$?
  [ "$rc" -eq 2 ] && return 0
  return "$rc"
}

_install_ai_tools_wrapper() {
  import "@/tools/ai/all"
  install_all_ai_tools
}

uninstall_ai() {
  if ! command -v opencode &>/dev/null && ! command -v cline &>/dev/null \
    && ! command -v claude &>/dev/null && ! command -v codex &>/dev/null \
    && ! command -v gemini &>/dev/null && ! command -v qwen &>/dev/null \
    && ! command -v crush &>/dev/null && ! command -v kilo &>/dev/null; then
    log_info "AI tools are not installed"
    return 0
  fi
  separator
  box "Uninstalling AI Tools"
  separator
  echo
  log_info "Uninstalling AI tools..."
  _uninstall_ai_tools_wrapper
  log_success "AI tools uninstalled"
}

_uninstall_ai_tools_wrapper() {
  import "@/tools/ai/all"
  uninstall_all_ai_tools
}

update_ai() {
  separator
  box "Updating AI Tools"
  separator
  echo
  log_info "Updating AI tools..."
  _update_ai_tools_wrapper
  log_success "AI tools updated"
}

_update_ai_tools_wrapper() {
  import "@/tools/ai/all"
  update_all_ai_tools
}

reinstall_ai() {
  separator
  box "Reinstalling AI Tools"
  separator
  echo
  log_info "Reinstalling AI tools..."
  echo
  _reinstall_ai_tools_wrapper
  log_success "AI tools reinstalled successfully"
  separator
  echo
  list_item "OpenCode"
  list_item "Cline"
  list_item "Claude Code"
  list_item "Codex"
  list_item "Gemini CLI"
  list_item "Qwen Code"
  list_item "Crush"
  list_item "Kilo Code CLI"
  echo
}

_reinstall_ai_tools_wrapper() {
  import "@/tools/ai/all"
  reinstall_all_ai_tools
}
