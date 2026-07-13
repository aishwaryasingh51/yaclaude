#!/usr/bin/env bash
# yaclaude installer — sets up the `yc` (yazi + claude) project picker.
set -u

RST=$'\033[0m'; BLD=$'\033[1m'
ORANGE=$'\033[38;2;193;95;60m'   # #c15f3c — the yaclaude terracotta
GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RED=$'\033[31m'

ok()   { printf '%s✓%s %s\n' "$GREEN" "$RST" "$1"; }
warn() { printf '%s!%s %s\n' "$YELLOW" "$RST" "$1"; }
err()  { printf '%s✗%s %s\n' "$RED" "$RST" "$1"; }

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

ASSUME_YES=false
for _arg in "$@"; do
  case "$_arg" in
    -y|--yes) ASSUME_YES=true ;;
    -h|--help)
      printf 'Usage: %s [-y|--yes] [-h|--help]\n' "$(basename "$0")"
      printf '  -y, --yes   Non-interactive: answer y to all prompts\n'
      printf '  -h, --help  Show this message\n'
      exit 0
      ;;
  esac
done
_confirm() { if $ASSUME_YES; then REPLY=y; return; fi; read -p "$1" -n 1 -r; echo; }

printf '%s%syaclaude%s — yazi + Claude Code project picker installer\n\n' "$BLD" "$ORANGE" "$RST"

# ── 1. Check prerequisites (warn only, never abort) ─────────────────────────────
if command -v yazi >/dev/null 2>&1; then
  ok "yazi found ($(yazi --version 2>/dev/null | head -1))"
else
  warn "yazi not found on PATH — yc will not work until it's installed."
fi

if command -v claude >/dev/null 2>&1; then
  ok "claude found"
else
  warn "claude (Claude Code) not found on PATH — yc will launch yazi fine, but won't be able to start Claude."
fi

if command -v fc-list >/dev/null 2>&1 && fc-list 2>/dev/null | grep -qi "nerd font"; then
  ok "a Nerd Font appears to be installed"
else
  warn "couldn't confirm a Nerd Font is installed — the lightning-bolt badge and home icon need one to render correctly."
fi
echo

# ── 2. Install the yazi-claude profile ───────────────────────────────────────────
PROFILE_SRC="$SCRIPT_DIR/config/yazi-claude"
PROFILE_DST="$HOME/.config/yazi-claude"

if [[ ! -d "$PROFILE_SRC" ]]; then
  err "expected profile at $PROFILE_SRC — is this script running from inside the yaclaude repo?"
  exit 1
fi

_confirm "Install the yazi-claude profile to $PROFILE_DST? [y/N] "
if [[ $REPLY =~ ^[Yy]$ ]]; then
  if [[ -d "$PROFILE_DST" ]]; then
    backup="${PROFILE_DST}.bak.$(date +%s)"
    cp -R "$PROFILE_DST" "$backup"
    ok "backed up existing profile to $backup"
    # Keep only the 3 newest backups
    ls -1dt "${PROFILE_DST}.bak."* 2>/dev/null | tail -n +4 | xargs -I{} rm -rf -- {}
    rm -rf -- "$PROFILE_DST"
  fi
  mkdir -p "$(dirname "$PROFILE_DST")"
  cp -R "$PROFILE_SRC" "$PROFILE_DST"
  ok "installed profile to $PROFILE_DST"
else
  warn "skipped profile install"
fi

# ── 3. Install the yc shell function ─────────────────────────────────────────────
SNIPPET_SRC="$SCRIPT_DIR/shell/yc.zsh"
SNIPPET_DST_DIR="$HOME/.config/yaclaude"
SNIPPET_DST="$SNIPPET_DST_DIR/yc.zsh"

mkdir -p "$SNIPPET_DST_DIR"
cp "$SNIPPET_SRC" "$SNIPPET_DST"
ok "installed yc() to $SNIPPET_DST"

MARKER_OPEN="# >>> yaclaude >>>"
MARKER_CLOSE="# <<< yaclaude <<<"
SOURCE_LINE='[ -f "$HOME/.config/yaclaude/yc.zsh" ] && source "$HOME/.config/yaclaude/yc.zsh"'

_wire_rc() {
  local rc="$1"
  [[ -f "$rc" ]] || touch "$rc"
  if grep -qF "$MARKER_OPEN" "$rc" 2>/dev/null; then
    ok "$rc already wired up"
    return
  fi
  {
    printf '\n%s\n' "$MARKER_OPEN"
    printf '%s\n' "$SOURCE_LINE"
    printf '%s\n' "$MARKER_CLOSE"
  } >> "$rc"
  ok "wired up $rc"
}

_wire_rc "$HOME/.zshrc"
if command -v bash >/dev/null 2>&1 && [[ -f "$HOME/.bashrc" ]]; then
  _wire_rc "$HOME/.bashrc"
fi

echo
ok "Done. Restart your shell (or 'source ~/.zshrc'), then run 'yc'."
