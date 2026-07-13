# yaclaude — maintenance guide

`yaclaude` packages `yc`, a yazi + Claude Code project picker, as an installable git repo. This
file documents how the pieces fit together and how to maintain them.

## How it works

- `shell/yc.zsh` — the `yc()` shell function. Launches yazi with
  `YAZI_CONFIG_HOME=$HOME/.config/yazi-claude`, so it loads a completely separate profile from
  the user's regular yazi config. On exit, if the landed directory contains `CLAUDE.md`, it `cd`s
  there and runs `command claude`.
- `config/yazi-claude/` — the yazi profile, copied verbatim to `~/.config/yazi-claude` at install
  time.
  - `plugins/claude-enter.yazi/main.lua` — the `<Enter>` handler. If the hovered directory
    contains `CLAUDE.md`, it writes that path to `~/.yazi_last_dir` and emits `quit`; otherwise it
    behaves like a normal Enter (navigate into dirs, open files).
  - `plugins/claude-mark.yazi/main.lua` — renders the orange lightning-bolt badge (`U+F0E7`) and
    orange text/hover styling on any directory containing `CLAUDE.md`. Caches the check
    in-memory per session.
  - `init.lua` — wires up `claude-mark`, and overrides `Header.cwd` to show a home icon
    (`U+F015`) instead of `~`.
  - `keymap.toml` — binds `<Enter>` to `plugin claude-enter`. Intentionally minimal.
  - `theme.toml` + `flavors/claude-dark.yazi/` — the terracotta-on-dark-grey Claude Code color
    scheme (`#c15f3c` on `#1e1c1a`), fully self-contained (hardcoded hex values, no external
    inheritance), plus a `tmtheme.xml` for syntax-highlighted previews.

## Deliberately out of scope

yaclaude ships **only** the claude-specific, self-contained pieces. It intentionally does **not**
include:

- General-purpose yazi plugins (`full-border`, `trash-confirm`, `jump-to-char`, `smart-filter`,
  `smart-paste`, `zoom`, previewers like `piper`/`pdf-padded`, etc.) — these are not required for
  `yc` to function and belong in a separate dotfiles repo.
- `yazi.toml` — omitted entirely (it only carried previewer config for the general plugins above).

This keeps yaclaude with **zero external plugin dependencies** — the profile is fully functional
using only the two custom plugins it ships. Verify this any time you touch the profile:

```bash
YAZI_CONFIG_HOME=~/Documents/yaclaude/config/yazi-claude yazi
```

Should load cleanly with no "plugin not found" errors, and should show the orange badge on any
`CLAUDE.md` directory.

## Editing workflow

The repo files are the source of truth (unlike `ccstatusline`, there's no heredoc-embedded copy
to keep in sync — `install.sh` just copies the directory tree as-is).

1. Edit files directly under `config/yazi-claude/` or `shell/yc.zsh`.
2. Test locally without installing, by pointing yazi at the repo copy directly:
   ```bash
   YAZI_CONFIG_HOME=~/Documents/yaclaude/config/yazi-claude yazi
   ```
3. To test the full `yc()` flow, temporarily source the repo copy of the function instead of the
   installed one:
   ```bash
   source ~/Documents/yaclaude/shell/yc.zsh && yc
   ```
4. When satisfied, run `bash install.sh -y` to deploy to `~/.config/yazi-claude` and
   `~/.config/yaclaude/yc.zsh`.

### If you prefer to iterate on the live installed copy first

Edit `~/.config/yazi-claude/` or `~/.config/yaclaude/yc.zsh` directly, then pull the changes back
into the repo with `sync-from-local.sh` before committing:

```bash
bash sync-from-local.sh
```

This copies the curated files (not the whole live directory — see the script for the exact list)
back into `config/yazi-claude/` and `shell/yc.zsh`.

## Gotchas

- **Enter-key ownership:** `claude-enter.yazi` fully replaces yazi's default Enter behavior for
  this profile. If you add more keymap entries, make sure none of them shadow `<Enter>` — the
  claude-enter plugin is what makes the whole picker flow work.
- **`~/.yazi_last_dir` is shared state**: both `claude-enter.yazi` (write) and `yc()` (read) use
  this file as the handoff mechanism, since yazi's `--cwd-file` only fires on `q`/normal quit, not
  on `ya.emit("quit")` from within a plugin in every version. Don't repurpose this filename for
  anything else.
- **Nerd Font glyphs are literal escape bytes** in the Lua source (`\xef\x83\xa7` for the bolt,
  `\xef\x80\x95` for the home icon) — not `\u{...}` Lua escapes. Keep that encoding if you edit
  these strings.
- **Two separate `YAZI_CONFIG_HOME`s**: the profile is loaded via an env var override, not a CLI
  flag, so it never interferes with (or borrows from) the user's regular `~/.config/yazi`.

## Testing checklist before releasing

- [ ] `YAZI_CONFIG_HOME=~/Documents/yaclaude/config/yazi-claude yazi` loads with no errors
- [ ] Orange badge + highlight appears on a directory containing `CLAUDE.md`
- [ ] `<Enter>` on that directory quits yazi, `cd`s in, and launches `claude`
- [ ] `<Enter>` on a plain directory just navigates in
- [ ] `HOME=/tmp/yctest bash install.sh -y` succeeds and is idempotent on a second run
- [ ] `bash uninstall.sh` cleanly removes everything it installed
