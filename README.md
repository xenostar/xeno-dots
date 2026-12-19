# xeno-dots
My dotfiles and configurations.

The repo root mirrors `~`. Files listed in [`links.sh`](links.sh) are symlinked into `~`, so editing either path edits the same file and changes show up in `git status` here.

## Setup on a new machine

Run these steps in order. Oh My Zsh's installer renames an existing `~/.zshrc`, so it has to run before xeno-dots links one.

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

`.zshrc` uses `starship` for the prompt, `eza` for `ll`, and `fzf` for `gcob`/`gcow`. The Ghostty config and the Starship prompt both expect JetBrainsMono Nerd Font.

```sh
brew install starship eza fzf
brew install --cask ghostty font-jetbrains-mono-nerd-font
```

### 3. Install Oh My Zsh and its plugins

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

The installer opens a new zsh shell when it finishes. In that shell, clone the two plugins `.zshrc` loads:

```sh
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
```

### 4. Install mise

mise manages Node and other tool versions. `.zshrc` activates it from `~/.local/bin`.

```sh
curl -fsSL https://mise.run | sh   # installs mise to ~/.local/bin
```

Then have mise read each repo's `.nvmrc`:

```sh
~/.local/bin/mise settings add idiomatic_version_file_enable_tools node
```

### 5. Set up xeno-dots

```sh
git clone <this repo> ~/code/xeno-dots
cd ~/code/xeno-dots
./install.sh --dry-run   # preview
./install.sh             # link
cp examples/zshrc.local ~/.zshrc.local   # then tailor it
```

`install.sh` is safe to re-run. Anything already at a target is moved to `~/.xeno-dots-backups/<timestamp>/` before it's replaced with a link.

Run `./install.sh --check` now and then. Some apps save by replacing a file, which silently swaps the symlink for a regular copy. `--check` reports that as `same` or `differs` instead of `linked`.

## Adding or removing a link

Add a `link` line to `links.sh`. With just a repo path it links `~/<path>`. Pass a second argument for any other target:

```sh
link .config/starship.toml
link some-app/settings.json "$HOME/Library/Application Support/Some App/settings.json"
```

To stop linking something, delete its line, then replace the symlink with a real copy:

```sh
src="$(readlink ~/.zshrc)" && rm ~/.zshrc && cp -R "$src" ~/.zshrc
```
