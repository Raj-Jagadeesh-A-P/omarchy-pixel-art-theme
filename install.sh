#!/bin/bash

# install.sh
# Run once after `omarchy theme install <url>` to:
#   1. Register the bundled Pixora icon pack in ~/.config/omarchy/icons/pixora
#      (listed alongside Original, Papercraft, and Arcade in Appearance → Icons)
#   2. Install the pixel-art 3-pill top bar (user.pill-bar, arch-menu, shell.json,
#      shell.toml) and add Bar Style (Original vs Pixel Art) to the Omarchy menu
#   3. Create a theme-set.d hook so icons and wallpaper stay synced on switch
#
# Omarchy 4.6+ (Quattro).
#
# Usage:
#   bash ~/.config/omarchy/themes/pixel-art/install.sh
#   bash ~/.config/omarchy/themes/pixel-art/install.sh --no-bar

set -e

THEME_NAME="pixel-art"
SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f -- "$0")")" && pwd)"
THEME_DIR="$HOME/.config/omarchy/themes/$THEME_NAME"
CURRENT_THEME_DIR="$HOME/.local/state/omarchy/current/theme"
CONFIG_DIR="$HOME/.config/omarchy"
HOOK_FILE="$CONFIG_DIR/hooks/theme-set.d/$THEME_NAME-icons.sh"
LEGACY_HOOK="$CONFIG_DIR/hooks/theme-set"
OMARCHY_ICONS_DIR="$CONFIG_DIR/icons"
ICON_DST="$HOME/.local/share/icons"
STAMP="$(date +%Y%m%d%H%M%S)"

WITH_BAR=1
for arg in "$@"; do
  if [[ $arg == "--no-bar" ]]; then
    WITH_BAR=0
  fi
done

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
backup_if_changed() {
  local src="$1" dst="$2"

  [[ -e $dst || -L $dst ]] || return 0
  cmp -s -- "$src" "$dst" && return 0
  cp -a -- "$dst" "$dst.bak.$STAMP"
  echo "  backed up ${dst##*/} → ${dst##*/}.bak.$STAMP"
}

# Replace a destination safely: existing symlinks are removed, while a real
# directory from a manual install is moved aside instead of destroyed.
install_icon_link() {
  local src="$1" dst="$2"

  if [[ -L $dst ]]; then
    rm -f -- "$dst"
  elif [[ -e $dst ]]; then
    mv -- "$dst" "$dst.bak.$STAMP"
    echo "  backed up ${dst##*/} → ${dst##*/}.bak.$STAMP"
  fi

  ln -s -- "$src" "$dst"
}

merge_menu_extension() {
  local src="$1" dst="$2"

  mkdir -p "$(dirname "$dst")"
  if [[ -e $dst ]]; then
    cp -a -- "$dst" "$dst.bak.$STAMP"
  fi

  python3 - "$src" "$dst" << 'PY'
import json
import re
import sys

src_path, dst_path = sys.argv[1], sys.argv[2]

def load_jsonc(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            raw = f.read()
    except FileNotFoundError:
        return {}
    # Strip // line comments outside double-quoted strings and trailing commas.
    cleaned = re.sub(r'(?m)^[ \t]*//.*$', '', raw)
    cleaned = re.sub(r',(\s*[}\]])', r'\1', cleaned).strip()
    if not cleaned:
        return {}
    return json.loads(cleaned)

base = load_jsonc(dst_path)
overlay = load_jsonc(src_path)
base.update(overlay)

with open(dst_path, "w", encoding="utf-8") as f:
    json.dump(base, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
}

# ---------------------------------------------------------------------------
# 1. Install Pixora icon pack (Omarchy 4.6 icon switcher + legacy GTK links)
# ---------------------------------------------------------------------------
echo ":: Installing Pixora icon pack → $OMARCHY_ICONS_DIR/pixora"

# Prefer the git clone over the staged copy. Omarchy's theme staging skips
# symlinks from cloned themes, and this pack keeps ~1050 icon aliases as
# symlinks — linking to the clone directory preserves them.
ICONS_SRC="$SCRIPT_DIR/icons/pixora-icons"
[[ -d $ICONS_SRC ]] || ICONS_SRC="$THEME_DIR/icons/pixora-icons"
[[ -d $ICONS_SRC ]] || ICONS_SRC="$CURRENT_THEME_DIR/icons/pixora-icons"

if [[ -d $ICONS_SRC ]]; then
  mkdir -p "$OMARCHY_ICONS_DIR" "$ICON_DST"

  # Register in Omarchy 4.6 icon switcher alongside Original, Papercraft, Arcade
  install_icon_link "$ICONS_SRC/icons/scalable/apps" "$OMARCHY_ICONS_DIR/pixora"

  # Keep GTK theme links clean as well
  install_icon_link "$ICONS_SRC/pixelitos-dark"  "$ICON_DST/pixelitos-dark"
  install_icon_link "$ICONS_SRC/pixelitos-light" "$ICON_DST/pixelitos-light"
  install_icon_link "$ICONS_SRC/icons"           "$ICON_DST/pixora"

  gtk-update-icon-cache "$ICON_DST/pixora"          2>/dev/null || true
  gtk-update-icon-cache "$ICON_DST/pixelitos-dark"  2>/dev/null || true
  gtk-update-icon-cache "$ICON_DST/pixelitos-light" 2>/dev/null || true

  if command -v omarchy-icons-set >/dev/null 2>&1; then
    omarchy-icons-set pixora || true
  fi
  echo "✓ Icon pack installed: pixora (available in Appearance → Icons)"
else
  echo "! Bundled icons not found (looked in $THEME_DIR, $SCRIPT_DIR and $CURRENT_THEME_DIR)" >&2
fi

# ---------------------------------------------------------------------------
# 2. Install the pixel-art top bar and Bar Style menu option
# ---------------------------------------------------------------------------
if (( WITH_BAR )); then
  BAR_SRC="$SCRIPT_DIR/bar"

  if [[ -d $BAR_SRC ]]; then
    echo ":: Installing pixel-art top bar → $CONFIG_DIR"

    mkdir -p "$CONFIG_DIR/bar/modules" "$CONFIG_DIR/plugins" "$CONFIG_DIR/extensions"

    backup_if_changed "$BAR_SRC/shell.json" "$CONFIG_DIR/shell.json"
    backup_if_changed "$BAR_SRC/shell.toml" "$CONFIG_DIR/shell.toml"
    backup_if_changed "$BAR_SRC/modules/arch-menu.qml" "$CONFIG_DIR/bar/modules/arch-menu.qml"

    if [[ -d $CONFIG_DIR/plugins/user.pill-bar ]] &&
       ! diff -rq -- "$BAR_SRC/plugins/user.pill-bar" "$CONFIG_DIR/plugins/user.pill-bar" >/dev/null 2>&1; then
      mkdir -p "$CONFIG_DIR/plugins/.backups"
      rm -rf -- "$CONFIG_DIR/plugins/.backups/user.pill-bar.bak.$STAMP"
      mv -- "$CONFIG_DIR/plugins/user.pill-bar" "$CONFIG_DIR/plugins/.backups/user.pill-bar.bak.$STAMP"
      echo "  backed up user.pill-bar → .backups/user.pill-bar.bak.$STAMP"
    fi

    # Preserve existing enabled third-party plugins (if any) when writing shell.json
    if [[ -s $CONFIG_DIR/shell.json ]] && command -v jq >/dev/null 2>&1; then
      existing_plugins=$(jq -c '.plugins // []' "$CONFIG_DIR/shell.json" 2>/dev/null || echo '[]')
      jq --argjson plugins "$existing_plugins" '.plugins = $plugins' "$BAR_SRC/shell.json" > "$CONFIG_DIR/shell.json.tmp"
      mv -- "$CONFIG_DIR/shell.json.tmp" "$CONFIG_DIR/shell.json"
    else
      cp -- "$BAR_SRC/shell.json" "$CONFIG_DIR/shell.json"
    fi

    cp -- "$BAR_SRC/shell.toml" "$CONFIG_DIR/shell.toml"
    cp -- "$BAR_SRC/modules/arch-menu.qml" "$CONFIG_DIR/bar/modules/arch-menu.qml"
    rm -rf -- "$CONFIG_DIR/plugins/user.pill-bar"
    cp -r -- "$BAR_SRC/plugins/user.pill-bar" "$CONFIG_DIR/plugins/"

    if [[ -f $BAR_SRC/omarchy-menu.jsonc ]]; then
      merge_menu_extension "$BAR_SRC/omarchy-menu.jsonc" "$CONFIG_DIR/extensions/omarchy-menu.jsonc"
    fi

    omarchy-shell -q shell rescanPlugins || true
    omarchy-shell -q shell reloadConfig || true
    omarchy-menu refresh >/dev/null 2>&1 || true
    echo "✓ Top bar installed (user.pill-bar, shell.json, shell.toml, arch-menu, Bar Style menu)"
  else
    echo "! Bar payload not found at $BAR_SRC" >&2
  fi
else
  echo ":: Skipping top bar (--no-bar)"
fi

# ---------------------------------------------------------------------------
# 3. Remove stale legacy hook from the Omarchy 3.x version of this theme
# ---------------------------------------------------------------------------
if [[ -f $LEGACY_HOOK ]] && grep -q "Installed by pixel-art theme" "$LEGACY_HOOK" 2>/dev/null; then
  rm -f "$LEGACY_HOOK"
  echo "✓ Removed legacy theme-set hook (replaced by theme-set.d)"
fi

# ---------------------------------------------------------------------------
# 4. Install persistence hook (additive — lives in theme-set.d)
# ---------------------------------------------------------------------------
mkdir -p "$(dirname "$HOOK_FILE")"

cat > "$HOOK_FILE" << 'HOOK'
#!/bin/bash
# Installed by pixel-art theme — keeps bundled Pixora icons linked in
# ~/.config/omarchy/icons/pixora (and ~/.local/share/icons/) on theme switch,
# and refreshes the wallpaper in Quattro.
# Called by omarchy-hook theme-set <theme-name> [args...].

[[ ${1:-} == "pixel-art" ]] || exit 0

THEME_NAME="pixel-art"
CLONE_DIR="$HOME/.config/omarchy/themes/$THEME_NAME"
CURRENT_THEME_DIR="$HOME/.local/state/omarchy/current/theme"
OMARCHY_ICONS_DIR="$HOME/.config/omarchy/icons"
ICON_DST="$HOME/.local/share/icons"
STAMP="$(date +%Y%m%d%H%M%S)"

install_icon_link() {
  local src="$1" dst="$2"

  if [[ -L $dst ]]; then
    rm -f -- "$dst"
  elif [[ -e $dst ]]; then
    mv -- "$dst" "$dst.bak.$STAMP"
  fi

  ln -s -- "$src" "$dst"
}

# --- Icons ---
ICONS_SRC="$CLONE_DIR/icons/pixora-icons"
[[ -d $ICONS_SRC ]] || ICONS_SRC="$CURRENT_THEME_DIR/icons/pixora-icons"

if [[ -d $ICONS_SRC ]]; then
  mkdir -p "$OMARCHY_ICONS_DIR" "$ICON_DST"
  install_icon_link "$ICONS_SRC/icons/scalable/apps" "$OMARCHY_ICONS_DIR/pixora"
  install_icon_link "$ICONS_SRC/pixelitos-dark"      "$ICON_DST/pixelitos-dark"
  install_icon_link "$ICONS_SRC/pixelitos-light"     "$ICON_DST/pixelitos-light"
  install_icon_link "$ICONS_SRC/icons"               "$ICON_DST/pixora"

  gtk-update-icon-cache "$ICON_DST/pixora"          2>/dev/null || true
  gtk-update-icon-cache "$ICON_DST/pixelitos-dark"  2>/dev/null || true
  gtk-update-icon-cache "$ICON_DST/pixelitos-light" 2>/dev/null || true

  if command -v omarchy-icons-current >/dev/null 2>&1 &&
     [[ $(omarchy-icons-current --id 2>/dev/null) == "pixora" ]]; then
    omarchy-theme-set-icons || true
  fi
fi

# --- Wallpaper sync (best-effort; quiet when shell is not running) ---
omarchy-shell -q background refresh || true
HOOK

chmod +x "$HOOK_FILE"
echo "✓ Persistence hook installed at $HOOK_FILE"

echo ""
echo "Done!"
echo "  • Theme:     Super + Alt + Space → Appearance → Theme → Pixel Art"
echo "  • Icons:     Super + Alt + Space → Appearance → Icons → Pixora (alongside Original, Papercraft, Arcade)"
echo "  • Bar Style: Super + Alt + Space → Appearance → Menu Bar → Bar Style → Pill Bar / Original"
