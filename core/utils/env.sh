#!/data/data/com.termux/files/usr/bin/bash
# Framework version and paths. Sourced once at startup (via import).

CORE_VERSION="2.0.0"

# -------------------------
# User directories (XDG)
# -------------------------
CORE_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/v4zcore"
CORE_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/v4zcore"
CORE_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/v4zcore-data"

# -------------------------
# Internal framework paths
# -------------------------
CORE_BIN="$CORE_PATH/bin"
CORE_MODULES="$CORE_PATH/modules"
CORE_UTILS="$CORE_PATH/utils"
CORE_CLI="$CORE_PATH/cli"
CORE_TOOLS="$CORE_PATH/tools"

# Set to 1 by core/bin/v4zcore when --dry-run is passed.
DRY_RUN="${DRY_RUN:-0}"

mkdir -p "$CORE_CONFIG" "$CORE_CACHE" "$CORE_DATA"
