#!/bin/sh
set -eu

HOOKS_DIR="githooks"

die() {
  echo "Error: $*" >&2
  exit 1
}

is_git_repo() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1
}

prompt_yes_no() {
  # usage: prompt_yes_no "Question?"
  # returns 0 for yes, 1 for no
  while :; do
    printf "%s [y/N] " "$1" >&2
    IFS= read -r ans || return 1
    case "$ans" in
      y|Y|yes|YES|Yes) return 0 ;;
      ""|n|N|no|NO|No) return 1 ;;
      *) echo "Please answer 'y' or 'n'." >&2 ;;
    esac
  done
}

# If not a git repo, offer to init one in the current directory.
if ! is_git_repo; then
  echo "Not a Git repository: $(pwd)" >&2
  if prompt_yes_no "Initialize a Git repository here?"; then
    git init >/dev/null
  else
    die "Aborted (repository not initialized)."
  fi
fi

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

[ -d "$HOOKS_DIR" ] || die "'$HOOKS_DIR/' directory not found at repo root ($repo_root)."

git config --local core.hooksPath "$HOOKS_DIR"

# Make hooks executable (only regular files)
for hook in "$HOOKS_DIR"/*; do
  [ -f "$hook" ] || continue
  chmod +x "$hook"
done

echo "Configuration completed."
echo "Git hooks path set to '$HOOKS_DIR/' for this repository."
