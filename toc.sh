#!/usr/bin/env bash

# Generate table of contents with links from markdown file
# Usage: toc.sh <file.md> [--insert]
#
#   (no flag)  print the TOC to stdout
#   --insert   write it into the file under a '## TOC' heading, creating that
#              section after the H1 intro if it does not exist yet, or
#              replacing the entries if it does
#
# Headings are matched after fenced code blocks are removed, so a '#' comment
# inside a bash example is never mistaken for a section. The H1 title and the
# TOC's own heading are skipped; everything else at ## and ### becomes an entry.

set -euo pipefail

FILE=""
INSERT=false

for arg in "$@"; do
    case "$arg" in
        --insert) INSERT=true ;;
        -h|--help) sed -n '3,13p' "$0" | sed 's/^# \?//'; exit 0 ;;
        -*) echo "Error: unknown option '$arg'" >&2; exit 1 ;;
        *) FILE="$arg" ;;
    esac
done

if [ -z "$FILE" ]; then
    echo "Usage: $0 <file.md> [--insert]"
    exit 1
fi

if [ ! -f "$FILE" ]; then
    echo "Error: File '$FILE' not found"
    exit 1
fi

# Collect headings, skipping the H1 title and any existing TOC heading. Both are
# matched explicitly rather than by position, so a document that has no TOC yet
# keeps its first section.
generate_toc() {
    local seen_h1=false
    declare -A seen_anchor

    # SC2016: the backticks are a literal code fence, not a command substitution
    # shellcheck disable=SC2016
    sed '/^```/,/^```/d' "$FILE" | grep "^#" | grep -v "^####" | while IFS= read -r line; do
        # Determine heading level and extract text
        if [[ $line =~ ^###[[:space:]](.+)$ ]]; then
            text="${BASH_REMATCH[1]}"
            indent="  "
        elif [[ $line =~ ^##[[:space:]](.+)$ ]]; then
            text="${BASH_REMATCH[1]}"
            indent=""
        elif [[ $line =~ ^#[[:space:]](.+)$ ]]; then
            # The document title - skip it, but only the first one
            if [ "$seen_h1" = false ]; then
                seen_h1=true
                continue
            fi
            continue
        else
            continue
        fi

        # Skip the TOC's own heading so regenerating is idempotent
        shopt -s nocasematch
        if [[ $text == "TOC" || $text == "Table of Contents" ]]; then
            shopt -u nocasematch
            continue
        fi
        shopt -u nocasematch

        # Strip inline markup from the link text: `code`, **bold**, and
        # *emphasis*. A lone asterisk is text, not markup, so it stays: the
        # glob in "What a host-* Repo Is" must survive into the TOC.
        # shellcheck disable=SC2016
        clean=$(printf '%s' "$text" | sed -E 's/`//g; s/\*\*//g; s/\*([^*[:space:]]([^*]*[^*[:space:]])?)\*/\1/g')

        # Generate the anchor the way GitHub does: lowercase, spaces to
        # hyphens, and drop everything except letters, digits, hyphens and
        # underscores. Underscores stay: they are part of identifiers such as
        # `web_search` or AD_Package_Exp, and GitHub keeps them in the anchor.
        anchor=$(echo "$clean" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | sed 's/[^a-z0-9_-]//g')

        # Duplicate headings get -1, -2 ... exactly as GitHub numbers them
        if [[ -n "${seen_anchor[$anchor]:-}" ]]; then
            count=${seen_anchor[$anchor]}
            seen_anchor[$anchor]=$((count + 1))
            anchor="${anchor}-${count}"
        else
            seen_anchor[$anchor]=1
        fi

        # Output with link
        echo "${indent}- [$clean](#$anchor)"
    done
}

TOC="$(generate_toc)"

if [ "$INSERT" = false ]; then
    echo "$TOC"
    exit 0
fi

if [ -z "$TOC" ]; then
    echo "Error: no ## or ### headings found in '$FILE' - nothing to insert" >&2
    exit 1
fi

# Rewrite in place: replace the body of an existing TOC section, or open one
# immediately before the first ## heading (i.e. after the H1 and its intro).
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

TOC="$TOC" awk '
    BEGIN { placed = 0; skipping = 0 }

    # Inside an existing TOC section: drop old entries until the next heading
    skipping && /^#/ { skipping = 0 }
    skipping { next }

    # An existing TOC heading - keep it, reprint entries, skip the stale ones
    !placed && tolower($0) ~ /^## (toc|table of contents)[ \t]*$/ {
        print $0 "\n\n" ENVIRON["TOC"] "\n"
        placed = 1; skipping = 1; next
    }

    # No TOC section yet - open one just before the first real section
    !placed && /^## / {
        print "## TOC\n\n" ENVIRON["TOC"] "\n"
        placed = 1
    }

    { print }
' "$FILE" > "$TMP"

mv "$TMP" "$FILE"
trap - EXIT

echo "toc.sh: TOC written to $FILE"
