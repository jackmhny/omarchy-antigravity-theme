# Launch Tweet & Thread Drafts

**Repo:** `https://github.com/jackmhny/omarchy-antigravity-theme`  
**Attachment:** `launch/media/demo-x.mp4` (25–30s seamless theme-switching loop)

---

## Option 1 — Short, Punchy Builder Post (Recommended)

**Main Tweet (attach `demo-x.mp4`):**
> Made the Google Antigravity desktop app automatically live-sync with my Omarchy themes — dark mode, light mode, surfaces, accents, window frame, and syntax presets.
>
> Zero restarts. Just `omarchy theme set` and the whole thing snaps into place.
>
> One-line install + source in the reply 👇

**Reply 1 (install + repo):**
> Open source (MIT):
> https://github.com/jackmhny/omarchy-antigravity-theme
>
> Install in one line:
> `curl -fsSL https://raw.githubusercontent.com/jackmhny/omarchy-antigravity-theme/main/install.sh | bash`

**Reply 2 (the cool technical discovery — great engagement hook!):**
> How it works (no patching, no Electron hacks):
>
> Dug into Antigravity's `language_server` + Electron preload and found that it already watches `~/.gemini/config/config.json` with `fsnotify` and live-derives its entire CSS variable system + window frame color from `userSettings.customThemeSeeds{Dark,Light}`.
>
> So a tiny Omarchy `theme-set` hook maps `colors.toml` → `config.json` atomically and Antigravity retints itself on the fly.

---

## Option 2 — "Reverse-Engineered It" Story Angle

**Main Tweet (attach `demo-x.mp4`):**
> Wanted Google Antigravity to match my Omarchy themes automatically.
>
> Dug into Antigravity's `app.asar` and Go `language_server` binary, found its live-watched `customThemeSeeds` config API, and wired up an Omarchy `theme-set` hook.
>
> Every theme switch — dark or light — now live-retints Antigravity in <1s with zero restarts.
>
> GitHub + one-liner below 👇

---

## Option 3 — Ultra-Minimal Flex (Let the Video Do the Talking)

**Main Tweet (attach `demo-x.mp4`):**
> Google Antigravity × Omarchy live theme sync.
>
> Zero restarts. Instant dark/light + full palette retinting on every `omarchy theme set`.
>
> https://github.com/jackmhny/omarchy-antigravity-theme

---

## Optional Bonus Reply (Insider Nerd Note)
> Fun bonus find while poking around the binary: Antigravity actually has a full native plugin themes engine (`themes/` with 18 granular color seeds, custom Prism syntax maps, and Home wallpapers) already built in — it's just gated behind `userCohort: ["google"]` for now.
>
> Once Google flips that flag public, this can upgrade to full 1:1 Omarchy palette + wallpaper theming too.

---

## Pre-Publish Checklist
- [ ] Watch `demo-x.mp4` end-to-end — verify crisp text, zero private info/notifications, instant hook in first 2s
- [ ] Double-check the `curl | bash` one-liner actually works fresh on a test run
- [ ] Update GitHub `README.md` with the demo video/GIF *before* tweeting so click-throughs see it immediately
- [ ] Optional tags/mentions: `#omarchy` / `@omarchy` (verify exact handle before posting)
