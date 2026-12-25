# qsgreet

A lightweight login screen for [greetd](https://sr.ht/~kennylevinsen/greetd/), written in
QML with [Quickshell](https://quickshell.org) and running inside a minimal
[Hyprland](https://hypr.land).

![qsgreet](assets/screenshot.png)

- `qsgreet` works like you would expect of a simple greeter. It's lightweight, reads sessions
from `/usr/share/wayland-sessions` and works with `greetd`'s PAM stack so keyrings and
friends works as usual.

- Most importantly `Hyprland` does the monitor setup, so multi-GPU laptops with multiple
monitors **just work**.

- Wallpapers can be still images, animated GIF/WebP or looping videos (mp4, webm, mkv),
and everything fades in together once the wallpaper is ready.

- It is also a lock screen: `qsgreet --lock` locks your session with the same look,
over the wallpaper or your blurred desktop.

- There is a single config file, where wallpaper, blur, fonts, clock format and colours live,
in `/etc/qsgreet/config.json`, and applies edits live.

## Keys

| Key | Action |
|---|---|
| Enter | log in |
| Esc | close the session list, else clear the password |
| Up / Down | previous / next user |
| Tab / Shift+Tab | next / previous session |

## Install

### Arch Linux

```sh
paru -S qsgreet-git   # or: yay -S qsgreet-git
```

### Anywhere else

Needs `greetd`, `Hyprland 0.55+ (Lua config)`, `Quickshell` and a Nerd Font
symbols font (`Symbols Nerd Font`), plus Qt's shader compiler (`qsb`, from
`qt6-shadertools` or your distro's equivalent) to build. Then run:

```sh
make
sudo make install
```

If `qsb` lives somewhere else, pass it: `make QSB=/path/to/qsb`.

## Set up `greetd`

```ini
# /etc/greetd/config.toml
[terminal]
vt = 1

[default_session]
command = "start-hyprland -- --config /etc/qsgreet/hyprland.lua >/dev/null 2>&1"
user = "greeter"
```

Then disable your current display manager and `systemctl enable greetd`.

`/etc/qsgreet/hyprland.lua` is the compositor the greeter runs in: put your
monitor layout there (same syntax as your own Hyprland config). On
multi-GPU laptops, set `AQ_DRM_DEVICES` there so the greeter renders on the
integrated GPU.

On laptops it also turns the built-in panel off while the lid is closed and
another monitor is connected, so the cursor and the form stay where you can
see them. If your panel's monitor rule isn't `eDP-1`, set `PANEL` to its
`output` (e.g. `"desc:AU Optronics"`).

`make install` never replaces an existing `/etc/qsgreet/hyprland.lua`. After
an update, compare yours with `/usr/share/doc/qsgreet/hyprland.lua` and copy
over what's new.

## Configure

`/etc/qsgreet/config.json`. Every key is optional.

| Key | Default | |
|---|---|---|
| `layout` | `"main"` | `"main"`: form on the primary monitor only. `"mirror"`: form on every monitor (typing still goes to the primary) |
| `style` | `"classic"` | how the screen is arranged, see [Styles](#styles): `"classic"`, `"top"`, `"corner"`, `"stack"` or `"panel"` |
| `primary` | `""` | output name (`"DP-1"`) or part of the monitor model (`"ULTRAGEAR"`); empty = the biggest monitor. Gets the keyboard and the cursor |
| `quietSession` | `true` | send the session's console output to `/dev/null` so it doesn't flash on screen |
| `showHostname` | `true` | show the machine's name in the bottom-left corner |
| `showBattery` | `true` | show the battery next to it (only on machines with one) |
| `showPower` | `true` | show the suspend, reboot and power off buttons. The lock screen hides them unless `lock.json` sets this to `true` |
| `avatar` | `"initial"` | users without a picture: `"initial"` (first letter on an accent circle) or `"icon"` (an outline person) |
| `allowEmptyPassword` | `false` | let Enter log in with an empty password, for users without one (off, because a stray Enter counts as a failed attempt for faillock) |
| `idleTimeout` | `300` | seconds without input before the monitors turn off (any key or mouse move wakes them, and clears the password), `0` = never |
| `wallpaper` | `""` | image, GIF/WebP or video readable by the `greeter` user, empty = see `gradient`. Videos need QtMultimedia (`qt6-multimedia`) |
| `background` | `"wallpaper"` | lock screen only: `"wallpaper"`, or `"desktop"` for the windows you had open, blurred |
| `wallpapers` | `{}` | per-monitor wallpapers, overriding `wallpaper`: `{ "DP-1": "/path", "ULTRAGEAR": "/path" }` (output name or part of the model) |
| `wallpaperFill` | `"crop"` | `"crop"` (fill the screen), `"fit"` (whole picture, borders in the `background` colour) or `"stretch"` |
| `wallpaperBlur` | `0` | blur the wallpaper itself, 0 to 1 (`blur` is only behind the form) |
| `gradient` | `true` | with no wallpaper, draw a soft gradient from the theme colours; `false` = plain `background` colour |
| `dim` | `0.3` | how much `wallTint` covers the wallpaper, 0 to 1 |
| `blur` | `64` | blur strength behind the form, its fields and the buttons; `0` = off |
| `radius` | `18` | corner radius of the form |
| `scale` | `1` | size of everything on the screen: `0.9` is 10% smaller |
| `font` | `"sans-serif"` | any fontconfig name |
| `iconFont` | `"Symbols Nerd Font"` | font for the icons |
| `clock` | `"solid"` | `"glass"` lets the blurred wallpaper show through the clock and date (not in the `"panel"` style) |
| `timeFormat` | `"HH:mm"` | [Qt date/time format](https://doc.qt.io/qt-6/qml-qtqml-qt.html#formatDateTime-method) |
| `dateFormat` | `"dddd d MMMM"` | |
| `colors` | Catppuccin Mocha | `background`, `surface`, `field`, `hover`, `muted`, `subtext`, `text`, `accent`, `error`, and for what sits directly on the wallpaper `wallText` (empty = `text`) and `wallTint` (empty = `background`) |
| `theme` | `"/var/lib/qsgreet/theme/theme.json"` | theme overlay written by another tool, see [Theming](#theming); `""` = off |

The greeter runs as the `greeter` user, which usually can't read your home
folder: keep the wallpaper and fonts in system locations
(`/usr/share/backgrounds`, `/usr/share/fonts`).

### Styles

| `style` | |
|---|---|
| `"classic"` | the clock above a centred card |
| `"top"` | the clock at the top, the form at the bottom |
| `"corner"` | a big clock bottom left, the form bottom right |
| `"stack"` | hours over minutes, with the form beside them |
| `"panel"` | everything in a panel on the left |

If the clock is hard to read on a wallpaper, change `wallText` and `wallTint`,
or raise `dim`. A light theme on a dark wallpaper usually needs a light
`wallText` and a dark `wallTint`.

## Lock screen

```sh
qsgreet --lock
```

It locks the session through the compositor (`ext-session-lock`) and checks
your password with PAM's `login` service. Enter, Esc and the layouts work as
in the greeter; there is no session to pick, and only your own user.

It reads the greeter's config and theme. To make something different on the
lock screen, put just those keys in `~/.config/qsgreet/lock.json`, which wins
over both:

```json
{
  "background": "desktop",
  "idleTimeout": 30
}
```

`"desktop"` needs [grim](https://gitlab.freedesktop.org/emersion/grim). The
text is white there, and bright windows are darkened until it reads well, while
dark ones stay as they are. `dim` in `lock.json` darkens everything on top of
that (0 to 1, none by default).

With `hypridle`:

```ini
general {
    lock_cmd = qsgreet --lock
    before_sleep_cmd = loginctl lock-session
    inhibit_sleep = 3    # wait for the lock before sleeping
}
```

If the locker crashes the screen stays locked and it starts again. Hyprland
only lets it back in with `misc.allow_session_lock_restore = true`, so set
that in your own Hyprland config. Without it, unlocking takes another TTY.

## Theming

Theme switchers can restyle the greeter without root, through an overlay
file that the greeter watches next to its own config:

```
/var/lib/qsgreet/theme/theme.json
/var/lib/qsgreet/theme/wallpaper.jpg
```

Members of the `qsgreet` group can write that folder (the package creates
both). Add yourself and log in again:

```sh
sudo usermod -aG qsgreet $USER
```

`theme.json` takes the look keys of `config.json`, and any key it sets wins
over the config. Everything is optional:

```json
{
  "style": "top",
  "colors": { "accent": "#89b4fa", "surface": "#1e1e2e", "wallText": "#ffffff" },
  "wallpaper": "wallpaper.jpg",
  "wallpapers": { "DP-1": "wide.png" },
  "wallpaperFill": "crop",
  "wallpaperBlur": 0,
  "gradient": true,
  "dim": 0.3,
  "blur": 64,
  "radius": 18,
  "scale": 1,
  "font": "Inter",
  "iconFont": "Symbols Nerd Font",
  "clock": "solid"
}
```

- Wallpapers are plain file names inside the theme folder (copy them there,
since the greeter can't read your home). Images and GIF/WebP only, no videos.
- A theme that sets `wallpaper` or `wallpapers` replaces the config's
per-monitor wallpapers.
- Colours are `#RRGGBB` or `#AARRGGBB`. Bad values are skipped, so the
config's value stays.
- Write files atomically (to a temporary name, then `mv`), so the greeter
never reads half a file.

The cursor is drawn by the compositor, not the greeter, so it isn't part of
`theme.json`. Put the name of a cursor theme from `/usr/share/icons` in
`/var/lib/qsgreet/theme/cursor` and `/etc/qsgreet/hyprland.lua` applies it when the
greeter starts.

Anyone in the group can change what every user sees before logging in, so
only add people you'd trust with that.

## User pictures

Each user's picture comes from AccountsService, like in most other greeters:
the `Icon=` line of `/var/lib/AccountsService/users/LOGIN` when the greeter
can read it, else `/var/lib/AccountsService/icons/LOGIN`. `~/.face` is not
used, since the greeter can't read your home folder.

To set one without running the AccountsService daemon:

```sh
sudo install -Dm644 picture.png /var/lib/AccountsService/icons/$USER
```

## Try it without logging out

```sh
make preview
```

Runs the greeter in your current Hyprland session with `config/config.json`.
Logging in is disabled outside greetd. Esc on an empty password field quits.

For screenshots, `make demo` does the same with made-up users, sessions
and hostname instead of yours.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
