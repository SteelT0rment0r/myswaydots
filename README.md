# myswaydots

My Sway rice on Void Linux, built around a pywal color pipeline and a set of
rofi menus.

<img width="1024" height="576" alt="image" src="https://github.com/user-attachments/assets/caf46c86-0506-4a66-810a-13ddeda54224" />


## Components

- **Sway** (`~/.config/sway`) with a launch script that runs
  `sway --unsupported-gpu` (NVIDIA) inside `dbus-run-session`
- **Waybar** (`~/.config/waybar`): workspaces, MPD widget, MPRIS, tray, a
  notification bell (mute state + click to open history), a squared volume
  slider in the accent color, backlight, bluetooth, network, battery
- **Rofi** (`~/.config/rofi`): launcher, powermenu, network, bluetooth,
  screenshot, power-profile, wallpaper picker, notification history,
  clipboard history
- **Sway scripts** (`~/.config/sway/scripts`): pywal wallpaper pipeline,
  rofi helpers, notification history capture, clipboard watcher
- **Mako** (`~/.config/sway/mako`) for notifications, with a
  `do-not-disturb` mode used by the mute toggle
- **MPD + rmpc** on port `6601` (`~/.config/mpd`, `~/.config/rmpc`)
- **Kitty / Foot**, **fastfetch**, **btop**, **nvim**, **zsh**

## Dependencies

```
sway swaybg waybar rofi mako mpd rmpc kitty foot fastfetch btop htop neovim
python3 pywal ImageMagick grim slurp wl-clipboard playerctl brightnessctl
wireplumber pipewire power-profiles-daemon inotify-tools jq
NetworkManager (nmcli) bluez (bluetoothctl)
```

Fonts: **Maple Mono NF** (Nerd Font) plus `Noto Sans Mono CJK JP` for CJK
fallback. A starter set of wallpapers ships in `home/Pictures/Wallpapers`
(installed to `~/Pictures/Wallpapers` by the `cp -r` below); drop your own
in there too — the wallpaper picker scans it.

## Install

```sh
git clone github.com/SteelT0rment0r/myswaydots.git
cd myswaydots
cp -r home/. ~/
```

That merges the config into your home directory. Review what already exists
there first (or back it up) - `cp` will overwrite same-named files.

Then log out and back in or reboot.

## Keybinds

| Keys | Action |
|---|---|
| `Mod+Return` | terminal (foot) |
| `Mod+d` | rofi launcher |
| `Mod+z` | LibreWolf |
| `Mod+e` | file manager (dolphin or thunar) |
| `Mod+Shift+f` | yazi in foot |
| `Mod+w` | wallpaper picker |
| `Mod+v` | notification history |
| `Mod+c` | clipboard history |
| `Mod+x` | powermenu |
| `Mod+n` / `Mod+b` | network / bluetooth menus |
| `Mod+Shift+s` | screenshot menu |
| `Mod+p` | power profile menu |
| `Mod+Shift+c` | reload sway |
| `Mod+Shift+e` | exit sway |
| `Mod+{1..8}` | workspaces |
| `Mod+space` | toggle floating |

In the notification and clipboard menus: `Del` deletes the focused entry,
`Shift+Del` clears the history, `Enter` copies (clipboard menu) and the
notification menu's top row toggles notification mute.

## How the theming works

`pywal-wallpaper` watches `~/.local/state/wallpaper`, runs `wal` to build a
palette in `~/.cache/wal`, then `generate-colors` renders
`~/.config/wal/templates/*` into that cache (and into
`~/.config/waybar/colors.css` / `~/.config/rofi/shared/colors.rasi`). Sway,
kitty, foot, waybar, rofi and zsh all read from those files, so a new
wallpaper recolors everything.

## Layout

```
home/
├── .config/
│   ├── btop/         # config + pywal theme
│   ├── fastfetch/
│   ├── fontconfig/
│   ├── foot/
│   ├── gtk-3.0/ gtk-4.0/
│   ├── kitty/
│   ├── mpd/          # music dir ~/Music, port 6601
│   ├── nvim/
│   ├── rmpc/
│   ├── rofi/
│   ├── sway/         # config, launch, scripts, mako config
│   ├── swaylock/
│   ├── wal/templates/
│   ├── waybar/
│   └── xsettingsd/
├── .local/share/wayland-sessions/sway.desktop
├── Pictures/Wallpapers/  # starter wallpapers for the picker
└── .zshrc
```
