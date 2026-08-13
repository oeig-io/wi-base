# Expose Task Work Instructions to Models, Like Tools

> 💬 **Comment** - Closed. Kept only because other plans cite it by name.

## Purpose

Record that the gap this placeholder named — a task work instruction being
unloadable by a model — is closed, and where its standard now lives.

## What Landed

`refresh-skills.sh` publishes `*-task.md` and `*-task/` alongside the tool
forms, keyed off the source name, with the same frontmatter block a tool
carries. The type rides in the published `name` as a `-task` suffix rather than
in the `coordinate-` prefix this placeholder sketched, because a model sees the
frontmatter `name` and never the filename.

## Related

- `wi-base/WORK_INSTRUCTIONS.md` — Skills; Skill Frontmatter Standards; Naming a Skill
- `corporate/planning/skill-naming-and-prompt-task-split.md` — the plan that carried this out
