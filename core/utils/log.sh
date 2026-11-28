#!/data/data/com.termux/files/usr/bin/bash
# UI library: log lines, boxes, separators, tables, prompts, spinners.
# Sourced once via import "@/utils/log".

# -------------------------
# Log lines
# -------------------------
log_info()    { echo -e "    ${D_CYAN}➜${D_NC} $1"; }
log_success() { echo -e "    ${D_GREEN}✔${D_NC} $1"; }
log_warn()    { echo -e "    ${D_YELLOW}⚠${D_NC} $1"; }
log_error()   { echo -e "    ${D_RED}✖${D_NC} $1"; }
log_debug()   { [ "${V4Z_DEBUG:-0}" = "1" ] && echo -e "    ${D_GRAY}[debug]${D_NC} $1"; }
log_tip()     { echo -e "    ${D_GRAY}💡 $1${D_NC}"; }

list_item()       { echo -e "    ${D_CYAN}➜${D_NC} $1"; }
list_item_check() { echo -e "    ${D_GREEN}✔${D_NC} $1"; }

# -------------------------
# Separators and boxes
# -------------------------
_term_cols() { command -v tput &>/dev/null && tput cols 2>/dev/null || echo 80; }

separator() {
  local cols line
  cols="$(_term_cols)"
  line="$(printf "%${cols}s")"
  echo -e "${D_DIM}${line// /─}${D_NC}"
}

separator_double() {
  local cols line
  cols="$(_term_cols)"
  line="$(printf "%${cols}s")"
  echo -e "${D_DIM}${line// /═}${D_NC}"
}

separator_section() {
  local title="$1" cols
  cols="$(_term_cols)"
  local fill=$((cols - ${#title} - 5))
  [ "$fill" -lt 3 ] && fill=3
  local line
  line="$(printf "%${fill}s")"
  echo -e "${D_DIM}── ${D_CYAN}${title}${D_NC} ${D_DIM}${line// /─}${D_NC}"
}

center_text() {
  local text="$1" cols pad
  cols="$(_term_cols)"
  pad=$(( (cols - ${#text}) / 2 ))
  [ "$pad" -lt 0 ] && pad=0
  printf '%*s%s\n' "$pad" "" "$text"
}

box() {
  local text="$1" width=$(( ${#text} + 4 )) i bar=""
  for ((i = 0; i < width; i++)); do bar+="─"; done
  echo -e "  ${D_CYAN}┌${bar}┐${D_NC}"
  echo -e "  ${D_CYAN}│${D_NC}  ${D_BOLD}${text}${D_NC}  ${D_CYAN}│${D_NC}"
  echo -e "  ${D_CYAN}└${bar}┘${D_NC}"
}

box_with_subtitle() {
  local title="$1" subtitle="$2"
  box "$title"
  echo -e "      ${D_DIM}${subtitle}${D_NC}"
}

# -------------------------
# Tables (rows passed as "col1|col2|col3")
# -------------------------
_TABLE_HEADER=()
_TABLE_ROWS=()

strip_ansi() { printf '%s' "$1" | sed -E 's/\x1b\[[0-9;]*m//g'; }

table_start() { _TABLE_HEADER=("$@"); _TABLE_ROWS=(); }

table_row() { _TABLE_ROWS+=("$1"); }

table_end() {
  local -a widths=()
  local i row
  for i in "${!_TABLE_HEADER[@]}"; do widths[$i]=${#_TABLE_HEADER[$i]}; done
  for row in "${_TABLE_ROWS[@]}"; do
    IFS='|' read -ra _cols <<< "$row"
    for i in "${!_cols[@]}"; do
      local clean
      clean="$(strip_ansi "${_cols[$i]}")"
      [ "${#clean}" -gt "${widths[$i]:-0}" ] && widths[$i]=${#clean}
    done
  done
  local border="+"
  for i in "${!widths[@]}"; do
    local dashes=""
    local j
    for ((j = 0; j < widths[$i] + 2; j++)); do dashes+="-"; done
    border+="$dashes+"
  done
  echo -e "${D_DIM}${border}${D_NC}"
  local header="|"
  for i in "${!_TABLE_HEADER[@]}"; do
    printf -v _cell " %-${widths[$i]}s " "${_TABLE_HEADER[$i]}"
    header+="$_cell|"
  done
  echo -e "${D_BOLD}${header}${D_NC}"
  echo -e "${D_DIM}${border}${D_NC}"
  for row in "${_TABLE_ROWS[@]}"; do
    IFS='|' read -ra _cols <<< "$row"
    local line="|"
    for i in "${!_cols[@]}"; do
      local clean pad
      clean="$(strip_ansi "${_cols[$i]}")"
      pad=$(( widths[$i] - ${#clean} ))
      line+=" ${_cols[$i]}$(printf '%*s' "$pad" '') |"
    done
    echo -e "$line"
  done
  echo -e "${D_DIM}${border}${D_NC}"
}

# -------------------------
# Prompts
# -------------------------
read_input() {
  local prompt="$1" var="$2" ans
  printf '    %s ' "$prompt" >&2
  read -r ans
  read -r "$var" <<<"$ans"
}

read_secret() {
  local prompt="$1" var="$2" ans
  printf '    %s ' "$prompt" >&2
  read -rs ans
  echo >&2
  read -r "$var" <<<"$ans"
}

# Returns 0 on yes, 1 otherwise. Default: no.
read_confirm() {
  local prompt="$1" ans
  printf '    %s [y/N] ' "$prompt" >&2
  read -r ans
  case "$ans" in
    y|Y|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}

# Arrow-key selector. Usage: read_select "Prompt" VAR "opt1" "opt2" ...
# Renders a menu on stderr; the chosen option is stored in $VAR.
read_select() {
  local prompt="$1" var="$2"
  shift 2
  local -a options=("$@")
  local selected=0 total=${#options[@]}
  [ "$total" -eq 0 ] && return 1

  _render_select() {
    echo -e "    ${D_GRAY}┌─${D_CYAN} ${prompt}${D_NC}" >&2
    local i text
    for ((i = 0; i < total; i++)); do
      text="${options[$i]}"
      if ((i == selected)); then
        echo -e "    ${D_GRAY}│  ${D_CYAN}▶ ${D_WHITE}${text}${D_NC}" >&2
      else
        echo -e "    ${D_GRAY}│    ${D_GRAY}${text}${D_NC}" >&2
      fi
    done
    echo -e -n "    ${D_GRAY}└─${D_NC} ${D_GRAY}↑↓ move  Enter confirm${D_NC}" >&2
  }

  local lines=$((total + 1))
  tput civis 2>/dev/null || true
  _render_select
  while true; do
    local key rest
    IFS= read -rsn1 key || break
    if [[ "$key" == $'\x1b' ]]; then
      read -rsn2 -t 0.1 rest || true
      key+="$rest"
    fi
    case "$key" in
      $'\x1b[A'|k) ((selected > 0)) && ((selected--)) ;;
      $'\x1b[B'|j) ((selected < total - 1)) && ((selected++)) ;;
      '') break ;;
    esac
    echo -en "\r\033[${lines}A\033[J" >&2
    _render_select
  done
  echo >&2
  tput cnorm 2>/dev/null || true
  read -r "$var" <<<"${options[$selected]}"
  echo -e "    ${D_GRAY}└─${D_CYAN}▶ ${D_NC}${options[$selected]}${D_NC}" >&2
}

# -------------------------
# Spinner + progress
# -------------------------
loading() {
  local message="$1"
  shift
  local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  local tmpfile
  tmpfile="$(mktemp)"
  printf "    ${CYAN}%s${D_CYAN} %s${NC}" "${frames[0]}" "$message"
  "$@" >"$tmpfile" 2>&1 &
  local pid=$!
  local i=0
  while kill -0 "$pid" 2>/dev/null; do
    printf "\r    ${CYAN}%s${D_CYAN} %s${NC}" "${frames[i]}" "$message"
    ((i = (i + 1) % ${#frames[@]}))
    sleep 0.08
  done
  wait "$pid"
  local exit_code=$?
  if [ "$exit_code" -eq 0 ]; then
    printf "\r    ${GREEN}✔${D_GREEN} %s${NC}\n" "$message"
    [ -s "$tmpfile" ] && cat "$tmpfile"
  elif [ "$exit_code" -eq 2 ]; then
    printf "\r    ${CYAN}➜${D_CYAN} %s${NC}\n" "$message"
    [ -s "$tmpfile" ] && cat "$tmpfile"
  else
    printf "\r    ${RED}✖${D_RED} %s${NC}\n" "$message"
    cat "$tmpfile"
  fi
  rm -f "$tmpfile"
  return "$exit_code"
}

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
  printf "\r  ${D_CYAN}│${D_NC}${D_GREEN}%s${D_NC}${D_DIM}%s${D_NC}${D_CYAN}│${D_NC} ${D_CYAN}%3d%%${D_NC}" "$bar" "$space" "$percentage"
}

step_start()   { echo -e "    ${D_CYAN}→${D_NC} $1"; }
step_success() { echo -e "    ${D_GREEN}✔${D_NC} $1"; }
step_error()   { echo -e "    ${D_RED}✖${D_NC} $1"; }

icon_success() { echo -e "${D_GREEN}✔${D_NC}"; }
icon_error()   { echo -e "${D_RED}✖${D_NC}"; }
icon_warning() { echo -e "${D_YELLOW}⚠${D_NC}"; }
icon_info()    { echo -e "${D_CYAN}➜${D_NC}"; }
icon_arrow()   { echo -e "${D_CYAN}→${D_NC}"; }

badge()      { echo -e "${D_CYAN}[ $1 ]${D_NC}"; }
badge_new()  { echo -e "${D_GREEN}[ NEW ]${D_NC}"; }
badge_beta() { echo -e "${D_YELLOW}[ BETA ]${D_NC}"; }

# -------------------------
# Command runner (dry-run aware)
# -------------------------
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '%b\n' "${DIM}[dry-run] + $*${NC}"
  else
    "$@"
  fi
}
