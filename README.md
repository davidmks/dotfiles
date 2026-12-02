# dotfiles

Personal dotfiles for macOS.

This is my own setup. Read it and copy the parts you want. Do not run `install.sh` unless you want my whole environment. It replaces your shell, git, tmux, Ghostty and Claude Code config with mine. It also installs every app in the Brewfile. It first renames your existing files to `*.bak`.

## What's included

- **git**: `.gitconfig`, `.gitignore_global`. Your name and email go in `~/.gitconfig.local`, which `.gitconfig` includes. `install.sh` tells you how to create it.
- **zsh**: `.zshrc`, `.zprofile` (oh-my-zsh)
- **tmux**: `.tmux.conf`
- **ghostty**: `ghostty/config`, plus theme files in `ghostty/themes/`
- **theme**: `bin/theme <name>` switches Ghostty, the tmux status bar and every open Neovim to one theme. `theme --list` shows the themes. The choice is saved in `~/.local/state/theme/`. To add a theme, add a line to the table in the script.
- **claude wrapper**: `bin/claude` turns on Claude Code telemetry only in repos whose git remote matches a line in `~/.config/claude-telemetry/remotes`. That file stays local. Without it, telemetry is off. While telemetry is on, the tmux status bar shows `telemetry on`.
- **gh**: `gh/config.yml`. Not `hosts.yml`: that file holds your login, so create it again with `gh auth login`.
- **sarj**: `sarj/config.toml`
- **tmux-sessionizer**: `tmux-sessionizer/tmux-sessionizer.conf`
- **claude**: `claude/CLAUDE.md`, `claude/settings.json` and `claude/hooks/`, linked into `~/.claude`. They live here because `~/.claude` is not a git repo. It also holds about 270 MB of transcripts and caches that you would never want in git.
  - The auto-mode rules (`autoMode` in `settings.json`) contain work details, so they stay local. `install.sh` sets up a git filter that removes them from every commit (see `.gitattributes`). Do not run `git checkout` or `git restore` on `settings.json`. Both replace your local copy with the committed one, which has no auto-mode rules.
  - `claude/hooks/agent-state.sh` tracks each Claude agent in its tmux pane. It sends a macOS notification when an agent finishes or waits for you. `prefix + a` lists the agents. `prefix + A` jumps to the agent that has waited longest. Notifications need permission once: run `open -a ~/Applications/terminal-notifier.app --args -message test`, then allow it in System Settings > Notifications.
- **raycast**: `raycast/jump-to-agent.sh` is a Raycast script command. From any app, it jumps to the Claude agent that has waited longest. Raycast keeps this setup in its own settings, so set it up once by hand:
  1. Open Settings > Extensions > Script Commands > Add Directories.
  2. Select `~/dotfiles/raycast`.
  3. Give "Jump to Agent" a hotkey.
- **Makefile**: `make lint`, `make format` and `make test` check and format the shell and Python scripts (shellcheck, shfmt, ruff). `make secrets` scans the full git history for secrets. The style settings are in `.editorconfig` and `ruff.toml`.
- **secrets**: this repo is public, so secrets never go in it.
  - `githooks/pre-commit` runs gitleaks on the staged changes. It blocks a commit that contains a secret. `install.sh` turns the hook on with `git config core.hooksPath githooks`.
  - The hook is a plain git hook, not the pre-commit framework. Before it runs, that framework saves your unstaged changes and restores them afterwards. The saved copy goes through the `autoMode` filter, so the restore deletes the auto-mode rules.
  - Put tokens and other settings for one machine in `~/.zshrc.local`. `.zshrc` loads that file if it exists. `~/.zshrc` is a link into this repo, so git sees any line that an installer adds to it.
  - If you push a secret by mistake, rotate it first. Once a commit is public, rewriting history does not undo the leak.
- **Brewfile**: Homebrew packages, casks and Go tools

The Neovim config is in a separate repo, [nvim-config](https://github.com/davidmks/nvim-config). `install.sh` clones it into `~/.config/nvim`.

## Setup

### New Mac

```sh
git clone git@github.com:davidmks/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

`bootstrap.sh` installs the Xcode Command Line Tools and Homebrew if they are missing. Then it runs `install.sh`.

### Mac that already has Homebrew

```sh
git clone git@github.com:davidmks/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` does these steps:

1. Sets up the git filter and the secret-scanning hook.
2. Links all configs into your home folder. It first renames an existing file to `*.bak`.
3. Clones `nvim-config` into `~/.config/nvim` if it is missing.
4. Installs the tmux plugins and runs `brew bundle`.

You can run it again at any time.

## License

[MIT](LICENSE)
