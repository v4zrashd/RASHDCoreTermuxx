#!/data/data/com.termux/files/usr/bin/bash
# OpenCode — installed globally via npm, then offered the free Gonka provider.

import "@/utils/log"

install_opencode() {
  _npm_install_tool "OpenCode" "opencode-ai" "opencode" || return 1
  _setup_opencode_gonka
}

uninstall_opencode() {
  _npm_uninstall_tool "OpenCode" "opencode-ai" "opencode"
}

update_opencode() {
  _npm_update_tool "OpenCode" "opencode-ai" "opencode"
}

reinstall_opencode() {
  uninstall_opencode || true
  install_opencode
}

# After OpenCode is installed, offer the free Gonka provider config.
# Writes ~/.config/opencode/opencode.json; the API key is never printed.
_setup_opencode_gonka() {
  if [ "$DRY_RUN" -eq 1 ]; then
    log_info "(dry-run: would offer the Gonka provider setup for OpenCode)"
    return 0
  fi
  local cfg_dir="$HOME/.config/opencode" key
  if [ -f "$cfg_dir/opencode.json" ]; then
    log_info "OpenCode config already exists, kept as-is: $cfg_dir/opencode.json"
    return 0
  fi
  echo "  OpenCode can use the free Gonka provider. Paste your Gonka API key (Enter to skip):"
  read -r key </dev/tty || key=""
  [ -z "$key" ] && key="PASTE_YOUR_GONKA_KEY_HERE"
  mkdir -p "$cfg_dir"
  cat > "$cfg_dir/opencode.json" <<EOF
{
  "\$schema": "https://opencode.ai/config.json",
  "provider": {
    "gonka": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Gonka",
      "options": {
        "baseURL": "https://hskyauefqcgbvgvxkluj.supabase.co/functions/v1/gonka",
        "apiKey": "$key"
      },
      "models": {
        "deepseek-ai/DeepSeek-V4-Flash-0731": {},
        "zai-org/GLM-5.3-Flash": {},
        "MiniMaxAI/MiniMax-M2.7": {}
      }
    }
  },
  "model": "gonka/deepseek-ai/DeepSeek-V4-Flash-0731"
}
EOF
  log_success "Gonka provider saved to $cfg_dir/opencode.json"
}
