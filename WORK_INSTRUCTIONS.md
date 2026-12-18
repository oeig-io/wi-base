# Work Instruction

## TOC

- [Summary](#summary)
- [Document Maintenance Guidelines](#document-maintenance-guidelines)
- [CRITICAL: No Real User or Company Data](#critical-no-real-user-or-company-data)
  - [Real Values](#real-values)
- [DRY](#dry)
- [Progressive Conformance](#progressive-conformance)
- [Me, We, Enterprise](#me-we-enterprise)
- [Documentation Style](#documentation-style)
- [Content Selection Guidelines](#content-selection-guidelines)
  - [What to Include](#what-to-include)
  - [What to Exclude](#what-to-exclude)
  - [Decision Framework](#decision-framework)
  - [Vendor Documentation and Tooling](#vendor-documentation-and-tooling)
  - [Media Selection](#media-selection)
- [Scratch Files](#scratch-files)
- [README](#readme)
  - [Purpose](#purpose)
  - [Discovery Over Inventory](#discovery-over-inventory)
  - [Structure](#structure)
  - [When to Create a README](#when-to-create-a-readme)
- [Planning Documents](#planning-documents)
- [Contracts](#contracts)
- [Work Instruction Types](#work-instruction-types)
  - [Principles](#principles)
  - [Roles](#roles)
  - [Tasks](#tasks)
  - [Tools](#tools)
  - [Example: Training-Enriched Role Documentation](#example-training-enriched-role-documentation)
- [Skills](#skills)
  - [Skill Structures](#skill-structures)
  - [Where Skill Content Belongs](#where-skill-content-belongs)
  - [Skill Description](#skill-description)
  - [Skill Frontmatter Standards](#skill-frontmatter-standards)
- [Prompts](#prompts)
- [Why Markdown](#why-markdown)
- [Markdown Document Structure](#markdown-document-structure)
- [Markdown Task Lists](#markdown-task-lists)
  - [Simple Task List Example](#simple-task-list-example)
  - [Hierarchical Task List Example](#hierarchical-task-list-example)
- [Document Naming Convention](#document-naming-convention)
- [Directory Structure](#directory-structure)
- [Tags](#tags)
- [Notes Warnings Tips References and Comments](#notes-warnings-tips-references-and-comments)

## Summary

The purpose of this document is to help the team write clear, concise and conformant work instructions and the documentation around them. Reference this document when making changes to any work instructions in any repository. Adhere to the following 'Document Maintenance Guidelines' section.

It governs two layers, and they reach different distances. The **style** rules — DRY, purpose-first, word liability, no real data — govern everything we write anywhere, including prompts, READMEs, commit messages, and the file headers, comments, and templates that a skill points to. The [README](#readme) and [Planning Documents](#planning-documents) rules govern every `oeig-io` repository we author. The **structure** rules — work instruction types, naming, frontmatter, and directory shape — govern `wi-*` repositories.

A repository family with a contract — `host-*`, `install-*` — applies this document as its contract says. See [Contracts](#contracts).

## Document Maintenance Guidelines

The following are core principles of maintaining clear, concise anti-fragile and conformant work instructions:

- **DRY, Clear and concise**: Remove redundancy, focus on essential information and reference related information by name
- **Word Liability**: Every word is a liability that must be maintained over time — if you cannot name the question a sentence answers, delete it
- **Progressive Conformance**: Standards evolve — meet them in the content you touch, fix cheap gaps in the document you touched, and report rather than silently fix or rewrite non-conformance found elsewhere
- **Documentation Style**: Get to the point, discuss the big picture, share appropriate details and stay friendly
- **Consider AI in Content Creation**: Create material that can be directly applied and electrified by AI
- **Prioritize references over examples**: If work instructions exist, reference them (do not repeat them)
- **Avoid line number references**: Use searchable string references (e.g., "see Parameters Record Pattern")
- **Prefer search terms over file references**: use searchable string references instead direct file references when appropriate
- **Do not inventory what the filesystem can list**: if a line is derivable from a filename, a frontmatter `description`, or a child directory's README, replace the list with a discovery command — see [Discovery Over Inventory](#discovery-over-inventory)
- **Skills reference skills, not READMEs**: Reference another skill by its name (the frontmatter `name`) — a README exists to help maintain a repo's work instructions, so anything an actor needs to succeed belongs in a skill. Two exceptions: a [Real Values](#real-values) declaration, and an operation true of exactly one instance, which lives with that instance — name its repository and section (`host-<name>` => "Add a User")
- **Avoid numbered cross-references**: Reference sections by name, not number (e.g., "see UUID Pattern" not "see Pattern 13") - numbered references break when content is reordered
- **Current references only**: Remove historical context and deprecated approaches from work instructions — a plan keeps its history until it is archived (see [Planning Documents](#planning-documents))
- **Maintain TOC**: Update the table of contents when adding or removing major sections and only include ## and ### sections

## CRITICAL: No Real User or Company Data

⚠️ **Never include actual company names, email addresses, user credentials, or real employee information in work instructions that will be committed to public repositories.**

**Always use fictional/generic placeholders:**

| Safe Replacement | Use For |
|----------------|---------|
| `ACME` | Company/tenant names |
| `example.com` | Email domains |
| `user@example.com` | Email addresses |
| `[CLIENT_ID]` | Numeric identifiers |
| `[SET_PASSWORD]` | Password examples |

**Why this matters:** Public repositories expose work instructions to the world. Real data creates attack surface (valid domains for phishing, username patterns, system IDs) and violates privacy. Generic examples communicate patterns without risk.

**When in doubt:** Use `example.com` for emails/domains, `ACME` for company names, and bracket placeholders like `[CLIENT_ID]` for numeric identifiers. Keep the *shape* of the real thing when the shape teaches something — `ACMEsN` shows that a sub-account is derived from its parent in a way `[ACCOUNT_ID]` does not.

### Real Values

The purpose of this section is to say when a repository may hold real values, and how it declares them.

This is important because some records exist *to be* real. A mapping of which account belongs to which person cannot be verified against `ACMEsN` — placeholders would document nothing. Left undeclared, though, real values spread from that one record into the examples around it.

So the test is **purpose, not repository visibility**:

| | Instructional | Register |
|---|---|---|
| Purpose | Show the shape of a command or argument | Be the record — the real mapping *is* the content |
| Rule | Always a placeholder, in any repo | Real values required |
| Why | Examples get copied, and a copied real identifier is how the wrong account gets touched | A placeholder destroys the function |

Visibility decides only whether a register is *permitted*, never whether an example may be real.

**Declaring a register.** A repository whose default is placeholders — every `wi-*` repo, and anything that could become public — may hold a register when every condition below holds:

1. The repository is private.
2. Its README declares the register under a `## Real Values` heading, naming what is real and **why it must be**.
3. The real values are confined to that one named section of one document, or to one declared directory that holds nothing else.
4. The declaration carries a **relocation trigger**: what happens before the repo becomes public or the register moves.

The fixed heading is what makes this auditable — `rg -l '^## Real Values' */README.md` enumerates every register in the workspace before a visibility change, which no prose convention can.

The declaration lives in the README because it is maintenance metadata: it answers "may this repo hold real values, and where" for whoever audits or publishes the repo, and it must be findable without opening a skill. This is one of the two cases where a skill may point at a README, and only for that governance — see [Skills reference skills, not READMEs](#document-maintenance-guidelines). The skill holding the register still states locally whatever an actor needs to act correctly, which is that its own examples use placeholders.

**Instance and internal repos are different by design.** A `host-*` repo is private and holds the real names, paths, and operational detail of the one instance it serves — that is its purpose, so it needs no declaration. The same holds for internal company documentation. The declaration discipline exists for repos where placeholders are the norm and a register is the exception.

## DRY

Go to great effort to "Don't Repeat Yourself" (DRY). Be kind, clear and concise.

Two repetitions are sanctioned, both in the workspace `AGENTS.md` because it is the only text present in every session. It restates the difference between a `-tool` and a `-task` skill, because an actor has to choose a skill before it can load one; and it carries the inspection commands of a safety guardrail that must work before any skill is loaded, because a guardrail behind a hop gets skipped. Keep each to what that moment requires; the detail lives in the owning skill — for skill types, [Skills](#skills).

## Progressive Conformance

The purpose of this section is to decide how much of an existing document must meet the current standard when you change it.

This is important because these standards evolve, and documents written before a principle existed do not update themselves. Read literally, "conform to work instructions" turns every small edit into a repo-wide audit; ignored entirely, non-conformance becomes permanent and the standard becomes fiction. So conformance expands over time, guided by how close the gap sits to the change you are making:

| Scope | Expectation |
|-------|-------------|
| The content you are changing | Meet current standards — not optional |
| The rest of the document you touched | Fix cheap, low-risk gaps such as frontmatter, naming, a stale cross-reference, or an inventory section; a larger rewrite is a judgment call, not a duty |
| Any other document | Leave it alone |

**Name what you do not fix.** When you notice non-conformance outside your change, say so when you report the change so the knowledge is not lost, and let the owner decide whether it earns its own effort. Silent tolerance and unrequested rewrites are both failures.

Expect older documents to lag. A gap in one is work not yet done — never a pattern to copy or a precedent to cite.

## Me, We, Enterprise

The purpose of this section is to offer a shared way to talk about who a work instruction is for, so you can meet a reader where they are.

This is a consideration rather than a rule. The idea is young and will evolve alongside our tooling, so treat it as vocabulary worth holding in mind while you write.

- **me** — someone says "I want to think about the following ...". Consider a personal `me-*` repo, where an idea can be rough and still be useful. See the `personal-repo-tool` skill for what belongs in one.
- **we** — a `wi-*` repo. This is how we share skills, and it is where most work instructions live.
- **enterprise** — today every actor sees every skill we share; as the infrastructure evolves, a role's world will shrink to the skills that role needs.

Writing a me-scope idea so it could move to `wi-*` later is a kindness to your future self rather than an obligation.

## Documentation Style

Our goal is to speak to all operating styles in a way they wish to be communicated with. The following is a framework for accomplishing this goal.

- **Get the point**: Start with the phrase "The purpose of this ... is to ...". By simply stating this phrase, you will lower the tension of driving style users.
- **Big Picture**: Follow the purpose with "... is important because ...". By explaining "what's in it for them", we lower the tension of expressive style users.
- **Details**: After stating the what "point" and the why "picture", supply the needed details as is appropriate. By supplying appropriate details, we lower the tension of analytical style users.
- **Friendly**: Stay people friendly. Almost everyone likes it when we are friendly.

## Content Selection Guidelines

The purpose of this section is to help you decide what content to include or exclude from work instructions.

This is important because of **Word Liability** — every word costs future maintenance effort. Write the minimum needed for success.

### What to Include

Include content that is **specific to your organization**:
- Your vocabulary and terminology
- Your specific process variations
- Your system configurations and settings
- Your role definitions and boundaries
- Your approval workflows and authorities
- Your specific business rules and policies

### What to Exclude

Exclude content that is **general knowledge or industry standard**:
- General concepts (e.g., "what is an invoice")
- Industry standard processes (e.g., "how accounting works")
- Tool vendor documentation (e.g., "how to use a spreadsheet") — see [Vendor Documentation and Tooling](#vendor-documentation-and-tooling)
- Widely available tutorials (e.g., "how to write markdown")

### Decision Framework

When writing, ask yourself:
1. **Is this unique to our organization?** → Include it
2. **Could AI answer this from general knowledge?** → Exclude it
3. **Does this explain HOW we do it differently?** → Include it
4. **Does this explain WHAT something is generally?** → Exclude it

### Vendor Documentation and Tooling

The purpose of this section is to decide what a work instruction says about something a vendor maintains. A vendor is whoever maintains it outside `oeig-io`, commercial or open source. Their documentation and tooling include docs, API references, changelogs, source code, CLIs, libraries, skills, MCP servers, and sandboxes.

This is important because the vendor keeps its material current and we cannot. A copy is right the day it is written and wrong from the day the vendor changes, with nothing to say which day that was.

**Reference what the vendor maintains; write only what is ours:**

- Where the vendor's documentation and tooling live on our hosts, and how to install and verify each. A table with a verify command and a source link per row is routing, not an inventory — see [Discovery Over Inventory](#discovery-over-inventory).
- Our configuration, credentials, and conventions.
- Which of several overlapping vendor surfaces to use for which job.
- Behavior we verified that differs from what the vendor implies, quoted with the exact error text.

**State the precedence in the work instruction:** the vendor wins on its own product; the work instruction wins on our wiring.

**Restate a vendor fact only when an actor would otherwise miss a deadline or an irreversible step** — one line, linked to the source. A guardrail behind a hop gets skipped.

**A vendored copy is the one sanctioned copy:** verbatim, frozen at a named version, with its origin recorded, and kept only to pin a contract our scripts depend on.

### Media Selection

Choose media based on long-term maintenance cost:

**Words (preferred)**
- Use for: Processes, policies, rules, definitions
- Benefits: Easy to maintain, search, version, and AI-process
- Update frequency: Frequent updates manageable

**Pictures (use sparingly)**
- Use for: Complex spatial relationships, UI layouts when unavoidable
- Drawbacks: Outdated quickly, not easily searchable, harder to version
- Update frequency: Only if rarely changes

**Videos (avoid unless critical)**
- Use for: One-time events/scenarios like initial launch demonstrations
- Drawbacks: Highest maintenance cost, most difficult to search or version
- Update frequency: Often impractical to maintain

## Scratch Files

The purpose of this section is to say where a command in a work instruction may write a scratch file.

This is important because a machine that several people share gives them one filesystem, where a fixed `/tmp/<name>` path is world-readable and two runs collide on it.

**Never point a command that writes a scratch file at a fixed, bare `/tmp/...` path.** Give it a private per-user directory — `$TMPDIR` where the host provides one, `mktemp -d` where it does not:

```bash
scratch=$(mktemp -d)
```

A shared server we run must give each of its users a private scratch directory — see `wi-container-management/host-contract.md` → "Shared Users".

## README

README documents serve a specific purpose in every `oeig-io` repository we author — not a fork of an upstream project, which follows the upstream's conventions: **concepts and discovery, not implementation details**.

### Purpose

**Focus on the "why" and "when", not the "how":**
- Module/directory purpose and organizational integration
- Conceptual overview of what problem it solves
- Quick start examples showing typical usage patterns
- Routing: which work instruction or child directory answers which need — see [Discovery Over Inventory](#discovery-over-inventory)

**Implementation details belong in work instructions:**
- Detailed step-by-step procedures → Task documents
- Specific tool usage and parameters → Tool documents
- Responsibilities and boundaries → Role documents

### Discovery Over Inventory

The purpose of this section is to decide what a README lists and what it leaves to a command.

This is important because a hand-maintained list of a directory's contents is duplicated effort that grows every README and drifts. Each skill already declares what it is and when to reach for it in its frontmatter `description` — the one field an actor actually loads (see [Skill Description](#skill-description)). A README bullet that paraphrases that field creates a second source of truth, and the paraphrase is the copy that goes stale. Any other directory does the same job with its own README (see [When to Create a README](#when-to-create-a-readme)), so a parent never needs to describe its children. The pull to write the list anyway is strong — models especially reach for an annotated directory tree — and these are the rules that answer it. The workspace `AGENTS.md` models the habit to copy: things are self-locating by name prefix rather than by a maintained list.

**The test: if a line is derivable from a filename, a frontmatter `description`, or a child directory's README, it is an index entry, not documentation.** Index entries are discovered, not written. They usually gather under a heading like `## Repo Structure`, `## File Structure`, `## Layout`, or `## Files`.

| Derivable — discover it | Not derivable — write it |
|-------------------------|--------------------------|
| Which files exist | Why this repo exists |
| What each one does | Which sibling to reach for when several look alike |
| The directory layout | Dependency or reading order among them |
| A script's flags (`--help`) | Relationships to other repos, and invariants spanning skills |
| | Status of a named pattern whose skill is not written yet |
| | A contract — paths, modes, or owners that must hold, not merely what exists today |

Hand the reader the commands instead:

```bash
ls *-tool*                                    # what skills does this repo hold?
rg -N '^description:' *-tool.md */SKILL.md    # what is each one for?
head -n 3 */README.md                         # why does each directory exist?
```

**Write the "which one?" section, not the "what exists?" list.** A reader arrives with a problem, not a wish to browse. A short table routing a need to a skill earns its words; a flat list of every artifact does not.

**Exception — enumerate when each line carries something new.** A list is worth maintaining when it adds what a `description` cannot: reading or dependency order, a status marker for a pattern not yet written, or the axis that separates near-identical siblings. Keep it to one line per artifact, and make that line say something the `description` does not.

**An annotated tree is still an inventory.** A comment beside each child only seems to carry something new: it describes that child, so move it into the child — its README, its `SKILL.md`, or a file's own header.

**Delete an inventory in a document you touch; never refresh it.** First move any line that carries something non-derivable into the section or child README that owns it, then delete the rest. A refreshed inventory is the same liability with a new date.

### Structure

```markdown
# [Directory/Module Name]

Brief description of purpose and integration (2-3 sentences).

## Related Documentation

[Links to external references or related modules]
```

### When to Create a README

**Give each directory you author a README that says why it exists.** This is the default, and it is what keeps inventories from forming: a directory that explains itself leaves its parent nothing to list. When you are tempted to describe a child in its parent, write it into the child's README instead.

**Be pragmatic about common names.** A directory whose common name already says why it exists — `pictures/`, `scripts/`, `planning/`, `archive/` — can go without one, because the name does the README's job and leaves the parent nothing to explain either. The test: if you would want to annotate the directory in its parent, it needs its own README.

A subdirectory's README can be two sentences: why the directory exists, and how it differs from its siblings. Describe its layout only when that is not self-evident, and never list what it holds.

A repository's root README does a little more so anyone (human or AI) can tell at a glance why the repo exists and where to go next: the repo name, a one- to two-sentence purpose, and enough routing to reach what the reader came for. **Every `wi-*` repository has one**, even when it holds a single work instruction.

**Keep each README short.** Roughly 200 lines is the signal that it carries detail belonging in a child directory's README or in a work instruction. Move that detail down, and leave the parent the reason a reader would descend — never a list of children. Do not repeat a parent's content in its child, and do not link a child back to its parent.

**These directories need no README:**

- **A directory skill** — its `SKILL.md` is the README for anyone using the skill. A `README.md` beside it is optional and serves only its maintainers: how to test and change the skill, and decisions worth not relitigating — never usage, which belongs in `SKILL.md`, and never a layout inventory.
- **A skill's artifact directories** (`scripts/`, `references/`, `examples/`, …) — `SKILL.md` explains them; see [Where Skill Content Belongs](#where-skill-content-belongs).
- **A directory whose layout a tool or language fixes** — `.git/`, `.github/`, Java package paths, a site generator's content directories (where a `README.md` may publish as a page).
- **Build output and vendored third-party code.**

**Existing directories.** Give a directory you create its README in the same change. An existing directory without one is deferred work: add the README while you are working there and know why the directory exists; when you do not know, name the gap rather than guess — see [Progressive Conformance](#progressive-conformance).

Don't add a README that would only restate its parent or duplicate a work instruction's summary.

## Planning Documents

The purpose of this section is to say where a planning document lives and what happens to it when it goes stale.

This is important because a plan reads as current until something says otherwise. A stale plan beside live ones steers the next reader — especially an AI session that loads the whole directory — toward decisions we already reversed.

**A plan lives in the owning repo's `planning/` directory.** It is a working document, not a work instruction: it may carry history, options, and dead ends, so [Current references only](#document-maintenance-guidelines) and [Directory Structure](#directory-structure) do not bind it. What a plan settles moves into the skill, README, or issue that owns it — see `github-issue-management-tool` → "File It Last".

**When a plan goes stale, move it to `planning/archive/`.** A plan is stale when it is superseded, abandoned, or done and no longer guides work. When only part of it is stale, revise it in place. A plan that is a directory moves whole.

```bash
git mv planning/<name>.md planning/archive/<name>.md
```

- **Keep the filename.** The directory says archived and git says when — no `-archived`, `-deprecated`, or `.archive.<date>` suffix.
- **Add one banner line under the title** with the date, the reason, and the successor if there is one:
  `> ⚠️ **Archived YYYY-MM-DD** — superseded by [<successor>](../<successor>.md). Links inside are not maintained.`
- **Repoint live references in the same change.** Leave the links inside the archived plan alone.
- **Do not edit an archived plan.** To revive one, `git mv` it back and remove the banner.

`archive/` means the same thing wherever it appears: kept, but no longer the working version. Like `planning/`, it needs no README and no index — `ls planning/archive/` is the index.

## Contracts

The purpose of this section is to define a contract — the standard every repository in one family meets — and how it relates to this document.

This is important because a family such as `host-*` has requirements no other repository shares. Without one home, those requirements scatter into READMEs and skills; without a fixed tie back to this document, a family drifts into a second standard.

**What a contract is.** One document per repository family, named for its prefix: `host-contract.md` governs every `host-*` repository. It lives in the repository that owns the family's tooling. A repository conforms to its family's contract; it never has one of its own. The families themselves, and every other convention a repository name carries, are defined in the `repo-name-convention-tool` skill (`wi-github`).

**How it relates to this document.** This document is the standard; a contract extends it, never competes with it:

- A contract adds what is true only of its family — structure, naming, lifecycle, deployment.
- Where this document applies differently to the family, the contract says so under a `## Work Instruction Conformance` heading. Each item names the section it adjusts, what changes, and why. A contract with nothing to adjust says "None", so the reader knows the question was asked.
- Anything a contract does not name follows this document. A contract governs only its own family: it cannot change how any other repository, skills included, is written.
- A contract is written to this document's style. It may say how its own requirements apply progressively; otherwise [Progressive Conformance](#progressive-conformance) applies.

**Finding one.** Before changing a repository, read its family's conformance section. From the workspace root:

```bash
rg -l '^## Work Instruction Conformance' --glob '*-contract.md'
```

A family without a contract follows this document as written.

**When to create one.** When a family has requirements every member must meet beyond this document — not before.

## Work Instruction Types

An actor is any entity that assumes a role: human, AI agent, or service.

All work instructions describe processes fulfilled by actors:

- **Principles** - immutable rules that govern execution
- **Roles** - responsibilities and boundaries for any actor
- **Tasks** - actions performed by one or more actors
- **Tools** - resources used to perform tasks

Write documentation that helps any actor understand and execute effectively.

### Principles

Principles describe organization-wide immutable rules that all actors must respect.

The purpose of a principles document (also called a constitution) is to define what must always be true across the organization. This is important because principles provide the foundation that roles, tasks, and tools build upon.

Principles differ from other work instruction types:
- **Principles** = organization-level truths (always true, regardless of actor or action)
- **Roles** = actor-level guardrails (boundaries for a specific actor type)
- **Tasks** = action-level prerequisites (what must be true before this action)

**Structure of a principles document:**

```markdown
# [Organization/Domain] Principles

## Core Principles

### I. [Principle Name]
[What must always be true]
[Why this principle exists]

### II. [Principle Name]
...

## Governance

[How principles are amended]

**Version**: X.Y | **Ratified**: YYYY-MM-DD
```

**Include organization-specific information:**
- Non-negotiable constraints (what must always be true)
- Quality thresholds (measurable standards that apply universally)
- Amendment process (how principles evolve over time)

### Roles

Roles describe the contract between an actor and the organization.

The role work instruction defines boundaries that dictate the extent an actor can augment, automate, or change tasks and tools.

**Include organization-specific information:**
- Authority boundaries and escalation thresholds
- Your vocabulary and terminology (not general definitions)
- Common request patterns and expected responses
- Scope limitations (what's outside this role)

### Tasks

Tasks describe what and how an actor performs an action.

Many task work instructions require the use of tools. You will be tempted to include tool instructions in your tasks. **Don't do it!** If you have a task that depends on a tool, reference the tool work instruction so that someone can find the dedicated instructions when needed.

**Best practice example:**
> Find open orders using the ERP => (reference to tool page)

In this example:
- State the destination using general breadcrumb navigation
- Do not include screenshots or pictures
- Do not explain how to find or navigate the ERP
- Simply describe the path and link to the tool work instructions

**When to write a task.** Write a task when the work fits one of these two situations:

- **A sequence across tools.** Reaching the outcome takes several tools used in order. This is a checklist or workflow: each step passes its result to the next, and the task ends with completion criteria. *Example: auditing a backup. Confirm the job ran, confirm the copy arrived off-host intact, then confirm enough history is kept to restore from.*
- **A choice among tools.** Several tools solve the same problem, and the right one depends on the situation. The task lists the options, the criteria that separate them (speed, cost, recovery point, portability, risk), and which one to pick in which case. *Example: backing up a container. A point-in-time snapshot, a copy of its disk, and a full export each restore differently. The task says which fits a quick rollback and which fits recovery on another host.*

In both cases, the task holds the sequence or the judgment, and each tool's own mechanics stay in that tool's document. Many tasks do both: they choose an option, then walk through it. If there's only one tool and one obvious path, write a tool, not a task.

A task becomes loadable by an actor when it carries skill frontmatter; without that block it stays an ordinary work instruction — see [Skills](#skills).

**Include organization-specific information:**
- Decision points where clarification is needed (your business rules)
- Edge case handling specific to your organization
- Prerequisites and assumptions to verify before acting
- Confidence thresholds (when to confirm vs. proceed)

### Tools

Tools describe the physical and digital resources, systems, and technologies used to execute tasks.

The biggest challenge with tool instructions is finding the minimum documentation needed to create success. Error on the side of writing less and test your work instructions. You can always write more later.

**Naming conventions for tool references:**

Be consistent with how you refer to tool objects:

- **Capitalize window/menu names, lowercase "window"**
  - Example: Sales Order window
  - Example: Payment Term window

- **Use quotes for specific items** when there is potential for confusion
  - Example: Payment Term window => "Net 10" record
  - Example: Status field => "Approved" option

- **Use breadcrumbs for multi-step navigation**
  - Example: ERP => Sales Order window => Line subtab => Process toolbar => Copy Lines process
  - Pattern: System => Window => Tab => Section => Action

**What to include in tool documents** — for a vendor's tool, only what its own documentation does not cover (see [Vendor Documentation and Tooling](#vendor-documentation-and-tooling)):
- How to launch or access the tool
- Navigation patterns within the tool
- Key interface elements and their purpose
- Common operations and workflows
- Tool-specific configurations

**Include organization-specific information:**
- Your system configurations and customizations
- Common error states and what they mean in your context
- How to translate technical outputs to non-technical language

Every tool document is published as a skill — see [Skills](#skills) for its structure, its frontmatter, and the description that gets it loaded.

### Example: Training-Enriched Role Documentation

Here's how organization-specific training information enhances work instructions:

**Role Example - AP Clerk:**

```markdown
# AP Clerk Role

The purpose of this role is to process accounts payable invoices from receipt through payment.

**Authority Boundaries:**
- Approve invoices up to $5,000
- Invoices $5,000-$10,000 require supervisor approval
- Invoices >$10,000 require manager approval

**Organization Vocabulary:**
- "Held invoice" = invoice pending additional information
- "Process invoice" = match to PO, verify amounts, approve, schedule payment

**Common Requests:**
- "Where's invoice #123?" → Check ERP status, provide current state
- "Rush this payment" → Verify authority, escalate if >$5,000
```

This example shows organization-specific content (YOUR approval thresholds, YOUR terminology, YOUR escalation rules) rather than general concepts.

## Skills

The purpose of this section is to publish a tool or task work instruction as a skill, so an actor can load it at the moment it is needed.

This is important because an actor only ever sees two fields of a skill until it decides to open one: the `name` and the `description`. Everything else — structure, artifacts, the document itself — is available only after that decision. So the type belongs in the name, the trigger belongs in the description, and `SKILL.md` has to reward the actor who opens it.

Two of the four work instruction types publish, and what belongs in each is settled by [Tasks](#tasks) and [Tools](#tools). A **tool** is a skill by convention: every tool document carries frontmatter. A **task** is a skill only when you say so, which keeps a task that no actor needs to load an ordinary work instruction — see [Skill Frontmatter Standards](#skill-frontmatter-standards). Principles and roles do not publish.

`wi-base/refresh-skills.sh` does the publishing: it discovers both structures below in every `wi-*` directory and links them into `.agents/skills/oeig/`, the cross-agent location that pi and opencode read. See `wi-base/README.md` => "Skill Mapping" for linking other harnesses.

### Skill Structures

The purpose of this section is to choose the shape a skill's source takes. Skills support two structures — pick the simplest one that fits.

**1. Single-file skill (default)**

Use when the documentation stands alone with no companion files.

```
wi-{scope}/
└── {skill-name}-tool.md          # or {skill-name}-task.md
```

**2. Directory skill (with artifacts)**

Use when the skill ships helper scripts, sample configs, or other artifacts that travel with the documentation.

```
wi-{scope}/
└── {skill-name}-tool/            # or {skill-name}-task/
    ├── SKILL.md
    ├── scripts/
    │   └── helper.py
    ├── references/
    │   └── error-codes.md
    ├── env-var/
    │   └── {subject}-load-env.sh
    └── examples/
        └── sample.yaml
```

Key rules:
- The directory name carries the type suffix (`-tool` or `-task`), which is what marks it as a skill source.
- The skill document inside is always named `SKILL.md`.
- Supporting artifacts live in flat subdirectories one level deep (e.g., `scripts/`, `references/`, `examples/`). Avoid deeper nesting — see [Directory Structure](#directory-structure).
- `scripts/` holds runnable artifacts; `references/` holds documentation an actor reads on demand. See [Where Skill Content Belongs](#where-skill-content-belongs).
- `env-var/` holds the skill's credential loaders — sourced, never run, carrying vault paths and never secret values. See the `load-env-file-tool` skill for when a skill ships one and how to write it. Not `env/`: Python `.gitignore` templates ignore that name at any depth, so git would silently skip the loaders.

**Choosing between the two:**

| Choose single-file when... | Choose directory when... |
|----------------------------|--------------------------|
| Pure documentation with no companion files | The skill includes runnable scripts referenced by the doc |
| All examples fit inline in code blocks | The skill ships sample data or configuration files |
| No artifacts to version alongside the doc | Grouping artifacts with the doc adds clarity |

Both forms use the same frontmatter, whichever type they carry (see [Skill Frontmatter Standards](#skill-frontmatter-standards) below).

### Where Skill Content Belongs

The purpose of this section is to decide what belongs in `SKILL.md` versus a companion file.

This is important because skills are *loaded*, not browsed. Only a skill's `name` and `description` stay in context; an actor must choose to read `SKILL.md`, then choose again to read anything deeper. Every hop is a decision that can be skipped — and an actor who finds `SKILL.md` apparently complete will invent a flag rather than go looking for the real one. A README is read by a human who follows links at no cost, so the parent/child split that suits README trees is the wrong instinct here.

**`SKILL.md` must stand alone for the primary use cases.** An actor that reads only `SKILL.md` should complete the common paths correctly, including how to invoke any bundled script and the flags those paths require. Scripts live in `scripts/` for maintainability — that is a code-organization choice, not a documentation boundary. Documenting how to run them is not duplication. This applies to what we own: for a vendor's tool, `SKILL.md` stands alone for our wiring and names the vendor's skill or page for the rest — see [Vendor Documentation and Tooling](#vendor-documentation-and-tooling).

**Split by how often content is needed, not by where the files live.**

| Keep in `SKILL.md` | Move to `references/` |
|--------------------|-----------------------|
| Primary use cases and their commands | Exhaustive flag or option matrices |
| Flags the common paths require | Troubleshooting and rare error states |
| Invariants and rules an actor must respect | Deep background or protocol detail |
| Where artifacts live and how to run them | Large samples and fixtures |

**Name the trigger, not just the file.** When you do split, state *when* to read further — "read `references/errors.md` when a call returns 4xx" — rather than leaving a bare pointer. A pointer without a condition is routinely ignored.

**Size is the signal to split.** Under roughly 500 lines, prefer one self-sufficient `SKILL.md`. Past that, move the least-used material into `references/` and keep the entry point tight.

> ⚠️ **Warning** - Do not put a README inside a skill's `scripts/` that restates how to use the scripts. That content belongs in `SKILL.md`, and the script's own `--help` header serves anyone at a terminal. A third copy drifts out of date. The same holds for any artifact directory (`templates/`, `examples/`, `references/`): a file-by-file inventory there duplicates what `ls` and `SKILL.md` already give the reader.

### Skill Description

The purpose of this section is to write a skill `description` that gets the skill loaded at the right moment.

This is important because the `name` and `description` are the only parts of a skill always in context (see [Where Skill Content Belongs](#where-skill-content-belongs)). The name says which resource and which type; the description is not a title — it is the trigger an actor matches against a situation. A description that states only *what* a skill does is read and passed over by the actor who does not recognize their problem as the one it solves.

**Name the situation, then the mechanism.**

| Weak (what only) | Strong (situation first) |
|------------------|--------------------------|
| "Run a pi sub-agent in a detached tmux session under a persisted session id." | "Hand a task to a pi sub-agent running in a detached tmux session — use when work is long-running, output-heavy, or splits into independent pieces worth running in parallel." |

Carry three things, in this order:

- **The trigger** — "use when ...", stated as the need or symptom, not the feature.
- **The actor's own words** — the phrasing someone would actually type, including synonyms ("audit" and "review" mean the same request).
- **The boundary** — when sibling skills look alike, say which wins ("for anything you watch yourself, use pi-headless-tui").

Keep it to one to three sentences: it costs context on every request. This is [Documentation Style](#documentation-style) compressed — point, then why, and no details.

### Skill Frontmatter Standards

The purpose of this section is to write the frontmatter that turns a document into a skill.

This is important because the block is the whole contract. It decides whether the document publishes at all, under what name an actor knows it, and against which situations that actor matches it.

**Publishing is mandatory for tools and opt-in for tasks.** Add frontmatter to every tool source — a tool document is a skill by convention, so one missing `name:` fails the refresh. Add it to a task source only when an actor should be able to load that task; omit the block and the task stays an ordinary work instruction, which is how a task nobody needs to load keeps out of the index.

**Frontmatter Structure:**

```yaml
---
name: {kebab-case-identifier}-{tool|task}
description: {situation-first-trigger}
compatibility: opencode
metadata:
  type: {tool|task}
  original_file: {source-path-within-the-wi-directory}
  category: {functional-category}
  scope: {scope-identifier}
---
```

**Field Definitions:**

| Field | Description | Example |
|-------|-------------|---------|
| `name` | The published identity, kebab-case, carrying the type suffix — see [Naming a Skill](#naming-a-skill) | `idempiere-rest-api-tool`, `backup-audit-task` |
| `description` | Situation-first trigger: what the skill does *and* when to reach for it — see [Skill Description](#skill-description) | "REST API patterns for authentication..." |
| `compatibility` | Always `opencode` | `opencode` |
| `metadata.type` | `tool` or `task`, matching the suffix | `tool` |
| `metadata.original_file` | Path of the source document within its `wi-*` directory: the filename for a single-file skill, `{directory}/SKILL.md` for a directory skill | `idempiere-rest-api-tool.md` or `nws-tx-alerts-api-tool/SKILL.md` |
| `metadata.category` | Functional category (e.g., integration, debugging, data, backup) | `integration` |
| `metadata.scope` | The owning `wi-*` directory name without its `wi-` prefix. Sibling repos serving one system share a scope — `wi-idempiere-admin` and `wi-idempiere-oeig` are both `idempiere` | `idempiere`, `incus` |

**Example:**

```yaml
---
name: idempiere-rest-api-tool
description: REST API patterns for authentication, CRUD operations, nested record creation, process execution, and query filtering in iDempiere
compatibility: opencode
metadata:
  type: tool
  original_file: idempiere-rest-api-tool.md
  category: integration
  scope: idempiere
---
```

A task uses the same block, with `-task` in the name and `type: task`.

> ⚠️ **Warning** - `name` is the only field the publisher enforces: it must be kebab-case and unique across the workspace, and a duplicate stops the refresh. The rest are conventions that let a human audit the index by type, category, and scope — a skill missing them still publishes, so only review catches the gap. Write them anyway.

#### Naming a Skill

The purpose of this section is to choose the `name` an actor will see.

This is important because the name is the published identity: it becomes the skill's directory, and it is the only thing besides the description that reaches an actor. The filename never does.

- **Carry the type suffix** — `-tool` or `-task`, matching the source. An actor choosing between skills can then see whether it is loading a single resource or a procedure that coordinates several.
- **Keep the name meaningful alone.** Usually it is the source name without `.md`. Where a source leans on its directory for meaning, the name must not: `wi-typst/deck-tool/` publishes as `typst-deck-tool`, because `deck` says nothing on its own.
- **Follow [Document Naming Convention](#document-naming-convention)** — dominant word first, type last, lowercase and hyphenated.

Renaming a skill moves its published directory, so every path built from the old name breaks. Repoint those paths in the same change, and search the scripts too — a stale path in prose reads wrong, while a stale path in code fails at runtime.

## Prompts

The purpose of this section is to distinguish a prompt from a work instruction, and to say where each belongs.

This is important because a prompt looks like a task and is written by the same hand. Filed as one, it becomes a second copy of the procedure it invokes — or it drags instance detail (a container name, a project, one host's README) into a repo meant to be shared. The difference is *who chooses it*: an actor loads a skill when its `description` matches a situation (see [Skill Description](#skill-description)); a person types a prompt by name, already knowing what they want.

| | Task work instruction | Prompt |
|---|---|---|
| Chosen by | an actor matching a situation | a person, by name |
| Holds | the reusable procedure | the instance, the arguments, and a reference to the procedure |
| Lives in | a `wi-*` repo | the repo that owns the instance (`host-*`, `install-*`) |
| Named by | [Document Naming Convention](#document-naming-convention), type suffix included | the same convention minus the suffix — the filename becomes the command (`/backup-audit`) |

**A `wi-*` repo holds no prompts.** Coordinating several tools into a repeatable sequence is a task — write the task. A prompt then narrows that task to one instance and supplies the details only that instance has.

**When a prompt accumulates scope, checks, and boundaries, it has become a task.** Move that content into a task and leave the prompt thin: what is different here, what is known that helps, and what is out of bounds. Never let both carry the checklist.

## Why Markdown

The purpose of this section is to explain why markdown is the preferred format for work instructions.

This is important because markdown works everywhere and ensures your words remain accessible and usable indefinitely.

**Mass utilization:**
- **Web** - Renders beautifully in browsers and documentation sites
- **Terminal** - Readable in command-line interfaces and text editors
- **Code** - Native format in development environments and version control
- **AI** - Easily processed by language models and automation tools
- **Plain text** - Future-proof, tool-independent, always accessible

**Key benefits:**
- Human-readable in raw form (no special tools required)
- Machine-readable for automation and AI processing
- Version control friendly (git tracks changes clearly)
- Platform independent (works on any operating system)
- Zero lock-in (never trapped in proprietary formats)

Avoid formats like Word documents or Google Docs that trap your content in specific tools. Markdown keeps your words free and universally accessible.

## Markdown Document Structure

The purpose of this section is to establish proper heading hierarchy in markdown documents.

This is important because correct structure ensures documents are scannable, navigable, and accessible.

**Document Structure:**
- `#` (H1) = Document title (one per page on the first line)
- `##` (H2) = Major sections
- `###` (H3) = Subsections
- This hierarchy makes documents scannable and navigable

As a general rule, include a 'Table of Contents' or TOC as the first `##` (H2). Here is a quick script to help visualize in list form the current TOC of any markdown document:

```
./toc.sh <file.md>            # print the TOC
./toc.sh <file.md> --insert   # write it into the file, creating the '## TOC' section
```

`--insert` is idempotent: it replaces the entries under an existing `## TOC` rather than adding a second one, so re-run it after changing headings.

## Markdown Task Lists

Task lists are a common tool when creating work instructions. Humans understand them. AI understands them. Use them to articulate clear and concise steps, dependencies, and completion criteria for any process or workflow.

### Simple Task List Example

In Markdown, you create task lists by doing the following:

- [ ] start with a bullet '-' for unordered lists or a '1.'
- [ ] follow the bullet with brackets '[ ]'

The above is a bulleted (unordered) list. Here is how you create a numbered list where the numbers will auto-increment when viewed in a markdown format:

1. [ ] First item
1. [ ] Second item
1. [ ] Third item

> **📝 Note** - this example needs to be replaced with an existing reference to confirm with the above guidelines.

### Hierarchical Task List Example

There are times when a task list item needs a sub task.

Here is an example illustrating how to extract an invoice from email
- [ ] Check for PDF attachments
- [ ] Parse email body if no attachment
- [ ] Extract key fields
  - [ ] Invoice number
  - [ ] Amount
  - [ ] Due date

> **📝 Note** - this example needs to be replaced with an existing reference to confirm with the above guidelines.

## Document Naming Convention

Here are guidelines for naming work instruction files:

- Case and format:
  - Begin the file name with the most dominant word. 
  - Adjectives should go next.
  - The work instruction type (role, task, tool) should go last.
  - Example: 'invoice-ap-email-to-document-process-task.md'
  - This convention ensures like documents appear next to each other in an alphabetical list.
- use all lower case and '-' instead of spaces. This practice ensures quick and easy processing on all platforms.
- A skill that needs supporting artifacts uses a directory carrying the same type suffix (no `.md`) containing a `SKILL.md` file. See [Skill Structures](#skill-structures).
  - Example: `nws-tx-alerts-api-tool/` containing `SKILL.md` and a `scripts/` subdirectory.
- The file name is a convention for the humans who maintain the repo. What an actor sees is the frontmatter `name` — see [Naming a Skill](#naming-a-skill).

## Directory Structure

**Default: prefer flat structure.** Place work instructions directly in their `wi-*` directory with no sub-directories. Here is why:

- You can search for key terms using `ls *some-term*` with no additional complexity or recursive search.
- You can see all documents in one place.
- A directory hierarchy only has one dimension. There are times when a document belongs in two or more places.
- Use tags in your markdown to assign multiple organization strategies to a single file.
- Tags are easy to identify and reason about.

**Exception: skills that ship artifacts.** Some skills include supporting files (helper scripts, configuration samples, data fixtures) that travel with the skill. In that case, package the skill as a directory using its type suffix — see [Skill Structures](#skill-structures) for the layout.

**Avoid nested labyrinths.** When a skill is packaged as a directory:

- Keep subdirectories one level deep (e.g., `scripts/`, `examples/`). The skill should still feel flat.
- If you find yourself nesting further, reconsider whether the content belongs as a separate skill, in another repository, or as inline documentation.
- Roles and principles documents remain flat in their `wi-*` directory; only a published skill earns a directory, and only to hold artifacts.
- Do not add a `prompts/` directory to a `wi-*` repository — a prompt belongs with the instance it names (see [Prompts](#prompts)).

## Tags

There are times when you need to need to tag to the bottom of a work instruction as belonging to a group or concept. Use the tagging convention to 'tag' the document with a key term. Here is an example where you can tag a document as belonging to multiple roles.

```md
This is a sample work instruction with a bunch of details.

Tags: #role-ap-clerk #role-ap-manager
```
## Notes Warnings Tips References and Comments

Here is the guide for calling special boxes that draw attention to important information:

```md
> 📝 **Note** - Additional information
> ⚠️ **Warning** - Potential issues
> 💡 **Tip** - Best practices
> 🔗 **Reference** - Links to other instructions
> 💬 **Comment** - Discussion points or feedback
```
