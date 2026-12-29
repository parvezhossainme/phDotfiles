# phDotfiles

Personal Arch Linux + Hyprland desktop setup, designed to be installed from
scratch on a fresh Arch base system and kept in sync with this repository.

- GitHub: https://github.com/parvezhossainme/phDotfiles
- Branch: `main`
- Clone target: `~/.mydotfiles/phDotfiles`
- License: GPL-3.0 (see `LICENSE` and `NOTICE`)

## Design

The desktop look and behavior are the point of this repo and are preserved:

- Quickshell Kasumi status bar as the active default (`settings/statusbar` is
  `quickshell`), with screen frame, workspaces, system stats and power button.
  Waybar remains available as the alternative bar (switch it from the Settings
  menu); its shipped themes include `ph-minimal`.
- Hyprlock lock screen with blurred wallpaper, clock, user name and avatar.
- Kasumi login screen on greetd (optional, installed by default).
- Hyprland keybindings, monitors, workspaces, gaps, borders, rounding, blur,
  shadows and window rules.
- Quickshell sidebar, calendar, power menu, wallpaper picker, welcome window,
  dock, statusbar and overview.
- Rofi launcher, screenshot menu, SwayNC notifications and Wlogout power menu.

## Repository layout

```text
dotfiles/                  home configuration tree installed by symlink
  .config/hypr/            Hyprland Lua config, keybindings, monitors, rules
  .config/waybar/          Waybar config, modules and themes
  .config/quickshell/      bundled Quickshell desktop apps
  .config/phdotfiles/      settings, scripts, bin helpers, assets, themes
  .config/rofi/            launcher and menus
  .config/swaync/          notifications
  .config/kitty/           terminal
  .config/gtk-*/, qt6ct/   desktop theming
apps/                      phme-apps, phme-docker, phme-gpu CLIs
assets/fonts/              bundled Fira Sans, Fira Code and Material Icons
system/kasumi-greeter/     greetd and Kasumi config templates
setup/                     installer modules and package manifests
install.sh                 fresh-install entry point
```

## Fresh install

Start from a booted Arch Linux base install where disk, bootloader, user and
sudo are already configured. Log in as your normal user and run:

```bash
git clone https://github.com/parvezhossainme/phDotfiles.git ~/.mydotfiles/phDotfiles
cd ~/.mydotfiles/phDotfiles
./install.sh
```

The installer is idempotent and asks for sudo only for system changes. It:

1. Installs the official packages in `setup/packages-official.txt`, then the
   optional AUR packages in `setup/packages-aur.txt` through `paru` (bootstrapping
   `paru-bin` if no AUR helper exists).
2. Installs the bundled fonts, Kora icons, Bibata-Modern-Ice cursor and
   oh-my-posh from pinned downloads with SHA-256 checks.
3. Symlinks the home dotfiles, `~/.config/*`, `~/wallpapers` and the personal
   CLIs into the repo. Existing files are backed up first.
4. Enables NetworkManager, Bluetooth, power-profiles-daemon, sets zsh as the
   login shell, and applies the monitor profile only when the connected outputs
   match the shipped `eDP-1` + `HDMI-A-1` laptop profile. Other hardware gets an
   automatic monitor fallback.
5. Installs and enables the Kasumi login screen on greetd. Use
   `./install.sh --no-greeter` to skip it.

Useful flags:

```bash
./install.sh --dry-run       # print the plan, change nothing
./install.sh --yes           # no confirmation prompts
./install.sh --no-greeter    # keep the current login manager
./install.sh --skip-packages # re-run without installing packages
```

After installation, log out and back in. The installer writes a log to
`~/.local/state/phdotfiles/install.log` and keeps backups under
`~/.local/state/phdotfiles/backups/<timestamp>/`.

## Updating the live config

The live configuration is symlinked from this repo, so editing files here (or
through the running desktop) updates the live setup directly.

```bash
cd ~/.mydotfiles/phDotfiles
git status
git diff
git add -A
git commit -m "Update config"
git push origin main
```

To pull changes on another machine:

```bash
cd ~/.mydotfiles/phDotfiles
git pull --ff-only
hyprctl reload
```

## Migrating from the old phme.dev-dotfiles checkout

`setup/migrate-live.sh` moves live symlinks and runtime state from the old
checkout to phDotfiles, keeps a backup, and retires the old external app installs
without deleting the old repo.

```bash
cd ~/.mydotfiles/phDotfiles
./setup/migrate-live.sh --dry-run
./setup/migrate-live.sh
```

Then log out and back in.

## Settings and scripts

- App launchers/terminal/file manager: `~/.config/phdotfiles/settings/`
- Settings menu: `~/.config/phdotfiles/bin/ph-settings` (or `settings` in the
  shell). It opens a Rofi menu for Waybar themes, wallpaper, theme mode,
  display mode, network, Bluetooth, updates, config editing and locking.
- Wallpaper: `~/.config/phdotfiles/scripts/ph-wallpaper`
- Power actions: `~/.config/phdotfiles/scripts/ph-power`
- System update: `~/.config/phdotfiles/scripts/ph-install-system-updates`
- Waybar themes: `~/.config/waybar/themes/` and `waybar/themeswitcher.sh`
- Hyprland config entry point: `~/.config/hypr/hyprland.lua`
- Hyprland keybindings: `~/.config/hypr/conf/keybindings/default.lua`
- Monitors/workspaces: `~/.config/hypr/monitors.lua` and `workspaces.lua`

Runtime caches live in `~/.cache/phdotfiles/`. The install log and backups
live in `~/.local/state/phdotfiles/`.

## Keybindings

Source: `dotfiles/.config/hypr/conf/keybindings/default.lua` (`mainMod = SUPER`).
Commented-out binds are not listed.

### Applications and tools

| Shortcut | Action |
| --- | --- |
| `SUPER + Enter` | Open terminal |
| `SUPER + B` | Open browser |
| `SUPER + E` | Open file manager |
| `SUPER + A` | Open application launcher (Rofi) |
| `SUPER + V` | Open clipboard manager (cliphist) |
| `SUPER + CTRL + C` | Open Calendar widget (Quickshell) |
| `SUPER + CTRL + K` | Show keybindings |
| `SUPER + CTRL + S` | Toggle sidebar widget (Quickshell) |
| `SUPER + Tab` | Open Select Window overview |
| `SUPER + CTRL + T` | Open Waybar theme switcher |
| `CTRL + ALT + T` | Open Select Theme window menu |

### Workspaces

| Shortcut | Action |
| --- | --- |
| `SUPER + 1..0` | Focus workspace 1..10 |
| `SUPER + SHIFT + 1..0` | Move active window to workspace 1..10 |
| `SUPER + mouse scroll down` | Switch to next workspace |
| `SUPER + mouse scroll up` | Switch to previous workspace |
| `SUPER + ALT + F` | Toggle special workspace `magic` |
| `SUPER + ALT + S` | Toggle window in/out of special workspace `magic` |

### Window management

| Shortcut | Action |
| --- | --- |
| `SUPER + Q` | Kill active window |
| `SUPER + SHIFT + Q` | Quit active window and all open instances |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + M` | Toggle maximize window |
| `SUPER + T` | Toggle floating |
| `SUPER + SHIFT + T` | Toggle floating for all windows on workspace |
| `SUPER + ALT + T` | Toggle floating + pinned |
| `SUPER + G` | Toggle window group |
| `SUPER + J` | Toggle split |
| `SUPER + K` | Swap split |
| `SUPER + Arrow Keys` | Move focus (left/right/up/down) |
| `SUPER + SHIFT + Arrow Keys` | Resize active window (keyboard, 100px steps) |
| `SUPER + ALT + Arrow Keys` | Swap tiled window in direction |
| `SUPER + mouse drag` | Move window |
| `SUPER + mouse right-drag` | Resize window |

### Screenshots and OCR

| Shortcut | Action |
| --- | --- |
| `SUPER + PRINT` | Screenshot menu (Copy / Save / Copy+Save / Edit with `swappy`) |
| `SUPER + S` | Instant full-screen screenshot |
| `SUPER + SHIFT + S` | Instant area screenshot + copy |
| `SUPER + ALT + A` | Extract text from area (OCR via `tesseract`) |

### System, theme and wallpaper

| Shortcut | Action |
| --- | --- |
| `SUPER + CTRL + P` | Open the Quickshell session power menu |
| `SUPER + CTRL + L` | Lock screen |
| `SUPER + CTRL + R` | Reload Hyprland configuration (`hyprctl reload`) |
| `SUPER + SHIFT + R` | Reload Hyprland config (script) |
| `SUPER + SHIFT + B` | Reload the active status bar (Waybar or Kasumi) |
| `SUPER + CTRL + B` | Toggle the active status bar (Waybar or Kasumi) |
| `SUPER + SHIFT + M` | Toggle light/dark theme |
| `SUPER + ALT + G` | Toggle game mode (gaps become 0) |
| `SUPER + SHIFT + H` | Toggle Hyprsunset (night light) |
| `SUPER + SHIFT + W` | Change wallpaper (random) |
| `SUPER + CTRL + W` | Open wallpaper selector |
| `SUPER + ALT + W` | Start random wallpaper automation |
| `SUPER + P` / `XF86Display` | Cycle display mode |

### Media and hardware keys

| Key | Action |
| --- | --- |
| `Volume Up / Down` | Raise / lower volume 5% (`wpctl`) |
| `Volume Mute` | Mute audio |
| `Mic Mute` | Mute microphone |
| `Brightness Up / Down` | Increase / decrease brightness 5% (`brightnessctl`) |
| `Next / Play / Pause / Prev` | Media playback control (`playerctl`) |
| `Fn + F4` | Cycle keyboard backlight (`asusctl`) |
| `Fn + F10` | Toggle touchpad |
| `Fn + F12` | Toggle airplane mode |

## Personal CLIs

`apps/phme-apps`, `apps/phme-docker` and `apps/phme-gpu` are linked into
`~/.local/bin` by the installer. See their `--help` output for usage.

## Rollback

- The installer backs up every conflicting path to
  `~/.local/state/phdotfiles/backups/<timestamp>/`.
- The migration script keeps its map and backups in the same directory and
  never deletes the old repo.
- To revert the login screen, disable `greetd.service` and re-enable the
  previous display manager recorded in `/etc/kasumi-greeter/previous-dm`, or
  restore `/etc/greetd/config.toml.before-phdotfiles`.
- A Timeshift snapshot taken before migration is the fastest full rollback.

## Notes

- Waybar first-click fix: `~/.config/phdotfiles/bin/lspci` caches the static
  `lspci -vnn` output in `$XDG_RUNTIME_DIR` so Hyprland's `systeminfo` answers
  quickly on the first workspace click after login. Hyprland puts
  `~/.config/phdotfiles/bin` first on its `PATH`.
- The monitor, workspace and ASUS function-key profiles are specific to the
  laptop this repo was built on. Other machines get automatic monitor setup.
- No Flatpak dependency is required. Optional Flatpak support is only detected
  if the user installs it.
