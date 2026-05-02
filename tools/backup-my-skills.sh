#!/usr/bin/env bash
set -euo pipefail

ROOT="/Users/frank/my-skills"
SKILLS="$ROOT/skills"

mkdir -p "$SKILLS" "$ROOT/backups" "$ROOT/archive"

copy_dir() {
  local src="$1"
  local name="$2"
  if [[ -d "$src" ]]; then
    rsync -a --delete "$src/" "$SKILLS/$name/"
    echo "saved $name <- $src"
  else
    echo "missing $src" >&2
  fi
}

copy_dir "/Users/frank/.agents/skills/factory-inbox" "factory-inbox"
copy_dir "/Users/frank/.agents/skills/nblm-auth-refresh" "nblm-auth-refresh"
copy_dir "/Users/frank/.codex/skills/newtype" "newtype"
copy_dir "/Users/frank/.config/opencode/skills/graphify" "graphify"

for src in /Users/frank/.agents/skills/lark-*; do
  [[ -d "$src" ]] || continue
  copy_dir "$src" "$(basename "$src")"
done

find "$SKILLS" -maxdepth 2 -name SKILL.md -print | sort > "$ROOT/backups/latest-skill-list.txt"
echo "wrote $ROOT/backups/latest-skill-list.txt"
