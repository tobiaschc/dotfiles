# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Personal dotfiles managed with GNU Stow. All top-level directories are stowed as-is into `~/.config`, so `nvim/` becomes `~/.config/nvim`, `zsh/` becomes `~/.config/zsh`, etc. The `.stowrc` already sets `--target=$HOME/.config`.

## Installation

```sh
# Full interactive setup (packages + ZDOTDIR + stow)
./install.sh

# Non-interactive
./install.sh --yes

# DevPod / remote containers (tolerates missing sudo)
./install.sh --devpod

# Just re-link dotfiles (assumes packages already installed)
./install.sh --skip-packages --yes
```

After editing files in this repo, re-stow to propagate symlinks:

```sh
stow .       # apply / update symlinks
stow -D .    # remove all symlinks
```

Zsh requires `ZDOTDIR="$HOME/.config/zsh"` in `~/.zshenv` before it will pick up the config here.

## Neovim config structure (`nvim/`)

Entry point: `nvim/init.lua` — loads core modules then sets up Lazy.nvim.

- `lua/core/` — options, keymaps, snippets, and the theme switcher
- `lua/plugins/` — one file per plugin spec (Lazy.nvim format)
- `lua/themes/` — nord, ethereal, matteblack (all loaded; active one set at startup)
- `lua/functions/` — small utility modules (git fugitive float, style helpers)

**Theme system:** Active theme is controlled by the `NVIM_THEME` env var (default: `nord`). At runtime use `:SwitchTheme [name]` or `<leader>sc` to pick interactively. Available themes: `nord`, `ethereal`, `matteblack`.

**Lua formatting:** StyLua is the formatter. Config is at `nvim/.stylua.toml` — 2-space indent, 160 column width, single quotes preferred.

## Hyprland config (`hypr/`)

Hyprland config sources Omarchy defaults first (`~/.local/share/omarchy/default/hypr/`), then the personal overrides in `hypr/`. **Do not edit the Omarchy defaults directly.** Personal overrides win because they are sourced last.

Override files:

- `monitors.conf` — display layout
- `input.conf` — keyboard/mouse settings
- `bindings.conf` — custom keybindings
- `looknfeel.conf` — gaps, borders, animations
- `autostart.conf` — startup apps

## Zsh config (`zsh/`)

- `.zshenv` — sets `ZDOTDIR` so zsh finds the rest
- `.zshrc` — history, keybindings, sources the three files below
- `custom.zsh` — env vars, plugin activation (starship, zoxide, fzf, pyenv, Homebrew)
- `aliases.zsh` — shell aliases
- `functions.zsh` — shell functions

`custom.zsh` detects platform (macOS vs Linux) and Homebrew presence to set `ZSH_PLUGINS_DIR` and load plugins from the right path.

## Herdr config (`herdr/`)

`herdr/config.toml` is the config for herdr (a terminal multiplexer), styled to mirror the Omarchy tmux config (`theme`, `keys`, `ui`) so muscle memory carries over. Only `config.toml` is tracked — `~/.config/herdr/` also holds runtime state (`*.log`, `*.sock`, `session.json`, `.plugins.lock`, `release-notes.json`) that stays untracked since it lives outside this repo's `herdr/` package.

## OmniWM config (`omniwm/`)

OmniWM (macOS tiling WM) config. Only user-owned files are tracked:

- `settings.luau` — settings, app rules, workspaces (also rewritten by the app's settings UI)
- `init.luau` — scripted keybindings (new browser/terminal window, window cycling, split and stack toggles)
- `shell/shell.luau` — bar theme and widget options
- `shell/widgets/` — patched copies of stock bar widgets; they don't follow OmniWM updates

Since `~/.config/omniwm/` is a real directory, stow links these individually; app-generated files (`*.d.luau`, `shell/default/`, `shell/.luaurc`) stay untracked outside the repo.

`Cmd+Shift+B` opens Chrome. To use another browser on one machine, put its app name in the untracked `~/.config/omniwm/browser.local` (e.g. `Brave Browser`).

## Platform notes

- `aerospace/` and `omniwm/` are macOS-only (tiling WMs). Harmless to stow on Linux.
- `hypr/` and `waybar/` are Linux/Wayland-only.
- `vim/` is stowed into `~/.config/vim`, not `~/.vim`.
- On Ubuntu, `bat` is installed as `batcat`; `install.sh` creates a `~/.local/bin/bat` symlink automatically.
