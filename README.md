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

- It is also a lock screen: `qsgreet lock` locks your session with the same look,
over the wallpaper or your blurred desktop.

- Its settings are small TOML files that apply as you save them, and a mistake in them never
keeps you out. [hem](https://github.com/dimgerasimou/hem) can change them in a window.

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
paru -S qsgreet-git
```

`cd arch && makepkg -fsi` packages this folder instead, with your own changes.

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
multi-GPU laptops, `AQ_DRM_DEVICES` there chooses the GPU, if it isn't the one of
the laptop's own panel.

On laptops it also turns the built-in panel off while the lid is closed and
another monitor is connected, so the cursor and the form stay where you can
see them. If your panel's monitor rule isn't `eDP-1`, set `PANEL` to its
`output` (e.g. `"desc:AU Optronics"`).

`make install` never replaces an existing `/etc/qsgreet/hyprland.lua`. After
an update, compare yours with `/usr/share/doc/qsgreet/hyprland.lua` and copy
over what's new.

## Configure

| File | |
|---|---|
| `/etc/qsgreet/greeter.toml` | the login screen |
| `~/.config/qsgreet/lock.toml` | the lock screen |
| `/var/lib/qsgreet/theme/theme.toml` | the colors and the wallpaper of both, see [Theming](#theming) |

Everything in them is optional, and saving one applies it. `qsgreet options` lists every option
with its default, and so do the files in [config](config).

```toml
# /etc/qsgreet/greeter.toml
style = "top"
monitor = "DP-1"

[clock]
look = "glass"
time = "h:mm ap"
```

```toml
# ~/.config/qsgreet/lock.toml
style = "top"
screen_off = 30

[background]
show = "desktop"
```

What is wrong in a file is left at its default, and `qsgreet check` tells you the line. To see
what you are doing, open a preview in your own session; Esc closes it:

```sh
qsgreet preview
qsgreet preview lock
```

Tab completes the commands in zsh, bash and fish.

The login screen runs as the `greeter` user, which usually can't read your home
folder: keep pictures and fonts for it in system locations
(`/usr/share/backgrounds`, `/usr/share/fonts`).

### In a window

With [hem](https://github.com/dimgerasimou/hem), `hem settings greeter` and `hem settings lock`
have a page for each, and the quick settings of hem can have a `lock` button. To change
`greeter.toml` without root you have to be in the `qsgreet` group:

```sh
sudo usermod -aG qsgreet $USER
```

Then log in again.

### Styles

| `style` | |
|---|---|
| `"classic"` | the clock above a centred card |
| `"top"` | the clock at the top, the form at the bottom |
| `"corner"` | a big clock bottom left, the form bottom right |
| `"stack"` | hours over minutes, with the form beside them |
| `"panel"` | everything in a panel on the left |

Text on the wallpaper is light or dark, whichever is easier to read where the clock is, and the
wallpaper is dimmed as much as that text needs. `text` and `dim` in `[background]` change that.

## Lock screen

```sh
qsgreet lock
```

It locks the session through the compositor (`ext-session-lock`) and checks
your password with PAM's `login` service. Enter, Esc and the styles work as
on the login screen; there is no session to pick, and only your own user.

It has no buttons to turn off the computer, because anyone could do that with your work still
open. `buttons` in `lock.toml` adds them.

With `show = "desktop"` in `[background]` it shows what you had open, blurred. That needs
[grim](https://gitlab.freedesktop.org/emersion/grim). The text is white there, and bright windows
are darkened until it reads well, while dark ones stay as they are.

With `hypridle`:

```ini
general {
    lock_cmd = qsgreet lock
    before_sleep_cmd = loginctl lock-session
    inhibit_sleep = 3    # wait for the lock before sleeping
}
```

If the locker crashes the screen stays locked and it starts again. Hyprland
only lets it back in with `misc.allow_session_lock_restore = true`, so set
that in your own Hyprland config. Without it, unlocking takes another TTY.

## Theming

The colors and the wallpaper are in a folder of their own, so a theme switcher can change both
screens without root and without touching your options:

```
/var/lib/qsgreet/theme/theme.toml
/var/lib/qsgreet/theme/wallpaper.jpg
```

Members of the `qsgreet` group can write there. Add yourself and log in again:

```sh
sudo usermod -aG qsgreet $USER
```

```toml
background = "#1e1e2e"
surface = "#45475a"
text = "#cdd6f4"
accent = "#89b4fa"
error = "#f38ba8"
wallpaper = "wallpaper.jpg"

[wallpapers]
"DP-1" = "wide.png"
```

- The names of the colors are those of hem's `theme.toml`, and the other shades are made from them.
- A wallpaper is the name of a picture, GIF, WebP or video in that folder. Copy it there, since the
login screen can't read your home. `picture` in your options wins over it.
- Write files atomically (to a temporary name, then `mv`), so neither screen
reads half a file.

The cursor is drawn by the compositor, so it isn't part of `theme.toml`. Put the name of a cursor theme from `/usr/share/icons` in
`/var/lib/qsgreet/theme/cursor` and `/etc/qsgreet/hyprland.lua` applies it when the
greeter starts.

Anyone in the group can change what every user sees before logging in, and the options of the
login screen, so only add people you'd trust with that.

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
qsgreet preview         # or, from this folder: make preview
```

Nobody is logged in from it, and nothing is turned off. Esc on an empty password field closes it.

For screenshots, `make demo` does the same with made-up users, sessions
and hostname instead of yours. `make preview SCREEN=lock` and `make demo SCREEN=lock` show the
lock screen.

## Change it

`src/schema` describes every option once: its type, default, limits and explanation. Run
`make examples` after changing it. `src/config/toml.js` and `check.js` are the same as in hem.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
