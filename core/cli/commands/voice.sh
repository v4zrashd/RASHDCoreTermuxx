#!/data/data/com.termux/files/usr/bin/bash
# v4zcore voice — speech-to-agent via microphone.
# Capture voice, review it in nvim, copy to clipboard, launch an AI agent.
#   v4zcore voice               show help
#   v4zcore voice opencode      capture -> nvim -> opencode
#   v4zcore voice claude        capture -> nvim -> claude -p
#   v4zcore voice text          capture -> nvim -> print to stdout
#   v4zcore voice !             alias for 'text'

import "@/utils/log"
import "@/utils/colors"

voice_help() {
  echo
  box "V4Z VOICE — Speech-to-Agent"
  echo
  log_info "Capture voice from the microphone, review it in nvim, copy to clipboard, and launch an AI agent."
  echo
  log_info "Usage: v4zcore voice [agent]"
  echo
  separator_section "Agents"
  echo
  printf "    ${D_CYAN}%-16s${D_NC} %s\n" "opencode" "opencode run \"prompt\""
  printf "    ${D_CYAN}%-16s${D_NC} %s\n" "claude" "claude -p \"prompt\""
  printf "    ${D_CYAN}%-16s${D_NC} %s\n" "kilocode" "kilo run \"prompt\""
  printf "    ${D_CYAN}%-16s${D_NC} %s\n" "cline" "cline \"prompt\""
  printf "    ${D_CYAN}%-16s${D_NC} %s\n" "text" "Print prompt to stdout"
  echo
  separator_section "Examples"
  echo
  printf "    ${D_CYAN}v4zcore voice${D_NC}              # Show this help\n"
  printf "    ${D_CYAN}v4zcore voice opencode${D_NC}     # Capture → nvim → opencode\n"
  printf "    ${D_CYAN}v4zcore voice claude${D_NC}       # Capture → nvim → claude -p\n"
  printf "    ${D_CYAN}v4zcore voice text${D_NC}         # Capture → nvim → print to stdout\n"
  printf "    ${D_CYAN}v4zcore voice !${D_NC}            # Alias for 'text'\n"
  echo
  separator_section "Requirements"
  echo
  list_item "Termux:API package: ${D_CYAN}pkg install termux-api${D_NC}"
  list_item "Neovim for editing: ${D_CYAN}v4zcore install editor${D_NC}"
  list_item "Termux:API app must be installed on the phone"
  echo
}

voice_main() {
  local agent="$1"

  if [[ -z "$agent" ]] || [[ "$agent" == "--help" ]] || [[ "$agent" == "-h" ]]; then
    voice_help
    return 0
  fi

  if ! command -v termux-dialog &>/dev/null; then
    log_error "Termux:API is not installed"
    list_item "Install the package: ${D_CYAN}pkg install termux-api${D_NC}"
    list_item "Install the Termux:API app on your phone"
    separator
    return 1
  fi

  if ! command -v nvim &>/dev/null; then
    log_error "Neovim (nvim) is not installed"
    list_item "Install the editor: ${D_CYAN}v4zcore install editor${D_NC}"
    separator
    return 1
  fi

  termux-api-start &>/dev/null || true

  local is_text=false
  [[ "$agent" == "text" || "$agent" == "!" ]] && is_text=true

  $is_text || log_info "Listening through the microphone..."
  local raw
  raw="$(termux-dialog speech 2>/dev/null | grep -i "text" | cut -d '"' -f 4)"

  if [[ -z "$raw" ]]; then
    log_error "No speech detected or dialog cancelled"
    separator
    return 1
  fi

  local tmpfile prompt
  tmpfile="$(mktemp)"
  echo "$raw" >"$tmpfile"

  if [[ -t 0 ]] && [[ -t 1 ]]; then
    $is_text || log_info "Review the prompt in nvim, fix mistakes, then save and quit"
    nvim "$tmpfile" </dev/tty >/dev/tty || true
  else
    $is_text || log_warn "No TTY available, skipping editor — using raw capture"
  fi

  prompt="$(cat "$tmpfile" | xargs)"
  rm -f "$tmpfile"

  if [[ -z "$prompt" ]]; then
    log_error "Prompt is empty after editing"
    separator
    return 1
  fi

  if command -v termux-clipboard-set &>/dev/null; then
    echo "$prompt" | termux-clipboard-set
    if [[ "$agent" != "text" && "$agent" != "!" ]]; then
      log_info "Prompt copied to clipboard"
    fi
  fi

  if [[ "$agent" == "text" ]] || [[ "$agent" == "!" ]]; then
    echo "$prompt"
    return 0
  fi

  log_info "Launching ${D_CYAN}$agent${D_NC} with prompt…"
  echo

  case "$agent" in
    opencode)  opencode run "$prompt" ;;
    claude)    claude -p "$prompt" ;;
    kilocode)  kilo run "$prompt" ;;
    cline)     cline "$prompt" ;;
    *)
      log_error "Unknown agent: $agent"
      echo
      log_info "Supported agents:"
      echo "  opencode, claude, kilocode, cline"
      separator
      return 1
      ;;
  esac
}
