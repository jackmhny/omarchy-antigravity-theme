# Launch Video Storyboard (`omarchy-antigravity-theme`)

**Target length:** 25–35 seconds (ideal for X/Twitter autoplay + high completion rate)  
**Aspect ratio:** 16:9 (native monitor resolution, exported to 1920x1080 H.264 `yuv420p`, 60fps or 30fps, `< 15 MB`)  
**Visual hook in first 2 seconds:** Immediate theme snap — no slow intro logos, no 10-second setup!

---

## Screen Layout Setup (Before Recording)

Use a clean Hyprland workspace (e.g., workspace 4) with **two tiled windows**:
1. **Left (~68% width):** **Antigravity Desktop** showing:
   - Sidebar + active chat with a syntax-highlighted code block visible (so viewers see BOTH the UI palette AND Prism syntax highlighting change!).
   - Settings → Appearance briefly OR just the main workspace (main workspace looks way cooler; optionally show Settings → Appearance on a second take).
   - No private repos, emails, API keys, or sensitive chats in the sidebar.
2. **Right (~32% width):** **Terminal** (Ghostty/Alacritty) with large readable font, showing clean `omarchy theme set <theme>` commands (or the Omarchy theme picker popup!) so the viewer sees the exact trigger + terminal + wallpaper + bar + Antigravity all snapping together in perfect unison.

**Pre-flight checklist:**
- [ ] Do Not Disturb / pause notifications if needed
- [ ] Hide sensitive sidebar items / switch to `omarchy-antigravity-theme` project in Antigravity
- [ ] Clean shell prompt (no long path noise)
- [ ] Start on **Catppuccin** (familiar, crisp dark baseline)

---

## Shot-by-Shot Beat Sheet (~28 seconds)

| Time | Action | What the Viewer Sees |
| :--- | :--- | :--- |
| **0:00–0:02** | Hold on **Catppuccin** | Clean Omarchy desktop: wallpaper, bar, terminal, and Antigravity Desktop already unified in Catppuccin Mocha. |
| **0:02–0:06** | `omarchy theme set tokyo-night` | Boom — instant dark-to-dark shift. Wallpaper, bar, terminal, Antigravity window frame, sidebar, accents, and code syntax all snap to **Tokyo Night** live with zero reload. |
| **0:06–0:11** | `omarchy theme set catppuccin-latte` | **Money shot (dark → light!):** Entire desktop + Antigravity flip smoothly to crisp **Catppuccin Latte** light mode automatically. Hold 4s so viewers register the full UI + code block contrast. |
| **0:11–0:15** | `omarchy theme set gruvbox` | Warm **Gruvbox Material** snap — super distinct palette contrast right after Latte. |
| **0:15–0:19** | `omarchy theme set everforest` | Earthy green **Everforest** snap — shows accent + syntax harmony. |
| **0:19–0:23** | `omarchy theme set nord` | Cool icy **Nord** snap. |
| **0:23–0:27** | `omarchy theme set rose-pine` *(light)* or `kanagawa` *(dark)* | Bonus high-contrast theme switch showing custom/non-preset themes still inherit exact Omarchy colors! |
| **0:27–0:30** | `omarchy theme set catppuccin` | Loop seamlessly back to **Catppuccin** so the video loops cleanly on X/Twitter! |

---

## Export Specs (`ffmpeg`)

### 1. X / Twitter MP4 (`launch/media/demo-x.mp4`)
```bash
ffmpeg -y -i launch/media/raw.mp4 \
  -vf "scale=1920:-2:flags=lanczos,fps=60" \
  -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p \
  -movflags +faststart \
  -an \
  launch/media/demo-x.mp4
```

### 2. GitHub README Loop GIF (`launch/media/demo-readme.gif`)
*(Tip: GitHub READMEs also support native MP4 embeds by dragging `demo-x.mp4` into a GitHub issue comment and copying the `https://github.com/user-attachments/assets/...` URL — much sharper and smaller than GIF!)*
```bash
ffmpeg -y -i launch/media/demo-x.mp4 \
  -vf "fps=15,scale=1200:-1:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=256[p];[s1][p]paletteuse=dither=bayer:bayer_scale=3" \
  launch/media/demo-readme.gif
```

### 3. Hero Split Screenshot (`launch/media/hero-split.png`)
Extract 3 crisp frames (Catppuccin, Catppuccin Latte, Tokyo Night) from `demo-x.mp4` and stitch diagonally or side-by-side with `ffmpeg` for a killer README banner or tweet card.
