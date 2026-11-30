# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

## Setup on a new machine

```sh
# 1. Install Homebrew (also installs git via Xcode Command Line Tools)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. Install chezmoi
brew install chezmoi

# 3. Clone repo, apply dotfiles, install Brewfile packages
chezmoi init --apply msteinert
```

Step 3 clones this repo into `~/.local/share/chezmoi`, prompts once ("Is this
a work machine?"), runs `brew bundle` to install all Brewfile packages, and
applies all dotfiles in one shot.

## Day-to-day

```sh
chezmoi diff      # preview changes before applying
chezmoi apply     # apply the current source state to $HOME
chezmoi edit ~/.zshrc   # edit a dotfile via its source (opens dot_zshrc)
chezmoi cd        # cd into the source directory (same as this repo)
```

After editing files directly in this repo (instead of via `chezmoi edit`),
run `chezmoi apply` to push the changes out to `$HOME`.

## Notes

- Neovim is configured in `private_dot_config/nvim/` using `vim.pack` and Lua.
- `dot_vim/` contains a lightweight classic Vim fallback (`dot_vimrc`).
- `dot_vim/` is excluded from chezmoi management (see `.chezmoiignore`).
