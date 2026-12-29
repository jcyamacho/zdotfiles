# ghostty

Installs the [Ghostty](https://ghostty.org/) terminal with a bundled config and
the [Monaspace](https://monaspace.githubnext.com/) font, and adds commands to
edit and restore the config.

## Commands

| Command | Description |
| --- | --- |
| `install-ghostty` | Install the `font-monaspace` and `ghostty` casks, and copy the bundled config if you have none |
| `uninstall-ghostty` | Uninstall the `ghostty` cask, then ask whether to delete `~/.config/ghostty` (default no) |
| `ghostty-config` | Open `~/.config/ghostty/config` in `$EDITOR` |
| `ghostty-restore-config` | Replace `~/.config/ghostty/config` with the bundled config |

`install-ghostty` exists only while the `ghostty` cask is not installed, and
adopts an app installed from the website. The other commands exist only once
the cask is installed.

## Configuration Paths

| Purpose | Path |
| --- | --- |
| Config directory | `~/.config/ghostty` |
| Config file | `~/.config/ghostty/config` |
| Bundled config | [`plugins/ghostty/config`](config) |

## Bundled Configuration

The bundled [`config`](config) uses the Monaspace Neon font and the
`Catppuccin Mocha` theme, which Ghostty includes. To use another theme, run
`ghostty +list-themes` in a Ghostty window and set `theme` in your config to one
of the names that it lists.

## Notes

- `install-ghostty` copies the bundled config only when none of `config` or
  `config.ghostty` exists in `~/.config/ghostty` or, on macOS,
  `~/Library/Application Support/com.mitchellh.ghostty`. A reinstall keeps the
  config an uninstall kept. `ghostty-restore-config` overwrites it without
  asking.
- `ghostty-restore-config` also deletes `config` and `config.ghostty` from
  `~/Library/Application Support/com.mitchellh.ghostty` on macOS. Ghostty loads
  those files after `~/.config/ghostty/config`, so their values would override
  the bundled ones ([Ghostty config docs](https://ghostty.org/docs/config)).
- `uninstall-ghostty` leaves the Monaspace font installed.
