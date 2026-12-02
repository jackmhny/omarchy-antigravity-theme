#!/bin/bash
# Choreographed demo video recorder for omarchy-antigravity-theme.
#
# Usage:
#   ./launch/record_demo.sh              # Fullscreen recording + theme cycle
#   ./launch/record_demo.sh --dry-run    # Preview theme cycle without recording
#
# Output lands in launch/media/ (gitignored).

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MEDIA_DIR="$ROOT_DIR/launch/media"
DRY_RUN=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h | --help)
      echo "Usage: $0 [--dry-run]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

mkdir -p "$MEDIA_DIR"

# Save active theme so we always restore cleanly on exit.
ORIGINAL_THEME="$(omarchy theme current 2>/dev/null || echo "catppuccin")"
RECORDING_ACTIVE=0

cleanup() {
  if (( RECORDING_ACTIVE == 1 )); then
    omarchy screenrecord --stop-recording >/dev/null 2>&1 || true
  fi
  echo "Restoring original theme: $ORIGINAL_THEME"
  OMARCHY_THEME_WAIT=1 omarchy theme set "$ORIGINAL_THEME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

THEMES=(
  "tokyo-night"
  "catppuccin-latte"
  "gruvbox"
  "everforest"
  "nord"
  "kanagawa"
  "catppuccin"
)

echo "Preparing starting theme: catppuccin"
OMARCHY_THEME_WAIT=1 omarchy theme set catppuccin >/dev/null 2>&1
sleep 1.5

echo "Starting in 3..."
sleep 1
echo "2..."
sleep 1
echo "1..."
sleep 1

if (( DRY_RUN == 0 )); then
  OMARCHY_SCREENRECORD_DIR="$MEDIA_DIR" omarchy screenrecord --fullscreen
  RECORDING_ACTIVE=1
fi

# Hold briefly on baseline Catppuccin
sleep 2

for theme in "${THEMES[@]}"; do
  printf '\n$ omarchy theme set %s\n' "$theme"
  OMARCHY_THEME_WAIT=1 omarchy theme set "$theme" >/dev/null 2>&1
  if [[ $theme == "catppuccin-latte" ]]; then
    # Hold slightly longer on the dark -> light transition money shot
    sleep 4.2
  else
    sleep 3.2
  fi
done

if (( DRY_RUN == 0 )); then
  RECORDING_ACTIVE=0
  saved_path="$(omarchy screenrecord --stop-recording)"
  echo "Saved raw recording: $saved_path"
fi

echo "Done!"
