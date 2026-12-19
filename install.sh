#!/usr/bin/env bash
# Symlinks every entry in ./links.sh into $HOME. Safe to re-run.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.xeno-dots-backups/$(date +%Y%m%d-%H%M%S)"

usage() {
  cat <<EOF
Usage: ./install.sh [--dry-run | --check | --unlink <target>...]

  (no flag)            Link every entry in ./links.sh. Anything already at a
                       target is moved to ~/.xeno-dots-backups/<timestamp>/ first.
  --dry-run            Print what linking would do without changing anything.
  --check              Report the state of every entry. Exits 1 if any isn't linked.
  --unlink <target>... Replace each symlink (e.g. ~/.zshrc) with a regular copy
                       of the repo file. Remove its line from links.sh too.
EOF
}

mode="link"
case "${1:-}" in
  "") ;;
  --dry-run) mode=dry-run ;;
  --check) mode=check ;;
  --unlink)
    mode="unlink"
    shift
    [ $# -gt 0 ] || { usage >&2 && exit 1; }
    ;;
  -h | --help) usage && exit 0 ;;
  *) usage >&2 && exit 1 ;;
esac

# linked | missing | same | differs | elsewhere
state_of() {
  local src="$1" dst="$2"
  if [ -L "$dst" ]; then
    [ "$(readlink "$dst")" = "$src" ] && echo linked || echo elsewhere
  elif [ ! -e "$dst" ]; then
    echo missing
  elif diff -rq "$src" "$dst" >/dev/null 2>&1; then
    echo same
  else
    echo differs
  fi
}

tilde() {
  # shellcheck disable=SC2088 # a literal ~ for display
  case "$1" in
    "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

backup() {
  local dst="$1" rel
  rel="${dst#"$HOME"/}"
  mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
  mv "$dst" "$BACKUP_DIR/$rel"
  echo "  backed up to $(tilde "$BACKUP_DIR/$rel")"
}

problems=0

# Usage in links.sh: link <repo path> [target]. The target defaults to ~/<repo path>.
link() {
  local rel_src="$1" src="$REPO/$1" dst="${2:-$HOME/$1}" state detail
  dst="${dst/#\~/$HOME}"

  if [ ! -e "$src" ]; then
    echo "error      $rel_src does not exist in the repo" >&2
    problems=$((problems + 1))
    return 0
  fi
  case "$dst" in
    /*) ;;
    *)
      echo "error      target for $rel_src must be an absolute path: $(tilde "$dst")" >&2
      problems=$((problems + 1))
      return 0
      ;;
  esac

  state="$(state_of "$src" "$dst")"

  case "$mode" in
    check)
      [ -L "$dst" ] && detail=" -> $(tilde "$(readlink "$dst")")" || detail=""
      printf '%-10s %s%s\n' "$state" "$(tilde "$dst")" "$detail"
      [ "$state" = linked ] || problems=$((problems + 1))
      ;;
    dry-run)
      case "$state" in
        linked) echo "ok         $(tilde "$dst")" ;;
        missing) echo "would link $(tilde "$dst") -> $(tilde "$src")" ;;
        *) echo "would back up ($state) and link $(tilde "$dst") -> $(tilde "$src")" ;;
      esac
      ;;
    link)
      case "$state" in
        linked)
          echo "ok         $(tilde "$dst")"
          ;;
        *)
          echo "linking    $(tilde "$dst") -> $(tilde "$src")"
          [ "$state" = missing ] || backup "$dst"
          mkdir -p "$(dirname "$dst")"
          ln -s "$src" "$dst"
          ;;
      esac
      ;;
  esac
}

unlink_target() {
  local dst="${1%/}" src
  if [ ! -L "$dst" ]; then
    echo "error      $(tilde "$dst") is not a symlink" >&2
    problems=$((problems + 1))
    return 0
  fi
  src="$(readlink "$dst")"
  case "$src" in
    "$REPO"/*) ;;
    *)
      echo "error      $(tilde "$dst") points outside this repo: $(tilde "$src")" >&2
      problems=$((problems + 1))
      return 0
      ;;
  esac
  if [ ! -e "$src" ]; then
    echo "error      $(tilde "$dst") points to a missing repo file: $(tilde "$src")" >&2
    problems=$((problems + 1))
    return 0
  fi
  rm "$dst"
  cp -R "$src" "$dst"
  echo "unlinked   $(tilde "$dst") (now a regular copy)"
  unlinked=$((unlinked + 1))
}

if [ "$mode" = unlink ]; then
  unlinked=0
  for target in "$@"; do
    unlink_target "$target"
  done
  [ "$unlinked" -eq 0 ] || echo "Remove these from links.sh, or the next ./install.sh will link them again."
else
  # shellcheck source=links.sh
  source "$REPO/links.sh"
fi

[ "$problems" -eq 0 ] || exit 1
