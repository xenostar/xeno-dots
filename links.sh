# shellcheck shell=bash
# Files and directories ./install.sh symlinks into $HOME. Sourced by install.sh, which
# defines `link`; don't run it directly.
#
#   link <repo path>             links ~/<repo path> to the repo
#   link <repo path> "<target>"  links a custom target; quote it if it has spaces
#
# Anything not listed stays copy-by-hand.

# Shell (machine-specific tweaks go in ~/.zshrc.local)
link .zshrc
link .profile
link .hushlogin
link .default-npm-packages

# Claude Code (work-only conventions go in the untracked ~/.claude/work-conventions.md)
link .claude/CLAUDE.md
link .claude/skills/pr-commit
link .claude/skills/pr-describe
link .claude/skills/pr-feedback
link .claude/skills/pr-review
link .claude/skills/ticket-branch-rename

# Cursor rules
link .cursor/rules/personal-conventions.mdc

# Terminal and prompt
link .config/ghostty/config
link .config/herdr/config.toml
link .config/starship.toml
