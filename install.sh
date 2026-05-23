#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -o errexit
set -o nounset
set -o pipefail

readonly PROG="${0##*/}"
readonly SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
readonly BIN_DIR="$HOME/.local/bin"
readonly SYSTEMD_DIR="$HOME/.config/systemd/user"

command -v gsettings >/dev/null 2>&1 || {
    echo "$PROG: gsettings not found -- this tool requires GNOME desktop" >&2
    exit 1
}

systemctl --user >/dev/null 2>&1 || {
    echo "$PROG: systemd user services not available" >&2
    exit 1
}

echo ""
echo "  GNOME Wallpaper Changer"
echo "  ======================="
echo ""

read -r -p "Wallpaper directory [~/Pictures/wallpapers]: " WALLPAPER_DIR
WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
WALLPAPER_DIR="${WALLPAPER_DIR/#\~/$HOME}"

read -r -p "Change interval in minutes [10]: " INTERVAL
INTERVAL="${INTERVAL:-10}"

echo "Mode:"
echo "  1) random      -- pick a different image each time"
echo "  2) sequential  -- cycle through images in order"
read -r -p "Choose [1]: " MODE_CHOICE
case "${MODE_CHOICE:-1}" in
    2) MODE="sequential" ;;
    *) MODE="random" ;;
esac

echo ""
echo "Installing..."

mkdir -p "$BIN_DIR" "$SYSTEMD_DIR"

cp "$SCRIPT_DIR/wallpaper-changer" "$BIN_DIR/wallpaper-changer"
chmod 755 "$BIN_DIR/wallpaper-changer"

cp "$SCRIPT_DIR/systemd/wallpaper-changer.service" \
   "$SYSTEMD_DIR/wallpaper-changer.service"

add_path_to_rc() {
    local rc="$1"
    local line='export PATH="$HOME/.local/bin:$PATH"'
    if [[ -f "$rc" ]] && ! grep -qFx "$line" "$rc" 2>/dev/null; then
        echo "" >> "$rc"
        echo "# Added by wallpaper-changer installer" >> "$rc"
        echo "$line" >> "$rc"
        echo "$PROG: added PATH entry to $(basename "$rc")"
    fi
}

case "$SHELL" in
    */zsh)  add_path_to_rc "$HOME/.zshrc" ;;
    */bash) add_path_to_rc "$HOME/.bashrc" ;;
esac
add_path_to_rc "$HOME/.profile"

export PATH="$BIN_DIR:$PATH"

"$BIN_DIR/wallpaper-changer" set-dir "$WALLPAPER_DIR"
"$BIN_DIR/wallpaper-changer" set-mode "$MODE"
"$BIN_DIR/wallpaper-changer" set-interval "$INTERVAL"

systemctl --user daemon-reload
"$BIN_DIR/wallpaper-changer" start

echo ""
echo "Done. Wallpapers will change every ${INTERVAL} minutes."
echo ""
echo "Quick reference:"
echo "  wallpaper-changer next      skip to next wallpaper"
echo "  wallpaper-changer random    pick a random wallpaper"
echo "  wallpaper-changer list      list available wallpapers"
echo "  wallpaper-changer status    show current configuration"
echo "  wallpaper-changer stop      disable auto-change"
echo ""
