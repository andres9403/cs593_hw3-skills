#!/usr/bin/env bash
# Link (or with --uninstall, unlink) the hw3-* skills into Claude Code and Codex skill dirs.
set -euo pipefail
src="$(cd "$(dirname "$0")/skills" && pwd)"
for dest in "$HOME/.claude/skills" "$HOME/.codex/skills"; do
  [ -d "$dest" ] || continue
  for s in "$src"/hw3-*; do
    t="$dest/$(basename "$s")"
    if [ "${1:-}" = "--uninstall" ]; then
      [ -L "$t" ] && rm "$t" && echo "removed $t"
    elif [ -e "$t" ] && [ ! -L "$t" ]; then
      echo "skip $t (exists, not a symlink)" >&2
    else
      ln -sfn "$s" "$t" && echo "linked $t"
    fi
  done
done
