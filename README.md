# myswaydots

My Sway rice on Void Linux, built around a pywal color pipeline and a set of
rofi menus.

desktop inspired by ~> https://github.com/archcraft-os/archcraft-sway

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
  rofi helpers, notification history capture, clipboard watcher,
  `browser-theme` (pywal colors in Firefox-based browsers)
- **Mako** (`~/.config/sway/mako`) for notifications, with a
  `do-not-disturb` mode used by the mute toggle
- **Idle handling** (`swayidle`): locks after 5 min of inactivity via
  `current_lock` (wallpaper + pywal colors + your username) and suspends
  after 10 min. `Mod+Shift+C` toggles caffeine mode - a coffee icon appears
  in the waybar next to the notification bell while it's on, and idle
  lock/suspend are paused until you toggle it off
- **MPD + rmpc** on port `6601` (`~/.config/mpd`, `~/.config/rmpc`)
- **Kitty / Foot**, **fastfetch**, **btop**, **nvim**, **zsh**

## Dependencies

```
sway swaybg swayidle waybar rofi mako mpd rmpc kitty foot fastfetch btop htop neovim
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

Then log out and back in or reboot. To also theme Firefox-based browsers
with the palette, run `~/.config/sway/scripts/browser-theme` once and
restart the browser (details under *Browser theming* below).

### Power note

The powermenu (`Mod+x`) and the idle suspend go through `loginctl`, which is
how power management works on Void's runit setup (elogind). It also works on
systemd, but if you prefer the native tools, swap `loginctl reboot`,
`loginctl poweroff` (in `home/.config/sway/scripts/rofi_powermenu`) and
`loginctl suspend` (in the `swayidle` line of `home/.config/sway/config`)
for `systemctl reboot`, `systemctl poweroff` and `systemctl suspend`.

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
| `Mod+Shift+c` | toggle caffeine mode (idle lock/suspend) |
| `Mod+Shift+r` | reload sway |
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

### Browser theming

Any Firefox-based browser that reads `userChrome.css` follows the palette -
LibreWolf, Firefox, Waterfox, Floorp, Zen, Mullvad - through two paths:

- **userChrome.css** (works everywhere): on every wallpaper change
  `pywal-wallpaper` writes the color rules into each profile it finds as a
  marked block in `chrome/userChrome.css` (edits outside the block are
  preserved), so even browsers that refuse unsigned extensions get themed.
  Colors appear on the next browser start. The block only goes into
  profiles where the live extension is *not* active - its `!important`
  rules would otherwise freeze the toolbar until restart instead of
  letting the extension recolor it live.
- **Live**: a tiny local extension ("Pywal Live Theme") plus a native
  messaging host (`pywal-native-host`) push `~/.cache/wal/colors.json` into
  the browser the moment it changes. This needs a browser that accepts
  unsigned extensions (LibreWolf, Waterfox, ... - release Firefox enforces
  signing and skips it).

Wire it up once after installing, then restart the browser(s):

```sh
~/.config/sway/scripts/browser-theme
```

It discovers every Firefox-family profile (no hardcoded paths - it scans
`~/.mozilla/firefox`, `~/.librewolf`, `~/.config/librewolf`, `~/.waterfox`,
`~/.floorp`, `~/.zen`, `~/.mullvad-browser`), generates the native-host
manifest for each browser, builds the extension from the text sources in
`~/.config/sway/browser/`, installs the static `userChrome.css` (square
corners, Maple Mono) and merges the needed prefs into each `user.js`.
Re-running it is safe; `browser-theme status` shows what's in place.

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
│   ├── sway/         # config, launch, scripts, mako config, browser theme
│   ├── swaylock/
│   ├── wal/templates/
│   ├── waybar/
│   └── xsettingsd/
├── .local/share/wayland-sessions/sway.desktop
├── Pictures/Wallpapers/  # starter wallpapers for the picker
└── .zshrc
```
