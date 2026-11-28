#!/data/data/com.termux/files/usr/bin/bash
# V4Z Core uninstaller (Termux only)
# Removes the v4zcore binary link and the framework directory.
# Your notes (~/.v4zcore/brain) and data are kept unless --purge is given.
set -e

INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/v4zcore"
BIN_LINK="${PREFIX:-/data/data/com.termux/files/usr}/bin/v4zcore"

echo "Removing V4Z Core..."

rm -f "$BIN_LINK"
rm -rf "$INSTALL_DIR"

if [ "${1:-}" = "--purge" ]; then
  printf 'Also delete your V4Z Core data (brain notes, pg data, caches)? [y/N] '
  read -r ans
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/v4zcore-data"
    rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/v4zcore"
    rm -rf "${XDG_CONFIG_HOME:-$HOME/.config}/v4zcore"
    rm -rf "$HOME/.v4zcore"
    echo "All V4Z Core data deleted."
  else
    echo "Data kept."
  fi
fi

echo "V4Z Core removed."
echo "Your brain notes (if any) are still in ~/.v4zcore/brain"
