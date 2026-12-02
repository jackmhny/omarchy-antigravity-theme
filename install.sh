#!/bin/bash
# Install the Omarchy -> Antigravity theme-set hook and apply the current theme.

set -euo pipefail

REPO="${OMARCHY_ANTIGRAVITY_REPO:-jackmhny/omarchy-antigravity-theme}"
REF="${OMARCHY_ANTIGRAVITY_REF:-main}"
HOOK_NAME="20-antigravity-sync"
HOOK_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/hooks/theme-set.d"
HOOK_DEST="$HOOK_DIR/$HOOK_NAME"

if ! command -v jq >/dev/null 2>&1; then
  echo "Error: jq is required. Install it with: omarchy pkg add jq" >&2
  exit 1
fi

SCRIPT_DIR=""
if [[ -n ${BASH_SOURCE[0]:-} && -f ${BASH_SOURCE[0]} ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

LOCAL_HOOK="$SCRIPT_DIR/hooks/theme-set.d/$HOOK_NAME"
TMP_HOOK=""
STAGE_DIR=""
cleanup() {
  [[ -n $TMP_HOOK ]] && rm -f "$TMP_HOOK"
  [[ -n $STAGE_DIR ]] && rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

if [[ -n $SCRIPT_DIR && -f $LOCAL_HOOK ]]; then
  SOURCE_HOOK="$LOCAL_HOOK"
else
  TMP_HOOK="$(mktemp -t "${HOOK_NAME}.XXXXXX")"
  URL="https://raw.githubusercontent.com/${REPO}/${REF}/hooks/theme-set.d/${HOOK_NAME}"
  echo "Downloading ${HOOK_NAME} from ${URL}..."
  curl -fsSL "$URL" -o "$TMP_HOOK"
  SOURCE_HOOK="$TMP_HOOK"
fi

if command -v omarchy >/dev/null 2>&1 && omarchy hook install --help >/dev/null 2>&1; then
  # omarchy hook install preserves the source basename; stage under HOOK_NAME if needed.
  if [[ $(basename "$SOURCE_HOOK") != "$HOOK_NAME" ]]; then
    STAGE_DIR="$(mktemp -d)"
    cp "$SOURCE_HOOK" "$STAGE_DIR/$HOOK_NAME"
    SOURCE_HOOK="$STAGE_DIR/$HOOK_NAME"
  fi
  omarchy hook install theme-set "$SOURCE_HOOK"
else
  mkdir -p "$HOOK_DIR"
  install -m 755 "$SOURCE_HOOK" "$HOOK_DEST"
  echo "Installed theme-set hook: $HOOK_DEST"
fi

# Apply immediately to the currently active Omarchy theme.
if [[ -x $HOOK_DEST ]]; then
  "$HOOK_DEST"
  echo "Synced current Omarchy theme to Antigravity."
fi
