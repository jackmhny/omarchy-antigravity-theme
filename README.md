# omarchy-antigravity-theme

Automatically sync your active [Omarchy](https://omarchy.org/) theme to the **Google Antigravity** desktop app — with **instant live retinting** and zero restarts.

![Live Omarchy to Google Antigravity theme sync](https://github.com/jackmhny/omarchy-antigravity-theme/releases/download/v1.0.0/demo-readme.gif)

Whenever you switch themes with `omarchy theme set <theme>` (or from the Omarchy theme picker), Antigravity's dark/light mode, surfaces, sidebar, cards, borders, window frame, accent color, and matching code-block syntax palette update immediately.

## Quick Install

```bash
curl -fsSL https://raw.githubusercontent.com/jackmhny/omarchy-antigravity-theme/main/install.sh | bash
```

Or from a local clone:

```bash
git clone https://github.com/jackmhny/omarchy-antigravity-theme.git
cd omarchy-antigravity-theme
./install.sh
```

### Manual Install

```bash
omarchy hook install theme-set hooks/theme-set.d/20-antigravity-sync
~/.config/omarchy/hooks/theme-set.d/20-antigravity-sync
```

### Requirements

* [Omarchy](https://omarchy.org/) Linux
* [Google Antigravity](https://antigravity.google/) desktop app (`~/.gemini/config/` initialized)
* `jq` (pre-installed on Omarchy)

## How It Works

1. Omarchy runs all executable scripts in `~/.config/omarchy/hooks/theme-set.d/` on every theme change.
2. `20-antigravity-sync` reads the active palette (`mode`, `background`, `foreground`, `accent`) from `~/.local/state/omarchy/current/theme/colors.toml` via `omarchy-theme-color` (with a built-in TOML fallback for older Omarchy installs).
3. It acquires a lock (`flock`) and atomically updates `userSettings.themeMode` and `userSettings.customThemeSeedsDark` / `customThemeSeedsLight` inside `~/.gemini/config/config.json`, preserving all other settings and `0600` file permissions.
4. Antigravity's `language_server` watches `~/.gemini/config/config.json` on disk (`fsnotify`) and pushes theme updates straight to every open Electron window. Electron's preload script then syncs the native window frame color to `--background` automatically.

### Syntax Highlighting Presets

In addition to applying Omarchy's exact `background`, `foreground`, and `accent` colors (from which Antigravity derives surfaces, sidebars, cards, borders, muted text, and WCAG-contrasted button text), the hook maps matching Omarchy themes to Antigravity's built-in Prism syntax highlighting presets:

| Omarchy Theme | Antigravity Syntax Preset |
| :--- | :--- |
| `catppuccin` / `catppuccin-latte` | `Catppuccin` |
| `tokyo-night` | `Tokyo Night` |
| `nord` | `Nord` |
| `gruvbox` | `Gruvbox Material` |
| `everforest` | `Everforest` |
| `dracula` | `Dracula` |
| `monokai` | `Monokai` |
| `one-dark*` / `one-light*` | `One Dark Pro` / `One Light` |
| `solarized*` | `Solarized Dark` / `Solarized Light` |
| `vesper` | `Vesper` |
| Any other / custom theme | Default Dark / Light syntax + exact Omarchy UI palette |

## Uninstall

Remove only the hook:

```bash
./uninstall.sh
```

Remove the hook **and** reset Antigravity back to its default `THEME_MODE_INHERIT` settings:

```bash
./uninstall.sh --reset
```

Or manually:

```bash
rm -f ~/.config/omarchy/hooks/theme-set.d/20-antigravity-sync
```

## Development & Testing

Run the isolated test suite (runs in a temporary directory and never modifies your real configs):

```bash
./test.sh
```

## License

[MIT](LICENSE)
