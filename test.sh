#!/bin/bash
# Self-contained test suite for 20-antigravity-sync.
# Runs entirely in a temporary directory and never touches real user configs.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK="$ROOT_DIR/hooks/theme-set.d/20-antigravity-sync"

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

pass() { printf 'PASS: %s\n' "$1"; }
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }
assert_eq() {
  local actual="$1" expected="$2" label="$3"
  [[ $actual == "$expected" ]] || fail "$label (expected '$expected', got '$actual')"
}

# 1. Bash syntax checks
for script in "$HOOK" "$ROOT_DIR/install.sh" "$ROOT_DIR/uninstall.sh" "$ROOT_DIR/test.sh" "$ROOT_DIR/launch/record_demo.sh"; do
  bash -n "$script" || fail "syntax check: $script"
done
pass "bash -n syntax checks"

# Prepare isolated state/config dirs
STATE_DIR="$TMP_ROOT/state"
THEME_DIR="$STATE_DIR/theme"
CFG_DIR="$TMP_ROOT/gemini-config"
LOCK_FILE="$TMP_ROOT/test.lock"
mkdir -p "$THEME_DIR" "$CFG_DIR"

cat >"$CFG_DIR/config.json" <<'EOF'
{
  "plugins": {
    "example": { "enabled": true }
  },
  "userSettings": {
    "permissionPreset": "AGENT_PERMISSION_PRESET_TURBO",
    "themeMode": "THEME_MODE_INHERIT"
  }
}
EOF
chmod 600 "$CFG_DIR/config.json"

run_hook() {
  OMARCHY_THEME_DIR="$THEME_DIR" \
  ANTIGRAVITY_CONFIG_DIR="$CFG_DIR" \
  OMARCHY_ANTIGRAVITY_LOCK_FILE="$LOCK_FILE" \
    bash "$HOOK" "$@"
}

# 2. Dark theme sync + preset match + existing keys preserved + 0600 mode
cat >"$THEME_DIR/colors.toml" <<'EOF'
mode = "dark"
accent = "#89b4fa"
background = "#1e1e2e"
foreground = "#cdd6f4"
EOF
printf 'Catppuccin\n' >"$STATE_DIR/theme.name"

run_hook "catppuccin"

assert_eq "$(jq -r '.plugins.example.enabled' "$CFG_DIR/config.json")" "true" "preserves plugins"
assert_eq "$(jq -r '.userSettings.permissionPreset' "$CFG_DIR/config.json")" "AGENT_PERMISSION_PRESET_TURBO" "preserves permissionPreset"
assert_eq "$(jq -r '.userSettings.themeMode' "$CFG_DIR/config.json")" "THEME_MODE_DARK" "dark themeMode"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.background' "$CFG_DIR/config.json")" "#1e1e2e" "dark background"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.foregroundOverride' "$CFG_DIR/config.json")" "#cdd6f4" "dark foreground"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.primary' "$CFG_DIR/config.json")" "#89b4fa" "dark primary"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.preset' "$CFG_DIR/config.json")" "Catppuccin" "dark preset"
assert_eq "$(stat -c '%a' "$CFG_DIR/config.json")" "600" "0600 file permissions"
pass "dark theme sync and config preservation"

# 3. Light theme sync preserves dark seeds and updates light seeds + themeMode
cat >"$THEME_DIR/colors.toml" <<'EOF'
mode = "light"
accent = "#1e66f5"
background = "#eff1f5"
foreground = "#4c4f69"
EOF
printf 'Catppuccin Latte\n' >"$STATE_DIR/theme.name"

run_hook "catppuccin-latte"

assert_eq "$(jq -r '.userSettings.themeMode' "$CFG_DIR/config.json")" "THEME_MODE_LIGHT" "light themeMode"
assert_eq "$(jq -r '.userSettings.customThemeSeedsLight.background' "$CFG_DIR/config.json")" "#eff1f5" "light background"
assert_eq "$(jq -r '.userSettings.customThemeSeedsLight.preset' "$CFG_DIR/config.json")" "Catppuccin" "light preset"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.background' "$CFG_DIR/config.json")" "#1e1e2e" "dark seeds preserved"
pass "light theme sync preserves dark seeds"

# 4. Custom theme with no built-in preset match + fallback TOML parser (no omarchy-theme-color on PATH)
cat >"$THEME_DIR/colors.toml" <<'EOF'
background = "#11121a"
foreground = "#e4e6f0"
color4 = "#ff5599"
EOF
printf 'My Custom Theme\n' >"$STATE_DIR/theme.name"

# Restrict PATH so omarchy-theme-color is not found, exercising fallback parser
MIN_PATH="$TMP_ROOT/min-bin"
mkdir -p "$MIN_PATH"
for bin in bash jq flock mktemp mv cmp cat chmod rm dirname basename; do
  ln -sf "$(command -v "$bin")" "$MIN_PATH/$bin"
done

PATH="$MIN_PATH" \
OMARCHY_THEME_DIR="$THEME_DIR" \
ANTIGRAVITY_CONFIG_DIR="$CFG_DIR" \
OMARCHY_ANTIGRAVITY_LOCK_FILE="$LOCK_FILE" \
  bash "$HOOK" "my-custom-theme"

assert_eq "$(jq -r '.userSettings.themeMode' "$CFG_DIR/config.json")" "THEME_MODE_DARK" "fallback luminance dark mode"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.background' "$CFG_DIR/config.json")" "#11121a" "fallback background"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.primary' "$CFG_DIR/config.json")" "#ff5599" "fallback color4 accent"
assert_eq "$(jq -r '.userSettings.customThemeSeedsDark.preset' "$CFG_DIR/config.json")" "" "unmatched theme preset is empty"
pass "fallback TOML parser and unmatched theme handling"

# 5. Idempotency (second run does not rewrite inode)
inode_before="$(stat -c '%i' "$CFG_DIR/config.json")"
PATH="$MIN_PATH" \
OMARCHY_THEME_DIR="$THEME_DIR" \
ANTIGRAVITY_CONFIG_DIR="$CFG_DIR" \
OMARCHY_ANTIGRAVITY_LOCK_FILE="$LOCK_FILE" \
  bash "$HOOK" "my-custom-theme"
inode_after="$(stat -c '%i' "$CFG_DIR/config.json")"
assert_eq "$inode_after" "$inode_before" "idempotent no-op skips rewrite"
pass "idempotency skips unnecessary rewrites"

# 6. Corrupted config.json is left untouched
printf '{not valid json' >"$CFG_DIR/config.json"
run_hook "catppuccin" 2>/dev/null
assert_eq "$(cat "$CFG_DIR/config.json")" "{not valid json" "corrupted config.json left untouched"
pass "safe skip on invalid config.json"

echo "All tests passed."
