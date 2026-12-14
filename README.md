# wi-base

The purpose of this repository is to provide the shared standard and tooling every OEIG work instruction repository depends on: how we write, and how a skill reaches an actor.

## Contents

| File | Purpose |
|------|---------|
| `WORK_INSTRUCTIONS.md` | Documentation standards and conventions |
| `refresh-skills.sh` | Publishes tool and task work instructions as skills |

## Quick Start

Publish the skills held by one work instruction repository:

```bash
./wi-base/refresh-skills.sh wi-idempiere-admin
```

## Skill Mapping

The `refresh-skills.sh` script links every `*-tool` and `*-task` source carrying YAML frontmatter into `.agents/skills/oeig/{name}/`, where `{name}` is the frontmatter `name`. Run `--name-audit` to list what published and what did not.

`.agents/skills/` is the cross-agent location of the [Agent Skills](https://agentskills.io) convention, which pi and opencode read without configuration. The script owns the `oeig/` subdirectory: a full refresh deletes and rebuilds it, and never touches its siblings, such as skills installed with `npx skills add`.

Claude Code and Hermes do not read this location, so link it by hand if you use one of them. For Claude Code, which reads `.claude/skills/<name>/` one level deep, link each skill from the workspace root:

```bash
mkdir -p .claude/skills
for s in .agents/skills/oeig/*; do ln -sfn "../../$s" ".claude/skills/$(basename "$s")"; done
```

Re-run it after a refresh adds a skill. Hermes reads `.agents/skills/` only at a git repository root, so point its `skills.external_dirs` setting at `.agents/skills/oeig` instead.

Required frontmatter:
```yaml
---
name: skill-name-tool
description: What this skill does and when to reach for it
---
```

See `WORK_INSTRUCTIONS.md` => "Skill Frontmatter Standards" for the full block and why a task's is optional, and => "Skill Description" for how to craft a description that loads the skill at the right moment.

## Related Documentation

- See `WORK_INSTRUCTIONS.md` for documentation standards
- See individual `wi-*/README.md` files for module-specific instructions
