# Launch Plan & AGY GUI Migration Guide

**Project:** `omarchy-antigravity-theme`  
**GitHub:** https://github.com/jackmhny/omarchy-antigravity-theme  
**Status:** Code shipped, CI green, live retinting verified locally. Ready for Demo Video + Tweet production in **Antigravity GUI**.

---

## Launch Checklist

### Phase 1 — Core Release (Done)
- [x] Reverse-engineer Antigravity Desktop theming (`app.asar` + `language_server` `UserConfigStore` + Hub `main.js`)
- [x] Build `hooks/theme-set.d/20-antigravity-sync` with live atomic updates, `flock`, preset mapping, and legacy Omarchy fallback
- [x] Verify live dark/light/dark retinting on running Antigravity Electron window (zero restarts)
- [x] Create `install.sh`, `uninstall.sh`, `test.sh`, `README.md`, `LICENSE`, and GitHub Actions CI
- [x] Publish public GitHub repo + green ShellCheck & test CI
- [x] Register `omarchy-antigravity-theme` project in Antigravity GUI + create GitHub launch issues

### Phase 2 — Demo Video Production (Complete in AGY GUI)
- [ ] Arrange a clean Hyprland demo workspace (Antigravity Desktop + terminal running `omarchy theme set`, clean code/chat visible, no private notifications or sensitive tabs)
- [ ] Run `launch/record_demo.sh` (or drive interactively with `hypruse` + `omarchy screenrecord --fullscreen`)
- [ ] Review captured frames directly in AGY GUI (AGY GUI renders images/videos cleanly in the chat canvas and Auxiliary Pane!)
- [ ] Trim dead air, optionally speed-ramp transitions, and export:
  - `launch/media/demo-x.mp4` — 1080p, 60fps (or 30fps crisp), H.264 `yuv420p`, `< 15 MB`, 25–35s for X/Twitter
  - `launch/media/demo-readme.gif` (or MP4 uploaded as GitHub README video embed) — crisp loop for `README.md`
  - `launch/media/hero-split.png` — optional 2x2 or 3-theme split still image (Catppuccin / Catppuccin Latte / Tokyo Night)

### Phase 3 — README Polish & Tweet Launch (Complete in AGY GUI)
- [ ] Embed demo video/GIF in `README.md` and push update
- [ ] Pick & refine final tweet / thread from `launch/TWEET_DRAFTS.md`
- [ ] Post launch tweet with `demo-x.mp4` attached + GitHub repo reply
- [ ] Close GitHub launch issues & tag `v1.0.0` release

### Phase 4 — Post-Launch / Upstream (Optional)
- [ ] Open upstream PR to Omarchy adding `omarchy-theme-set-antigravity`
- [ ] Monitor Antigravity releases for public unlock of `enable-plugin-themes` (18-color `PluginThemeSeeds` + custom Prism syntax + Home wallpaper!)

---

## Migration Plan: CLI (`agy`) → Antigravity GUI (AGY Desktop)

### Why migrate to AGY GUI for Phase 2 & 3?
* **Visual feedback loop:** AGY GUI lets you preview recorded video frames, screenshots, and split-grid stills inline in the chat canvas & Auxiliary Pane.
* **Live dogfooding on camera:** You're literally recording the Antigravity GUI itself live-retinting across Omarchy themes while orchestrating the recording!
* **Browser & draft review:** Easy side-by-side editing of tweet drafts, GitHub README previews, and final X/Twitter post review.

### Step-by-Step Handoff
1. **Open Antigravity GUI** (already running on your desktop).
2. In the left sidebar under **Projects**, open **`omarchy-antigravity-theme`** (already pre-registered pointing to `/home/jackmhny/Work/omarchy-antigravity-theme`; if it doesn't appear immediately, click **New Project → Add Folder → `/home/jackmhny/Work/omarchy-antigravity-theme`** or reload the window).
3. Start a **New Conversation** inside the `omarchy-antigravity-theme` project and paste the **Handoff Prompt** below.

### Copy-Paste Handoff Prompt for AGY GUI

```text
We are continuing the launch of `omarchy-antigravity-theme` (already live at https://github.com/jackmhny/omarchy-antigravity-theme).

Read `AGENTS.md`, `launch/LAUNCH_PLAN.md`, `launch/VIDEO_STORYBOARD.md`, and `launch/TWEET_DRAFTS.md`, and check open GitHub issues with `gh issue list`.

Let's complete Phase 2 and Phase 3 together:
1. Stage a clean Hyprland workspace layout (using `hypruse` if helpful) showing Antigravity Desktop alongside a clean terminal and the Omarchy bar/wallpaper, with a great code/chat view visible and zero sensitive info on screen.
2. Record the 25–35s launch demo video using `launch/record_demo.sh` (or interactive `omarchy screenrecord --fullscreen`) cycling through Catppuccin → Tokyo Night → Catppuccin Latte (light!) → Gruvbox → Everforest → Nord → Catppuccin so viewers see instant live dark/light retinting with zero restarts.
3. Inspect key frames from the recording, trim & encode `launch/media/demo-x.mp4` (H.264 yuv420p for X/Twitter) and a crisp preview asset for the GitHub README.
4. Help me finalize the launch tweet/thread from `launch/TWEET_DRAFTS.md` and update `README.md` + GitHub issues.

Ask me before starting the screen recording so I can confirm the desktop looks clean on screen!
```
