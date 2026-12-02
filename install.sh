#!/bin/sh
# Vibegate installer.
# Usage: ./install.sh [target-repo]   (default: current dir)
# Copies the scanner + hooks into <target>/.git/hooks, and optionally the skill.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
target=${1:-.}
cd "$target"
git rev-parse --git-dir >/dev/null 2>&1 || { echo "install.sh: $target is not a git repo" >&2; exit 1; }
hooks=$(git rev-parse --git-path hooks)

cp "$here/bin/vibegate" "$hooks/vibegate"
cp "$here/hooks/pre-commit" "$hooks/pre-commit"
cp "$here/hooks/pre-push"   "$hooks/pre-push"
chmod +x "$hooks/vibegate" "$hooks/pre-commit" "$hooks/pre-push"
echo "installed hooks into $hooks (vibegate, pre-commit, pre-push)"

# Optional: drop the skill where an agent reads it.
for d in "$HOME/.hermes/skills/software-development" "$HOME/.claude/skills"; do
  [ -d "$d" ] || continue
  mkdir -p "$d/secure-vibe-coded"
  cp "$here/SKILL.md" "$d/secure-vibe-coded/SKILL.md"
  echo "installed skill into $d/secure-vibe-coded"
done
