# My Skills

This directory is a personal archive for skills I made or customized locally.

The directories under `skills/` are saved copies. Treat this folder as the long-term source of truth; treat agent-specific locations such as `.agents/skills`, `.codex/skills`, `.claude/skills`, and `.config/opencode/skills` as install/runtime locations.

## Current Saved Skills

- `factory-inbox` - factory Obsidian inbox workflow.
- `graphify` - OpenCode graph generation workflow.
- `newtype` - multi-agent content team CLI notes.
- `nblm-auth-refresh` - NotebookLM auth refresh workflow.
- `lark-*` - local Lark CLI skill suite and workflows.

## Layout

```text
my-skills/
  README.md
  registry.yaml
  skills/
  tools/
    backup-my-skills.sh
  archive/
  backups/
```

## Normal Use

Run this after editing a skill in an agent runtime directory:

```bash
/Users/frank/my-skills/tools/backup-my-skills.sh
```

Then commit the archive:

```bash
cd /Users/frank/my-skills
git status
git add .
git commit -m "Update my skills"
```

## Policy

- Keep personal/custom skills here.
- Do not copy plugin cache skills unless they were modified locally.
- Keep large generated framework bundles, such as full `gstack`, outside this archive unless a specific sub-skill becomes important.
- Prefer adding a source path in `registry.yaml` before adding a new skill to the backup script.
