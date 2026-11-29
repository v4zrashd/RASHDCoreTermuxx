#!/data/data/com.termux/files/usr/bin/bash
# Banner helpers.

banner() {
  echo
  echo -e "${D_CYAN}========================================================${D_NC}"
  echo -e "${D_CYAN}${D_BOLD}  V4Z Core  v${CORE_VERSION}  -  Termux Dev Environment${D_NC}"
  echo -e "${D_DIM}  by V4Z RASHD  |  https://t.me/ZeroTeam12${D_NC}"
  echo -e "${D_CYAN}========================================================${D_NC}"
}

banner_small() {
  echo -e "${D_CYAN}◈ V4Z Core v${CORE_VERSION} ◈${D_NC}"
}
