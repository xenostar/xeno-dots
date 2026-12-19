# xeno-dots
My dotfiles. Files listed in [`links.sh`](links.sh) are symlinked into `~`, so editing either path edits the same file.

## Setup on a new machine

### 1. Install Homebrew

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Then add `brew` to your PATH:

```sh
echo >> ~/.zprofile
echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
```

### 2. Install tools

```sh
brew install git gh starship eza fzf
brew install --cask ghostty font-jetbrains-mono-nerd-font
```

### 3. Set up git and GitHub

Sign in. Choose HTTPS and say yes to authenticating Git:

```sh
gh auth login
```

Then set your git identity:

```sh
git config --global user.name "Your Name"
git config --global user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
```

### 4. Install Oh My Zsh and its plugins

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

Then, in the new shell it opens, install the plugins:

```sh
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
```

### 5. Set up xeno-dots

```sh
gh repo clone xenostar/xeno-dots ~/code/xeno-dots
cd ~/code/xeno-dots
./install.sh
```

Open a new tab, then confirm every entry says `linked`:

```sh
~/code/xeno-dots/install.sh --check
```

Existing files are backed up to `~/.xeno-dots-backups/` before being replaced.

### 6. Install mise

```sh
curl -fsSL https://mise.run | sh
```

Read each repo's `.nvmrc`:

```sh
mise settings add idiomatic_version_file_enable_tools node
```

Set a global Node version:

```sh
mise use -g node@lts
```

Open a new tab to activate mise.

### 7. Install Claude Code and herdr

```sh
curl -fsSL https://claude.ai/install.sh | bash
curl -fsSL https://herdr.dev/install.sh | sh
```

Then sign in:

```sh
claude
```

## Adding or removing a link

Add a `link` line to `links.sh`, then run `./install.sh`. A second argument sets a custom target:

```sh
link .config/starship.toml
link some-app/settings.json "$HOME/Library/Application Support/Some App/settings.json"
```

Run `./install.sh --check` now and then. Some apps replace symlinks with regular files when they save.

To stop linking something, delete its line from `links.sh`, then replace the symlink with a regular copy:

```sh
./install.sh --unlink ~/.zshrc
```

## Machine-specific files

Optional, untracked, per-machine:

- `~/.zshrc.local`: shell tweaks. Loads after the others, so it can override them.
- `~/.turorc`: Turo work setup.
- `~/.do_not_commit_to_github_profile`: secrets.
- `~/.default-npm-packages`: npm packages mise installs with each Node version.
- `~/.claude/work-conventions.md`: work-only Claude Code conventions.
