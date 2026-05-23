# wallpaper-changer

Rotate GNOME desktop wallpapers from a directory, automatically or on demand.

## Requirements

- GNOME desktop (Ubuntu, Fedora, Arch + GNOME, etc.)
- `bash` >= 4.0
- systemd user services (enabled by default on all modern distributions)

No external dependencies beyond what ships with GNOME.

## Install

```bash
git clone https://github.com/YOUR_USER/wallpaper-changer.git
cd wallpaper-changer
./install.sh
```

The installer prompts for:
1. **Wallpaper directory**  (default: `~/Pictures/wallpapers`)
2. **Change interval**      (default: `10` minutes)
3. **Mode**: `random` or `sequential`

It copies the script to `~/.local/bin/`, installs a systemd user service,
and starts the daemon.

## Usage

```
wallpaper-changer <command> [args...]
```

| Command              | Description                                   |
|----------------------|-----------------------------------------------|
| `next`               | Advance to the next wallpaper (respects mode) |
| `random`             | Pick a random wallpaper immediately           |
| `list`               | List wallpapers (`*` marks the current one)   |
| `status`             | Show config, image count, daemon state        |
| `start [minutes]`    | Start / restart the daemon                    |
| `stop`               | Stop the daemon and disable auto-start        |
| `restart`            | Restart the running daemon                    |
| `set-dir <dir>`      | Change the wallpaper directory                |
| `set-mode <mode>`    | Set mode: `random` or `sequential`            |
| `set-interval <n>`   | Set interval in minutes                       |

### Examples

```bash
wallpaper-changer start 15        # change every 15 minutes
wallpaper-changer next            # skip to the next wallpaper now
wallpaper-changer set-mode sequential
wallpaper-changer restart         # apply changed configuration
wallpaper-changer stop            # turn everything off
```

## Supported image formats

JPEG (`.jpg`, `.jpeg`), PNG (`.png`), BMP (`.bmp`), WebP (`.webp`).

## How it works

A **systemd user service** runs the script in daemon mode.
Each cycle the daemon reads the configuration file, scans the wallpaper
directory for images, picks the next one according to the current mode,
and sets it via `gsettings`.

Manual commands (`next`, `random`) modify a shared **state file**, so
the daemon stays aware of which wallpaper is "current" even across
interactive changes.

| File                                          | Purpose                       |
|-----------------------------------------------|-------------------------------|
| `~/.config/wallpaper-changer/config`          | Configuration (key=value)     |
| `~/.config/wallpaper-changer/state`           | Current wallpaper path        |
| `~/.config/wallpaper-changer/log`             | Timestamped change log        |

## Service management

```bash
systemctl --user status wallpaper-changer       # is it running?
systemctl --user stop wallpaper-changer         # stop temporarily
systemctl --user disable wallpaper-changer      # disable auto-start
journalctl --user -u wallpaper-changer -f       # follow logs
```

## Uninstall

```bash
wallpaper-changer stop
rm ~/.local/bin/wallpaper-changer
rm ~/.config/systemd/user/wallpaper-changer.service
rm -rf ~/.config/wallpaper-changer
systemctl --user daemon-reload
```

## License

MIT
