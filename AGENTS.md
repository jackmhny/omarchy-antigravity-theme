# AGENTS.md — omarchy-antigravity-theme

## Project Overview
`omarchy-antigravity-theme` syncs the active [Omarchy](https://omarchy.org/) desktop theme to the **Google Antigravity** desktop app in real time, with zero restarts.

- **Repo:** https://github.com/jackmhny/omarchy-antigravity-theme
- **Core Hook:** `hooks/theme-set.d/20-antigravity-sync` (installed to `~/.config/omarchy/hooks/theme-set.d/20-antigravity-sync`)
- **Installer / Uninstaller:** `install.sh`, `uninstall.sh`
- **Test Suite:** `./test.sh` (isolated temp dirs; never mutates real `~/.gemini/config/config.json`)
- **CI:** `.github/workflows/ci.yml` (ShellCheck + `./test.sh`)

## How Live Retinting Works
1. `omarchy theme set <theme>` executes `~/.config/omarchy/hooks/theme-set.d/20-antigravity-sync <slug>`.
2. The hook resolves `mode`, `background`, `foreground`, and `accent` via `omarchy-theme-color --file ~/.local/state/omarchy/current/theme/colors.toml --all` (with a pure-bash fallback for older Omarchy installs).
3. It acquires `flock` and atomically writes `userSettings.themeMode` (`THEME_MODE_DARK` / `THEME_MODE_LIGHT`) and `userSettings.customThemeSeeds{Dark,Light}` (including a matching built-in Prism syntax `preset`) into `~/.gemini/config/config.json` with `0600` permissions.
4. Antigravity's `language_server` (`UserConfigStore.watchPath` via `fsnotify`) immediately detects the atomic rename and pushes updated `userConfig` to every open Electron Hub window.
5. Electron's preload (`installHubSurfaceThemeAutoSync`) watches `:root`'s `--background` and updates the native window frame/curtain color (`hubSurfaceBackgroundColor` in `~/.config/Antigravity/app_storage.json`).

## Safety Rules
- Never commit `.mp4` / `.mkv` / `.gif` media binaries directly into git history (host previews as GitHub release assets or web-uploaded asset URLs in `README.md`).
- Always run `./test.sh` after editing any shell script.
