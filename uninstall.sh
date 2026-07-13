#!/usr/bin/env bash
# yaclaude uninstaller — removes the yc profile, shell snippet, and rc wiring.
set -u

RST=$'\033[0m'
GREEN=$'\033[32m'; YELLOW=$'\033[33m'
ok()   { printf '%s✓%s %s\n' "$GREEN" "$RST" "$1"; }
warn() { printf '%s!%s %s\n' "$YELLOW" "$RST" "$1"; }

PROFILE_DST="$HOME/.config/yazi-claude"
SNIPPET_DST_DIR="$HOME/.config/yaclaude"
MARKER_OPEN="# >>> yaclaude >>>"
MARKER_CLOSE="# <<< yaclaude <<<"

if [[ -d "$PROFILE_DST" ]]; then
  backup="${PROFILE_DST}.bak.$(date +%s)"
  cp -R "$PROFILE_DST" "$backup"
  rm -rf -- "$PROFILE_DST"
  ok "removed $PROFILE_DST (backed up to $backup)"
else
  warn "$PROFILE_DST not present, skipping"
fi

if [[ -d "$SNIPPET_DST_DIR" ]]; then
  rm -rf -- "$SNIPPET_DST_DIR"
  ok "removed $SNIPPET_DST_DIR"
else
  warn "$SNIPPET_DST_DIR not present, skipping"
fi

_unwire_rc() {
  local rc="$1"
  [[ -f "$rc" ]] || return
  if ! grep -qF "$MARKER_OPEN" "$rc" 2>/dev/null; then
    return
  fi
  local tmp
  tmp="$(mktemp)"
  # NOTE: awk variable names must avoid built-ins like `close` (a builtin
  # function) — using it as a -v name breaks parsing on BSD/macOS awk.
  if ! awk -v mopen="$MARKER_OPEN" -v mclose="$MARKER_CLOSE" '
    $0 == mopen { skip = 1; next }
    $0 == mclose { skip = 0; next }
    !skip { print }
  ' "$rc" > "$tmp"; then
    warn "failed to strip yaclaude block from $rc — leaving it untouched"
    rm -f "$tmp"
    return
  fi
  mv "$tmp" "$rc"
  ok "removed yaclaude block from $rc"
}

_unwire_rc "$HOME/.zshrc"
_unwire_rc "$HOME/.bashrc"

echo
ok "Done. Restart your shell for the change to take effect."
