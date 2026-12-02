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

## Launch Production Workspace (`launch/`)
- `launch/LAUNCH_PLAN.md` — Full launch tracker, milestones, and AGY GUI migration runbook.
- `launch/VIDEO_STORYBOARD.md` — Shot-by-shot 25–35s launch demo video script and encoding specs for X/Twitter & GitHub README.
- `launch/TWEET_DRAFTS.md` — Single-tweet and thread drafts, technical breakdown replies, and publish checklist.
- `launch/record_demo.sh` — Choreographed demo script that records fullscreen (`omarchy screenrecord --fullscreen`), cycles across high-contrast Omarchy themes, stops recording, and saves output to `launch/media/`.
- `launch/media/` — Gitignored folder for raw captures, trimmed MP4s, screenshots, and README preview GIFs.

## Tools Available on This Machine (Omarchy + Hyprland)
- **Desktop automation & screenshots:** `hypruse` (focus/arrange Hyprland windows, inspect workspace layout, capture verification frames)
- **Screen recording:** `omarchy screenrecord --fullscreen` / `omarchy screenrecord --stop-recording` (override output dir with `OMARCHY_SCREENRECORD_DIR`)
- **Video editing / transcoding:** `ffmpeg`, `ffprobe`, `omarchy transcode`
- **GitHub tracking:** `gh issue list`, `gh issue edit`, `gh repo view`

## Safety Rules
- Never commit large `.mp4` / `.mkv` / `.gif` files from `launch/media/` directly into git history (use GitHub release assets or GitHub web drag-and-drop asset URLs in `README.md`).
- Always run `./test.sh` after editing any shell script.
- Restore the user's original Omarchy theme (`catppuccin`) after demo recording runs.
