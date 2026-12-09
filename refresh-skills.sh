#!/usr/bin/env bash
# refresh-skills.sh - Create symlinks from wi-*/<type> files to .opencode/skills/ and .pi/skills/
# 
# Skill Structure Support (both tool and task forms):
#   1. Single file:   wi-*/name-tool.md              → symlink to SKILL.md
#                     wi-*/name-task.md              → symlink to SKILL.md
#   2. Directory:     wi-*/name-tool/ (with SKILL.md) → symlink to directory
#                     wi-*/name-task/ (with SKILL.md) → symlink to directory
#
# The published skill name is the frontmatter `name:` field, not the filename
# stem. When a source's frontmatter `name:` does not carry the type suffix its
# filename implies (`-tool` for a tool source, `-task` for a task source), the
# script collects the mismatch and prints a one-line summary at the end with
# the count. Run with --name-audit to list the per-source detail. Exit status
# stays 0 either way. The source basename is a mechanical fallback and may
# drop the meaningful prefix when a published name has a reason to differ
# from its filename (e.g. wi-typst/deck-tool → typst-deck), so renaming is
# always a human judgement call.
#
# Prerequisites:
#   - File or directory name must match pattern: *-tool.md, *-tool/, *-task.md, or *-task/
#   - SKILL.md must have frontmatter with a 'name' field (e.g., `name: name`)
#   - Skill name must match pattern: lowercase letters, numbers, hyphens only
#
# Usage: ./wi-base/refresh-skills.sh [options] [wi-directory...]
# Options:
#   --opencode-only    Create symlinks only for opencode (default: both opencode and pi)
#   --pi-only          Create symlinks only for pi
#   --both             Create symlinks for both opencode and pi (default)
# Examples:
#   ./wi-base/refresh-skills.sh                    # Auto-discover all wi-* directories, both harnesses
#   ./wi-base/refresh-skills.sh --pi-only          # Pi only
#   ./wi-base/refresh-skills.sh wi-idempiere-admin       # Single directory, both harnesses
#   ./wi-base/refresh-skills.sh --opencode-only wi-idempiere-admin  # Opencode only
# 
# A skill name claimed by two sources stops the run before anything is
# touched; every duplicate is listed, with the likely cause and the fix.
#
# Exit codes: 0 = success, non-zero = error

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OPENCODE_SKILLS_DIR="$REPO_ROOT/.opencode/skills"
PI_SKILLS_DIR="$REPO_ROOT/.pi/skills"

# Determine which harnesses to target
TARGET_HARNESS="both"
NAME_AUDIT=false
POSITIONAL_ARGS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --opencode-only)
            TARGET_HARNESS="opencode"
            shift
            ;;
        --pi-only)
            TARGET_HARNESS="pi"
            shift
            ;;
        --both)
            TARGET_HARNESS="both"
            shift
            ;;
        --name-audit)
            NAME_AUDIT=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [options] [wi-directory...]"
            echo "Options:"
            echo "  --opencode-only    Create symlinks only for opencode"
            echo "  --pi-only          Create symlinks only for pi"
            echo "  --both             Create symlinks for both (default)"
            echo "  --name-audit       List sources whose frontmatter name lacks the type suffix"
            echo "                     its filename implies (default: print only a one-line count)"
            echo ""
            echo "Publishes *-tool and *-task sources (single-file and directory forms)"
            echo "from each wi-* directory as skills under .opencode/skills/ and .pi/skills/."
            echo "When any source's frontmatter name lacks the type suffix, the default emits"
            echo "one summary line at the end; --name-audit lists each source. Exit status"
            echo "stays 0 either way. Renaming may need human judgment — the source basename"
            echo "is a mechanical fallback and may drop the meaningful prefix."
            exit 0
            ;;
        -*)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
        *)
            POSITIONAL_ARGS+=("$1")
            shift
            ;;
    esac
done

set -- "${POSITIONAL_ARGS[@]}"

# Get directories to process
# Track whether this is a full refresh (no args) or partial refresh (specific dirs).
# Full refresh wipes the entire skills directory; partial refresh only touches targeted skills.
if [[ $# -eq 0 ]]; then
    IS_FULL_REFRESH=true
    # Auto-discover all wi-* directories (excluding wi-base), sorted.
    # repo-utils is intentionally included as a non-wi- skills source so its
    # tool directories are picked up by the full refresh without renaming it.
    mapfile -t TARGET_DIRS < <(find "$REPO_ROOT" -maxdepth 1 -type d \( -name 'wi-*' -o -name 'repo-utils' \) ! -name 'wi-base' | sort)
else
    IS_FULL_REFRESH=false
    TARGET_DIRS=("$@")
fi

# PHASE 1: Pre-validation - Check all directories exist
for dir in "${TARGET_DIRS[@]}"; do
    if [[ ! -d "$dir" ]]; then
        echo "Error: Directory '$dir' does not exist" >&2
        exit 1
    fi
done

# PHASE 2: Duplicate detection - Collect all skill names and sources
#
# A wi-* directory may contain multiple skills:
#   - any number of `*-tool.md` files   (single-file tool form)
#   - any number of `*-tool/` dirs      (directory tool form, must contain SKILL.md)
#   - any number of `*-task.md` files   (single-file task form)
#   - any number of `*-task/` dirs      (directory task form, must contain SKILL.md)
# Each match becomes its own skill entry. The published name still comes from
# the frontmatter `name:` field, so a tool and a task can share a basename
# stem only if their frontmatter names also differ.
#
# skill_map entries are formatted as: skill_name:source_type:wi_dir:source_path
skill_map=()

# Sources whose frontmatter name lacks the type suffix its filename implies.
# Each entry is `skill_file:skill_name`. The default run prints one summary
# line at the end with the count; --name-audit prints each entry.
NAME_MISMATCHES=()
# Task sources with no frontmatter 'name' -- present in the tree but not
# authored as skills, so reported separately from suffix mismatches.
NOT_SKILL_READY=()
# Skill names claimed by two sources, as `name|first_source|second_source`.
# Collected rather than fatal on the first hit, so one run names them all.
DUPLICATES=()

# register_skill <source_type> <wi_dir> <source_path>
# Validates the skill source, extracts the skill name, checks for duplicates,
# and appends an entry to skill_map.
register_skill() {
    local source_type="$1"
    local wi_dir="$2"
    local source_path="$3"
    local skill_file

    if [[ "$source_type" == "directory" ]]; then
        skill_file="$source_path/SKILL.md"
    else
        skill_file="$source_path"
    fi

    if [[ ! -f "$skill_file" ]]; then
        echo "Error: SKILL.md not found in $source_path" >&2
        exit 1
    fi

    local skill_name
    skill_name=$(sed -n '/^---$/,/^---$/{/^---$/d; /^name: /p}' "$skill_file" | sed 's/^name: //' | head -1)

    # A task source without a frontmatter 'name' is simply not skill-ready:
    # most task documents predate this convention and are ordinary work
    # instructions, so skip them with a warning rather than failing a refresh
    # nobody asked to be about them. A *tool* source missing its name stays a
    # hard error -- every tool file is a skill by convention.
    if [[ -z "$skill_name" ]]; then
        local src_suffix
        src_suffix=$(basename "$source_path"); src_suffix="${src_suffix##*-}"; src_suffix="${src_suffix%.md}"
        if [[ "$src_suffix" == "task" ]]; then
            NOT_SKILL_READY+=("$skill_file")
            return 0
        fi
        echo "Error: $skill_file missing frontmatter 'name'" >&2
        exit 1
    fi

    if [[ ! "$skill_name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
        echo "Error: $skill_file has invalid skill name '$skill_name'" >&2
        exit 1
    fi

    # Collect (don't immediately warn) when the frontmatter name lacks the
    # type suffix the source basename implies. The format of the basename is
    # fixed by the find pattern that selected this source (always
    # `*-tool`/`*-task`), so the suffix is the segment after the last `-`,
    # minus a trailing `.md`. The default run prints one summary line at the
    # end; --name-audit lists each entry. Renaming is always a human
    # judgement call — the source basename is a mechanical fallback that may
    # drop the meaningful prefix (e.g. wi-typst/deck-tool → typst-deck).
    local expected_suffix
    expected_suffix=$(basename "$source_path")
    expected_suffix="${expected_suffix##*-}"
    expected_suffix="${expected_suffix%.md}"
    if [[ "$expected_suffix" != "tool" && "$expected_suffix" != "task" ]]; then
        # Defensive: the find pattern constrains this, but guard so we never
        # silently drop a mismatch if the source selection ever changes.
        NAME_MISMATCHES+=("$skill_file:?:-$expected_suffix")
    elif [[ "$skill_name" != *"-${expected_suffix}" ]]; then
        NAME_MISMATCHES+=("$skill_file:$skill_name")
    fi

    # Check for duplicate skill names across all wi-* dirs
    for entry in "${skill_map[@]}"; do
        local existing_skill="${entry%%:*}"
        if [[ "$existing_skill" == "$skill_name" ]]; then
            local existing_path="${entry#*:}"
            existing_path="${existing_path#*:}"  # strip source_type
            existing_path="${existing_path#*:}"  # strip wi_dir
            DUPLICATES+=("$skill_name|$existing_path|$source_path")
            return 0
        fi
    done

    skill_map+=("$skill_name:$source_type:$wi_dir:$source_path")
}

# discover_skill_sources <wi_dir> <suffix>
# Registers every `*-<suffix>` directory and every `*-<suffix>.md` file
# directly inside `wi_dir` as a skill.
discover_skill_sources() {
    local dir="$1" suffix="$2"

    while IFS= read -r skill_dir; do
        [[ -z "$skill_dir" ]] && continue
        register_skill "directory" "$dir" "$skill_dir"
    done < <(find "$dir" -maxdepth 1 -mindepth 1 -type d -name "*-${suffix}" | sort)

    while IFS= read -r skill_file; do
        [[ -z "$skill_file" ]] && continue
        register_skill "file" "$dir" "$skill_file"
    done < <(find "$dir" -maxdepth 1 -mindepth 1 -type f -name "*-${suffix}.md" | sort)
}

for dir in "${TARGET_DIRS[@]}"; do
    discover_skill_sources "$dir" "tool"
    discover_skill_sources "$dir" "task"
done

# The top-level directory (repo) a source path lives in, relative to the root.
source_repo() {
    local rel="${1#"$REPO_ROOT"/}"
    echo "${rel%%/*}"
}

# True when two repos share their first commit: one is a copy of the other,
# which is what a stale clone of a renamed repo looks like on disk.
same_history() {
    local a b
    a=$(git -C "$REPO_ROOT/$1" rev-list --max-parents=0 HEAD 2>/dev/null | sort | head -1) || true
    b=$(git -C "$REPO_ROOT/$2" rev-list --max-parents=0 HEAD 2>/dev/null | sort | head -1) || true
    [[ -n "$a" && "$a" == "$b" ]]
}

# Duplicates stop the run here, before Phase 3 touches anything, so the
# published skills stay exactly as the last successful refresh left them.
if [[ ${#DUPLICATES[@]} -gt 0 ]]; then
    for entry in "${DUPLICATES[@]}"; do
        IFS='|' read -r name first second <<<"$entry"
        repo_a=$(source_repo "$first")
        repo_b=$(source_repo "$second")
        echo "Error: duplicate skill name '$name' in $repo_a and $repo_b" >&2
        echo "  ${first#"$REPO_ROOT"/}" >&2
        echo "  ${second#"$REPO_ROOT"/}" >&2
        if [[ "$repo_a" != "$repo_b" ]] && same_history "$repo_a" "$repo_b"; then
            echo "  $repo_a and $repo_b share history: one is a stale copy of a renamed repo." >&2
            echo "  Fix: ./repo-utils/git-clone-and-pull-all.sh moves or sets aside the stale copy." >&2
        else
            echo "  Fix: rename one skill (WORK_INSTRUCTIONS.md => 'Naming a Skill')." >&2
        fi
    done
    echo "" >&2
    echo "=== Skills NOT refreshed: ${#DUPLICATES[@]} duplicate name(s); the published skills are unchanged ===" >&2
    exit 1
fi

# PHASE 3: Processing - Create symlinks
#
# Cleanup behavior:
#   - Full refresh (no args):  wipe entire skills dir, then regenerate all skills.
#                              This removes orphaned skills whose source was deleted.
#   - Partial refresh (args):  only remove per-skill entries that will be regenerated,
#                              leaving unrelated skills intact.
if $IS_FULL_REFRESH; then
    [[ "$TARGET_HARNESS" == "opencode" || "$TARGET_HARNESS" == "both" ]] && rm -rf "$OPENCODE_SKILLS_DIR"
    [[ "$TARGET_HARNESS" == "pi" || "$TARGET_HARNESS" == "both" ]] && rm -rf "$PI_SKILLS_DIR"
fi

# Ensure skill root directories exist for enabled harnesses
[[ "$TARGET_HARNESS" == "opencode" || "$TARGET_HARNESS" == "both" ]] && mkdir -p "$OPENCODE_SKILLS_DIR"
[[ "$TARGET_HARNESS" == "pi" || "$TARGET_HARNESS" == "both" ]] && mkdir -p "$PI_SKILLS_DIR"

for entry in "${skill_map[@]}"; do
    skill_name="${entry%%:*}"
    rest="${entry#*:}"
    source_type="${rest%%:*}"
    rest="${rest#*:}"
    source_dir="${rest%%:*}"
    source_path="${rest#*:}"
    
    # Remove any existing entry for this skill name before recreating.
    # On full refresh this is a no-op (parent was wiped). On partial refresh
    # this handles both forms (symlink to dir, or directory containing SKILL.md)
    # and transitions between the two forms cleanly.
    [[ "$TARGET_HARNESS" == "opencode" || "$TARGET_HARNESS" == "both" ]] && rm -rf "$OPENCODE_SKILLS_DIR/$skill_name"
    [[ "$TARGET_HARNESS" == "pi" || "$TARGET_HARNESS" == "both" ]] && rm -rf "$PI_SKILLS_DIR/$skill_name"
    
    if [[ "$source_type" == "directory" ]]; then
        # Directory structure: symlink to the directory itself
        if [[ "$TARGET_HARNESS" == "opencode" || "$TARGET_HARNESS" == "both" ]]; then
            rel_path=$(realpath --relative-to="$OPENCODE_SKILLS_DIR" "$source_path")
            ln -s "$rel_path" "$OPENCODE_SKILLS_DIR/$skill_name"
        fi
        
        if [[ "$TARGET_HARNESS" == "pi" || "$TARGET_HARNESS" == "both" ]]; then
            rel_path=$(realpath --relative-to="$PI_SKILLS_DIR" "$source_path")
            ln -s "$rel_path" "$PI_SKILLS_DIR/$skill_name"
        fi
        
        echo "$skill_name ← $(basename "$source_path")/"
    else
        # Single file structure: symlink to SKILL.md
        if [[ "$TARGET_HARNESS" == "opencode" || "$TARGET_HARNESS" == "both" ]]; then
            mkdir -p "$OPENCODE_SKILLS_DIR/$skill_name"
            rel_path=$(realpath --relative-to="$OPENCODE_SKILLS_DIR/$skill_name" "$source_path")
            ln -s "$rel_path" "$OPENCODE_SKILLS_DIR/$skill_name/SKILL.md"
        fi
        
        if [[ "$TARGET_HARNESS" == "pi" || "$TARGET_HARNESS" == "both" ]]; then
            mkdir -p "$PI_SKILLS_DIR/$skill_name"
            rel_path=$(realpath --relative-to="$PI_SKILLS_DIR/$skill_name" "$source_path")
            ln -s "$rel_path" "$PI_SKILLS_DIR/$skill_name/SKILL.md"
        fi
        
        echo "$skill_name ← $(basename "$source_path")"
    fi
done

echo ""
case "$TARGET_HARNESS" in
    opencode) published_in=".opencode/skills/" ;;
    pi)       published_in=".pi/skills/" ;;
    both)     published_in=".opencode/skills/ and .pi/skills/" ;;
esac
echo "=== Skills refreshed: ${#skill_map[@]} published in $published_in ==="

# Name audit: by default, emit a one-line summary when any source's
# frontmatter name lacks the type suffix its filename implies. With
# --name-audit, list each source. The footer note states that any rename
# suggestion is mechanical and may need human judgment.
if [[ ${#NOT_SKILL_READY[@]} -gt 0 ]]; then
    if [[ "$NAME_AUDIT" == true ]]; then
        echo ""
        echo "Not published (${#NOT_SKILL_READY[@]} task source(s) have no frontmatter 'name'):"
        printf '  %s\n' "${NOT_SKILL_READY[@]}"
        echo ""
        echo "These are task documents, not skills. Add the frontmatter block to publish one"
        echo "(see WORK_INSTRUCTIONS.md => 'Skill Frontmatter Standards'); leaving it off is a"
        echo "valid choice for a task nobody needs a model to load."
    else
        echo ""
        echo "Note: ${#NOT_SKILL_READY[@]} task source(s) are not published (no frontmatter 'name'). Run with --name-audit to list."
    fi
fi

if [[ ${#NAME_MISMATCHES[@]} -gt 0 ]]; then
    if [[ "$NAME_AUDIT" == true ]]; then
        echo ""
        echo "Name audit (${#NAME_MISMATCHES[@]} source(s) lack the type suffix in their frontmatter name):"
        for entry in "${NAME_MISMATCHES[@]}"; do
            skill_file="${entry%%:*}"
            current_name="${entry#*:}"
            if [[ "$current_name" == "?" ]]; then
                echo "  $skill_file (unrecognized source type suffix)"
            else
                echo "  $skill_file (name='$current_name')"
            fi
        done
        echo ""
        echo "Note: a rename to add the suffix is usually a one-line frontmatter change,"
        echo "but the source basename is a mechanical fallback. When a published name"
        echo "has a reason to differ from its filename (see wi-typst/deck-tool → typst-deck,"
        echo "google-ads-tool.md → google-ads-api), audit by hand before renaming."
    else
        echo ""
        echo "Note: ${#NAME_MISMATCHES[@]} source(s) lack the type suffix in their frontmatter name. Run with --name-audit to list. (Renaming may need human judgment — the source basename is a mechanical fallback.)"
    fi
fi
