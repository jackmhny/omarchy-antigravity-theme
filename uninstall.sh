#!/bin/bash
# Remove the Omarchy -> Antigravity theme-set hook.
# Pass --reset to also restore Antigravity's themeMode to THEME_MODE_INHERIT
# and clear customThemeSeeds{Dark,Light}.

set -euo pipefail

HOOK_PATH="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/hooks/theme-set.d/20-antigravity-sync"
ANTIGRAVITY_CONFIG_DIR="${ANTIGRAVITY_CONFIG_DIR:-$HOME/.gemini/config}"
ANTIGRAVITY_CONFIG_PATH="$ANTIGRAVITY_CONFIG_DIR/config.json"
RESET_CONFIG=0

for arg in "$@"; do
  case "$arg" in
    --reset) RESET_CONFIG=1 ;;
    -h | --help)
      echo "Usage: uninstall.sh [--reset]"
      echo "  --reset  Also clear customThemeSeeds and reset themeMode to THEME_MODE_INHERIT"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ -f $HOOK_PATH ]]; then
  rm -f "$HOOK_PATH"
  echo "Removed hook: $HOOK_PATH"
else
  echo "Hook not installed at: $HOOK_PATH"
fi

if (( RESET_CONFIG == 1 )) && [[ -f $ANTIGRAVITY_CONFIG_PATH ]] && command -v jq >/dev/null 2>&1; then
  tmp=$(mktemp "$ANTIGRAVITY_CONFIG_DIR/.config.json.XXXXXX")
  trap 'rm -f "$tmp"' EXIT
  chmod 600 "$tmp"
  jq '
    if .userSettings then
      .userSettings.themeMode = "THEME_MODE_INHERIT" |
      del(.userSettings.customThemeSeedsDark, .userSettings.customThemeSeedsLight)
    else
      .
    end
  ' "$ANTIGRAVITY_CONFIG_PATH" >"$tmp"
  mv -f "$tmp" "$ANTIGRAVITY_CONFIG_PATH"
  trap - EXIT
  echo "Reset Antigravity theme settings in: $ANTIGRAVITY_CONFIG_PATH"
fi
