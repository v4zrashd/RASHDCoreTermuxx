#!/data/data/com.termux/files/usr/bin/bash
# Banner helpers.

banner() {
  echo
  echo -e "${D_CYAN}========================================================${D_NC}"
  echo -e "${D_CYAN}${D_BOLD}  V4Z Core  v${CORE_VERSION}  -  Termux Dev Environment${D_NC}"
  echo -e "${D_DIM}  by V4Z RASHD  |  https://t.me/ZeroTeam12${D_NC}"
  echo -e "${D_CYAN}========================================================${D_NC}"
}

# One rotating tip per day, shown under the help screen.
banner_tip() {
  local -a tips=(
    "v4zcore install ai        pick an AI agent from the selector"
    "v4zcore init next my-app  start a Next.js project in seconds"
    "v4zcore brain save <name> keep notes you can search later"
    "v4zcore install auto      run n8n automation on your phone"
    "v4zcore voice opencode    speak, review, send to the agent"
    "v4zcore list ai           see which AI tools are installed"
    "v4zcore env set           store API keys hidden, never printed"
  )
  local idx=$(( $(date +%j 2>/dev/null || echo 0) % ${#tips[@]} ))
  echo -e "  ${D_DIM}Tip: ${tips[$idx]}${D_NC}"
}

banner_small() {
  echo -e "${D_CYAN}◈ V4Z Core v${CORE_VERSION} ◈${D_NC}"
}
