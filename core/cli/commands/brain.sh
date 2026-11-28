#!/data/data/com.termux/files/usr/bin/bash
# v4zcore brain — tiny local notes ("second brain") as markdown files.
# Stored in ~/.v4zcore/brain/<slug>.md with simple frontmatter.
#   v4zcore brain save <title> [tags]   save a note (body from stdin)
#   v4zcore brain search <word>         find notes containing a word
#   v4zcore brain ls                    list note slugs and titles
#   v4zcore brain show <slug>           print one note

import "@/utils/log"
import "@/utils/colors"

BRAIN_DIR="$HOME/.v4zcore/brain"

_brain_slug() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

_brain_save() {
  local title="${1:-}"
  if [ -z "$title" ]; then
    log_error "Usage: v4zcore brain save <title> [tag1,tag2]"
    echo "Body comes from stdin, e.g.:  echo 'text' | v4zcore brain save \"My note\""
    return 1
  fi
  local tags="${2:-}"
  local slug file body
  slug="$(_brain_slug "$title")"
  [ -z "$slug" ] && slug="note"
  mkdir -p "$BRAIN_DIR"
  file="$BRAIN_DIR/$slug.md"
  if [ -e "$file" ]; then
    slug="$slug-$(date +%H%M%S)"
    file="$BRAIN_DIR/$slug.md"
  fi
  [ -t 0 ] && echo "Write the note, finish with Ctrl+D:"
  body="$(cat)"
  cat > "$file" <<EOF
---
title: $title
tags: [$tags]
date: $(date +%Y-%m-%d)
---

$body
EOF
  log_success "Saved: brain/$slug.md   (read it with: v4zcore brain show $slug)"
  return 0
}

_brain_ls() {
  mkdir -p "$BRAIN_DIR"
  local f count=0
  log_info "Notes in your brain (~/.v4zcore/brain):"
  for f in "$BRAIN_DIR"/*.md; do
    [ -e "$f" ] || continue
    count=$((count + 1))
    local slug title
    slug="$(basename "$f" .md)"
    title="$(sed -n 's/^title: //p' "$f" | head -n 1)"
    printf '  %-24s %s\n' "$slug" "$title"
  done
  [ "$count" -eq 0 ] && echo -e "  ${DIM}(no notes yet - save one: v4zcore brain save \"Title\")${NC}"
  return 0
}

_brain_search() {
  local word="${1:-}"
  if [ -z "$word" ]; then
    log_error "Usage: v4zcore brain search <word>"
    return 1
  fi
  mkdir -p "$BRAIN_DIR"
  local hits
  hits="$(grep -il -- "$word" "$BRAIN_DIR"/*.md 2>/dev/null)"
  if [ -z "$hits" ]; then
    log_warn "No notes matching '$word'."
    return 0
  fi
  log_info "Notes matching '$word':"
  local f
  for f in $hits; do
    printf '  %-24s %s\n' "$(basename "$f" .md)" \
      "$(sed -n 's/^title: //p' "$f" | head -n 1)"
    grep -in -- "$word" "$f" | head -n 2 | sed 's/^/      /'
  done
  return 0
}

_brain_show() {
  local slug="${1:-}"
  if [ -z "$slug" ]; then
    log_error "Usage: v4zcore brain show <slug>   (see slugs with: v4zcore brain ls)"
    return 1
  fi
  local file="$BRAIN_DIR/$slug.md"
  if [ ! -f "$file" ]; then
    log_error "No such note: $slug"
    echo "List notes with:  v4zcore brain ls"
    return 1
  fi
  cat "$file"
  return 0
}

brain_main() {
  case "${1:-}" in
    save)   _brain_save "${2:-}" "${3:-}" ;;
    search) _brain_search "${2:-}" ;;
    ls)     _brain_ls ;;
    show)   _brain_show "${2:-}" ;;
    *)
      echo "Usage:"
      echo "  v4zcore brain save <title> [tags]   save a note (body from stdin)"
      echo "  v4zcore brain search <word>         find notes containing a word"
      echo "  v4zcore brain ls                    list note slugs and titles"
      echo "  v4zcore brain show <slug>           print one note"
      ;;
  esac
}
