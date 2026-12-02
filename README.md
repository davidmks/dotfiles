# dotfiles

Personal dotfiles for macOS.

## What's included

- **git** — `.gitconfig`, `.gitignore_global`
- **zsh** — `.zshrc`, `.zprofile` (oh-my-zsh)
- **tmux** — `.tmux.conf`
- **ghostty** — `ghostty/config`, plus theme files in `ghostty/themes/`
- **theme** — `bin/theme <name>` switches Ghostty, the tmux status bar, and every open Neovim to one theme. `theme --list` shows the themes. The choice lives in `~/.local/state/theme/`. To add a theme, add a line to the table in the script.
- **claude wrapper** — `bin/claude` turns Claude Code telemetry on only in repos whose git remote matches a line in `~/.config/claude-telemetry/remotes`. That file stays local. Without it, telemetry is off. The tmux status bar shows `telemetry on` while it is.
- **gh** — `gh/config.yml` (not `hosts.yml`, that's auth state, regenerate with `gh auth login`)
- **sarj** — `sarj/config.toml`
- **tmux-sessionizer** — `tmux-sessionizer/tmux-sessionizer.conf`
- **claude** — `claude/CLAUDE.md`, `claude/settings.json`, `claude/skills/`, and `claude/hooks/`, symlinked into `~/.claude`. Kept here because `~/.claude` is not a git repo and holds ~270 MB of transcripts and caches you'd never want to version.
  - Auto-mode rules (`autoMode` in `settings.json`) hold work details, so they stay local: a git filter set up by `install.sh` strips them on every commit (see `.gitattributes`). Avoid `git checkout`/`git restore` on `settings.json`, which would replace the local copy without them.
  - `claude/hooks/agent-state.sh` tracks each Claude agent in its tmux pane and sends a macOS notification when one finishes or waits for you. `prefix + a` lists agents, `prefix + A` jumps to the one that waited longest. Notifications need a one-time permission: `open -a ~/Applications/terminal-notifier.app --args -message test`, then allow it in System Settings > Notifications.
- **raycast** — `raycast/jump-to-agent.sh`, a Raycast script command that jumps to the Claude agent that waited longest from any app. Raycast keeps its setup in its own settings, so set it up once by hand: Settings > Extensions > Script Commands > Add Directories, pick `~/dotfiles/raycast`, then give "Jump to Agent" a hotkey.
- **Makefile** — `make lint`, `make format` and `make test` for the shell and Python scripts (shellcheck, shfmt, ruff). `make secrets` scans the full git history for secrets. Style settings live in `.editorconfig` and `ruff.toml`.
- **secrets**: this repo is public, so secrets never go in it.
  - `githooks/pre-commit` runs gitleaks on staged changes and blocks a commit that contains a secret. `install.sh` turns it on with `git config core.hooksPath githooks`. It is a plain hook, not the pre-commit framework: that framework stashes unstaged changes through the `autoMode` filter and loses the block when it restores them.
  - Put tokens and other machine-specific settings in `~/.zshrc.local`, which `.zshrc` loads if it exists. `~/.zshrc` is a link into this repo, so a line an installer appends there would be committed.
  - If a secret does get pushed, rotate it first. Rewriting history does not undo a leak once a commit is public.
- **Brewfile** — Homebrew packages, casks, and Go tools

Neovim config is separate: [nvim-config](https://github.com/davidmks/nvim-config), cloned into `~/.config/nvim` by `install.sh`.

## Setup

### Brand new Mac

```sh
git clone git@github.com:davidmks/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

Installs Xcode Command Line Tools and Homebrew if missing, then runs `install.sh`.

### Already has Homebrew

```sh
git clone git@github.com:davidmks/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Symlinks all configs, clones `nvim-config` into `~/.config/nvim` if missing, runs `brew bundle`. Existing files are backed up to `*.bak`. Safe to re-run.
