#!/usr/bin/env bash
# sync-from-local.sh — pull the curated, self-contained files from the live
# ~/.config/yazi-claude profile and ~/.zshrc's yc() back into this repo.
#
# Only copies the files yaclaude actually ships (see CLAUDE.md for the list) —
# it will NOT vendor general-purpose plugins, yazi.toml, or anything else that
# was deliberately dropped from the packaged profile.
set -euo pipefail

RST=$'\033[0m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'
ok()   { printf '%s✓%s %s\n' "$GREEN" "$RST" "$1"; }
warn() { printf '%s!%s %s\n' "$YELLOW" "$RST" "$1"; }

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
LIVE_PROFILE="$HOME/.config/yazi-claude"
REPO_PROFILE="$SCRIPT_DIR/config/yazi-claude"

if [[ ! -d "$LIVE_PROFILE" ]]; then
  warn "$LIVE_PROFILE not found — nothing to sync from. Skipping profile sync."
else
  cp "$LIVE_PROFILE/plugins/claude-enter.yazi/main.lua" \
     "$REPO_PROFILE/plugins/claude-enter.yazi/main.lua"
  cp "$LIVE_PROFILE/plugins/claude-mark.yazi/main.lua" \
     "$REPO_PROFILE/plugins/claude-mark.yazi/main.lua"
  cp "$LIVE_PROFILE/theme.toml" "$REPO_PROFILE/theme.toml"
  cp "$LIVE_PROFILE/flavors/claude-dark.yazi/flavor.toml" \
     "$REPO_PROFILE/flavors/claude-dark.yazi/flavor.toml"
  cp "$LIVE_PROFILE/flavors/claude-dark.yazi/tmtheme.xml" \
     "$REPO_PROFILE/flavors/claude-dark.yazi/tmtheme.xml"
  ok "synced plugins, theme.toml, and claude-dark flavor from $LIVE_PROFILE"

  # init.lua and keymap.toml are curated (they've had general-plugin lines
  # removed), so only warn on drift instead of blindly overwriting.
  if ! diff -q <(grep -v '^require("full-border")' "$LIVE_PROFILE/init.lua") \
               "$REPO_PROFILE/init.lua" >/dev/null 2>&1; then
    warn "init.lua differs beyond the full-border line — review and merge by hand:"
    diff "$REPO_PROFILE/init.lua" "$LIVE_PROFILE/init.lua" || true
  fi
  if ! diff -q "$LIVE_PROFILE/keymap.toml" "$REPO_PROFILE/keymap.toml" >/dev/null 2>&1; then
    warn "keymap.toml differs from the live profile (expected — repo keeps only <Enter>)."
    warn "If you changed the claude-enter binding itself, merge that change by hand:"
    diff "$REPO_PROFILE/keymap.toml" "$LIVE_PROFILE/keymap.toml" || true
  fi
fi

# yc() lives in ~/.zshrc as a plain shell function — extract it between its
# header comment and the closing brace, then diff against the repo copy so
# unrelated .zshrc edits never leak in.
ZSHRC="$HOME/.zshrc"
if [[ -f "$ZSHRC" ]] && grep -q '^function yc()' "$ZSHRC"; then
  awk '/^# yc — Claude Code project picker/{p=1} p{print} p&&/^}$/{exit}' "$ZSHRC" \
    > /tmp/yaclaude-yc-extracted.zsh
  if [[ -s /tmp/yaclaude-yc-extracted.zsh ]]; then
    warn "extracted yc() from $ZSHRC — review before overwriting shell/yc.zsh:"
    diff "$SCRIPT_DIR/shell/yc.zsh" /tmp/yaclaude-yc-extracted.zsh || true
    echo
    warn "Run this to accept: cp /tmp/yaclaude-yc-extracted.zsh $SCRIPT_DIR/shell/yc.zsh"
  fi
  rm -f /tmp/yaclaude-yc-extracted.zsh
else
  warn "couldn't find 'function yc()' in $ZSHRC — skipping shell function sync."
fi

echo
ok "Sync check complete. Review any diffs above, then git diff/commit as usual."
