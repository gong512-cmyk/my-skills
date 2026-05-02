#!/usr/bin/env bash
set -euo pipefail

ROOT="/Users/frank/my-skills"
SKILLS="$ROOT/skills"

mkdir -p "$SKILLS" "$ROOT/backups" "$ROOT/archive"

copy_first_existing() {
  local name="$1"
  shift

  for src in "$@"; do
    if [[ -d "$src" ]]; then
      rsync -a --delete "$src/" "$SKILLS/$name/"
      echo "saved $name <- $src"
      return 0
    fi
  done

  if [[ -d "$SKILLS/$name" ]]; then
    echo "kept $name from archive copy"
    return 0
  fi

  echo "missing $name" >&2
  return 1
}

copy_first_existing "darwin-skill" "/Users/frank/.agents/skills/darwin-skill"
copy_first_existing "diagnose" "/Users/frank/.agents/skills/diagnose" "/Users/frank/.claude/skills/diagnose"
copy_first_existing "diary"
copy_first_existing "factory-inbox" "/Users/frank/.agents/skills/factory-inbox"
copy_first_existing "gpt-image-2" "/Users/frank/.agents/skills/gpt-image-2"
copy_first_existing "grill-me" "/Users/frank/.agents/skills/grill-me" "/Users/frank/.claude/skills/grill-me"
copy_first_existing "grill-with-docs" "/Users/frank/.agents/skills/grill-with-docs" "/Users/frank/.claude/skills/grill-with-docs"
copy_first_existing "improve-codebase-architecture" "/Users/frank/.agents/skills/improve-codebase-architecture" "/Users/frank/.claude/skills/improve-codebase-architecture"
copy_first_existing "setup-matt-pocock-skills" "/Users/frank/.agents/skills/setup-matt-pocock-skills" "/Users/frank/.claude/skills/setup-matt-pocock-skills"
copy_first_existing "tdd" "/Users/frank/.agents/skills/tdd" "/Users/frank/.claude/skills/tdd"
copy_first_existing "to-issues" "/Users/frank/.agents/skills/to-issues" "/Users/frank/.claude/skills/to-issues"
copy_first_existing "to-prd" "/Users/frank/.agents/skills/to-prd" "/Users/frank/.claude/skills/to-prd"
copy_first_existing "triage" "/Users/frank/.agents/skills/triage" "/Users/frank/.claude/skills/triage"
copy_first_existing "write-a-skill" "/Users/frank/.agents/skills/write-a-skill" "/Users/frank/.claude/skills/write-a-skill"
copy_first_existing "zoom-out" "/Users/frank/.agents/skills/zoom-out" "/Users/frank/.claude/skills/zoom-out"

find "$SKILLS" -maxdepth 2 -name SKILL.md -print | sort > "$ROOT/backups/latest-skill-list.txt"
echo "wrote $ROOT/backups/latest-skill-list.txt"
