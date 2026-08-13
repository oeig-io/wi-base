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

The `refresh-skills.sh` script links every `*-tool` and `*-task` source carrying YAML frontmatter into `.opencode/skills/{name}/` and `.pi/skills/{name}/`, where `{name}` is the frontmatter `name`. Run `--name-audit` to list what published and what did not.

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
