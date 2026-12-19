# xeno-dots
My dotfiles and configurations.

The repo root mirrors `~`. Files listed in [`links.sh`](links.sh) are symlinked into `~`, so editing either path edits the same file and changes show up in `git status` here.

## Setup on a new machine

These steps assume an Apple Silicon Mac, where Homebrew lives in `/opt/homebrew`. Run them in order. Oh My Zsh's installer renames an existing `~/.zshrc`, so it has to run before xeno-dots links one.

### 1. Install Homebrew

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Then put `brew` on your PATH, now and in future shells:

```sh
echo >> ~/.zprofile
echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
```

### 2. Install the terminal, font, and CLI tools

`.zshrc` uses `starship`, `eza`, and `fzf`. The Ghostty config and Starship prompt expect JetBrainsMono Nerd Font.

```sh
brew install git gh starship eza fzf herdr
brew install --cask ghostty font-jetbrains-mono-nerd-font
```

### 3. Set up git and GitHub

Sign in to GitHub. When asked, choose HTTPS and say yes to authenticating Git with your GitHub credentials, so `git clone` and `git push` work without a separate token:

```sh
gh auth login
```

Then set your global git identity, using your GitHub noreply address as the email:

```sh
# Set your identity
git config --global user.name "Your Name"
git config --global user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"

# Check it
git config --global user.name
git config --global user.email
```

### 4. Install Oh My Zsh and its plugins

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

The installer opens a new zsh shell when it finishes. In that shell, clone the two plugins `.zshrc` loads:

```sh
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
```

### 5. Set up xeno-dots

```sh
gh repo clone xenostar/xeno-dots ~/code/xeno-dots
cd ~/code/xeno-dots
./install.sh --dry-run   # preview
./install.sh             # link
```

Then open a new terminal tab so your linked `.zshrc` loads, and check everything:

```sh
~/code/xeno-dots/install.sh --check   # every entry should say "linked"
```

`install.sh` is safe to re-run. Anything already at a target is moved to `~/.xeno-dots-backups/<timestamp>/` before it's replaced with a link.

### 6. Install mise

mise manages Node and other tool versions. It installs to `~/.local/bin`, which your `.zshrc` puts on your PATH.

```sh
curl -fsSL https://mise.run | sh
```

Then have mise read each repo's `.nvmrc`:

```sh
mise settings add idiomatic_version_file_enable_tools node
```

Then set a global Node version for use outside projects. A project's `.nvmrc` still overrides it:

```sh
mise use -g node@lts
```

Then open a new terminal tab. Your `.zshrc` activates mise there, which makes Node available.

### 7. Install Claude Code

```sh
curl -fsSL https://claude.ai/install.sh | bash
```

Then sign in through the browser:

```sh
claude
```

## Adding or removing a link

Add a `link` line to `links.sh`. With just a repo path it links `~/<path>`. Pass a second argument for any other target:

```sh
link .config/starship.toml
link some-app/settings.json "$HOME/Library/Application Support/Some App/settings.json"
```

Then run `./install.sh` to create the new link.

Run `./install.sh --check` now and then. Some apps save by replacing a file, which silently swaps the symlink for a regular copy. `--check` reports that as `same` or `differs` instead of `linked`.

To stop linking something, delete its line, then replace the symlink with a real copy:

```sh
src="$(readlink ~/.zshrc)" && rm ~/.zshrc && cp -R "$src" ~/.zshrc
```

## Machine-specific files

These aren't tracked in xeno-dots. Create them only on the machines that need them; each is skipped when it doesn't exist.

- `~/.zshrc.local`: per-machine shell tweaks. Loaded by `.zshrc` after `.profile` and the other files here, so it can override them.
- `~/.turorc`: work machine setup, installed by Turo's tooling. Loaded by `.zshrc`.
- `~/.do_not_commit_to_github_profile`: secrets such as AWS keys. Loaded by `.zshrc`.
- `~/.default-npm-packages`: global npm packages mise installs with each new Node version.
- `~/.claude/work-conventions.md`: work-only Claude Code conventions. Imported by `.claude/CLAUDE.md`.
