# yc.zsh — managed by yaclaude (https://github.com/aishwaryasingh51/yaclaude)
# Do not edit the installed copy directly; edit the repo and re-run install.sh.
#
# yc — Claude Code project picker.
# Launches yazi under a dedicated "yazi-claude" profile (~/.config/yazi-claude).
# Press <Enter> on a directory containing CLAUDE.md to quit yazi, cd into it,
# and auto-launch `claude` there. Any other <Enter> just navigates/opens as usual.
function yc() {
  local profile=""
  if [[ "$TERM_PROGRAM" == "Apple_Terminal" ]]; then
    profile=$(osascript -e 'tell application "Terminal" to get name of current settings of selected tab of window 1' 2>/dev/null)
  fi

  local tmp=$(mktemp -t yazi-claude.XXXXXX)
  local target="$HOME/.yazi_last_dir"
  rm -f "$target"
  YAZI_CONFIG_HOME="$HOME/.config/yazi-claude" yazi "$@" --cwd-file="$tmp"
  local cwd
  if [[ -f "$target" ]]; then
    IFS= read -r cwd < "$target"
    rm -f "$target"
  else
    IFS= read -r cwd < "$tmp"
  fi
  rm -f -- "$tmp"
  if [[ -n "$profile" ]]; then
    osascript -e 'tell application "Terminal" to set current settings of selected tab of window 1 to settings set "'"$profile"'"' 2>/dev/null
  else
    printf '\033]111\033\\'
  fi
  printf '\e[0m'
  clear
  if [[ -n "$cwd" ]]; then
    builtin cd -- "$cwd" || return
    if [[ -f "CLAUDE.md" ]]; then
      command claude
    fi
  fi
}
