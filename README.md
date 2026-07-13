# yaclaude

`yc` — a yazi + Claude Code project picker. Browse your filesystem in
[yazi](https://yazi-rs.github.io/), and when you hit `<Enter>` on a directory that has a
`CLAUDE.md`, yazi quits, your shell `cd`s into it, and Claude Code launches automatically.

Project directories are highlighted with an orange lightning-bolt badge, in a self-contained
Claude-themed dark terracotta color scheme — separate from your regular yazi setup, so it doesn't
touch your everyday config.

## Install

```bash
git clone https://github.com/aishwaryasingh51/yaclaude.git
cd yaclaude
bash install.sh
```

Non-interactive:

```bash
bash install.sh -y
```

This installs the `yazi-claude` profile to `~/.config/yazi-claude`, the `yc` shell function to
`~/.config/yaclaude/yc.zsh`, and adds a single guarded `source` line to `~/.zshrc` (and
`~/.bashrc` if present). It does **not** touch your regular `~/.config/yazi` setup.

## Requirements

- [yazi](https://yazi-rs.github.io/)
- [Claude Code](https://claude.com/claude-code) (the `claude` CLI)
- A [Nerd Font](https://www.nerdfonts.com/) in your terminal, for the lightning-bolt badge and
  home icon to render

yaclaude is fully self-contained — it ships its own two small yazi plugins and does **not**
depend on any general-purpose yazi plugins. If you also use general yazi plugins/keybindings
(borders, trash confirm, previewers, etc.), that's a separate concern for your own dotfiles setup
and won't conflict with yaclaude's isolated profile.

## Usage

Run `yc` from anywhere:

```bash
yc
```

Navigate with yazi as usual. On any directory containing a `CLAUDE.md`, you'll see an orange
lightning-bolt badge. Press `<Enter>` on it to quit yazi, `cd` into that directory, and launch
`claude`. Pressing `<Enter>` on any other directory just navigates into it as normal; on a file,
it opens it as normal.

## Uninstall

```bash
bash uninstall.sh
```

Removes `~/.config/yazi-claude`, `~/.config/yaclaude`, and the wired-up lines in your shell rc
files (with a backup of the profile kept alongside).

## Development

The repo is the source of truth; `install.sh` just copies files into place — there's no build
step. If you tweak the live installed config directly and want to pull those changes back into
the repo before committing, see `sync-from-local.sh`. See `CLAUDE.md` for maintenance notes.

## License

MIT
