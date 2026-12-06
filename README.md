# Pixel Art Theme

A retro-inspired theme for **Omarchy 4.6+ (Quattro)** that brings pixel-art aesthetics to your desktop. With nostalgic design elements, it captures the idea of classic 8-bit and 16-bit games and maintains everyday use.

![Pixel-Art Preview](preview.png)

The Omarchy shell — top bar, launcher, menus, notifications, OSD and lock screen — is themed entirely from `colors.toml`, so everything recolors automatically on switch.

## Installation

### Via Omarchy Menu

1. Press **Super + Alt + Space** → **Install** → **Style** → **Theme**
2. Paste this repo's GitHub URL and confirm
3. After the theme is applied, run the one-time setup:

```bash
bash ~/.config/omarchy/themes/pixel-art/install.sh
```

This installs:
- **Pixora icon pack** — registered at `~/.config/omarchy/icons/pixora` so **Pixora** appears alongside **Original**, **Papercraft**, and **Arcade** in **Appearance → Icons** (`omarchy icons list` / `omarchy icons set pixora`)
- **Pixel-art top bar** — deploys the Quattro 4.6-compatible `user.pill-bar` plugin (three split oval pills), `shell.json`, `shell.toml` (`size-horizontal = 30`), and `bar/modules/arch-menu.qml` into `~/.config/omarchy/`, then rescans plugins and reloads the shell. Existing files are backed up with a `.bak.<timestamp>` suffix. Pass `--no-bar` to skip this step
- **Menu bar style switcher** — adds **Bar Style** (**Original** vs **Pill Bar**) under **Appearance → Menu Bar** via `~/.config/omarchy/extensions/omarchy-menu.jsonc`
- **Persistence hook** — lives in `~/.config/omarchy/hooks/theme-set.d/` to keep icon links intact and sync the wallpaper on switch

```bash
# Keep your existing bar configuration:
bash ~/.config/omarchy/themes/pixel-art/install.sh --no-bar
```

## Switching Bar Styles & Icon Packs

- **Menu Bar Style**: **Super + Alt + Space** → **Appearance** → **Menu Bar** → **Bar Style** → **Pill Bar** or **Original** (or via CLI: `omarchy bar use user.pill-bar` / `omarchy bar reset`)
- **Icon Pack**: **Super + Alt + Space** → **Appearance** → **Icons** → **Pixora** (alongside **Original**, **Papercraft**, and **Arcade**, or via CLI: `omarchy icons set pixora`)

## Wallpapers

Seven bundled pixel-art backgrounds live in [`backgrounds/`](backgrounds/) and install with the theme.

- **Super + Ctrl + Space** — open the background switcher
- Or **Super + Alt + Space** → **Appearance** → **Background**

If the desktop ever shows a stale image after a theme switch, refresh it manually:

```bash
omarchy-shell background refresh
```

## Top bar

`install.sh` deploys the pixel-art pill bar (`user.pill-bar`), which splits the bar into three oval pills (left, center, right) at 30px tall while supporting all Omarchy 4.6 features (`Opaque` / `Glassy` / `Clear` backgrounds, `centerBegin`/`center`/`centerEnd` sections, tray drawer, drag-to-reorder, and edge placement).

- Customize widgets by editing `~/.config/omarchy/shell.json`, dragging widgets on the bar, or via `omarchy plugin list`
- Change bar height with `[bar] size-horizontal` in `~/.config/omarchy/shell.toml`
- To restore a previous configuration, copy back the matching `*.bak.<timestamp>` file

## Color Palette

Based on a crafted dark palette:

| Role | Hex | Usage |
|---|---|---|
| Background | `#1D2021` | Base dark background |
| Foreground | `#D5C4A1` | Primary text |
| Red | `#CC241D` / `#EA6962` | Errors, destructive actions |
| Green | `#B8BB26` / `#A9B665` | Success |
| Yellow | `#D79921` / `#E78A4E` | Warnings |
| Blue | `#83A598` / `#7DAEA3` | Links, accents |
| Magenta | `#D3869B` | Secondary accent |
| Cyan | `#8EC07C` / `#89B482` | Information |
| Bright Text | `#EBDBB2` | High-contrast text |

## Credits

This theme bundles or configures assets from the following amazing open-source projects:

- **Pixora Icons** by [OcyOny](https://github.com/OcyOny/pixora-icons) - Licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
- **Gruvbox** — palette foundation for `colors.toml`.

## License

MIT
