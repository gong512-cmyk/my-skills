# My Skills

This directory is a personal archive for the 15 skills I chose to keep.

The directories under `skills/` are the saved copies. Treat this folder as the long-term source of truth; treat agent-specific locations such as `.agents/skills`, `.codex/skills`, `.claude/skills`, and `.config/opencode/skills` as install/runtime locations.

## Current Saved Skills

- `darwin-skill` - evaluate and improve skill quality.
- `diagnose` - disciplined debugging loop.
- `diary` - write daily diary entries into Obsidian.
- `factory-inbox` - archive factory materials into Obsidian.
- `gpt-image-2` - generate images through the 4sapi GPT image endpoint.
- `grill-me` - stress-test a plan through focused questions.
- `grill-with-docs` - stress-test a plan against project docs.
- `improve-codebase-architecture` - find architecture and refactoring opportunities.
- `setup-matt-pocock-skills` - set up repo context for the engineering skills.
- `tdd` - test-driven development workflow.
- `to-issues` - turn plans into implementation issues.
- `to-prd` - turn conversation context into a PRD.
- `triage` - triage issues through a role/state workflow.
- `write-a-skill` - create new agent skills.
- `zoom-out` - ask for a higher-level map of a code area.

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

Run this after editing one of the kept skills in an agent runtime directory:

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

- Keep only the 15 selected skills here.
- Do not copy plugin cache skills unless they were deliberately customized.
- Do not restore removed skills from old source directories during backup.
- `diary` currently has no detected runtime source path, so the backup script preserves its archive copy as-is.
