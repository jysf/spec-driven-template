#!/usr/bin/env bash
# scripts/new-project.sh — scaffold a project: its folders and a brief.
# Usage: new-project.sh "short title" [VALUE-NNN]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

require_initialized

TITLE="${1:-}"; VALUE="${2:-}"
[ -n "$TITLE" ] || usage_error "just new-project \"title\" [VALUE-NNN]"
if [ -n "$VALUE" ]; then
    case "$VALUE" in VALUE-[0-9]*) : ;; *) usage_error "just new-project \"title\" [VALUE-NNN]" ;; esac
    [ -n "$(find_value "$VALUE")" ] || die "Value case not found: ${VALUE}"
fi
TEMPLATE="${REPO_ROOT}/projects/_templates/project-brief.md"
[ -f "$TEMPLATE" ] || die "Template not found: ${TEMPLATE}. Did init run correctly?"

ID=$(next_project_id)
DIR="${REPO_ROOT}/projects/${ID}-$(slugify "$TITLE")"
mkdir -p "$DIR/stages" "$DIR/specs/done"
[ "$(get_variant)" = claude-only ] || mkdir -p "$DIR/handoffs"

# The frontmatter's own `created_at: YYYY-MM-DD`, not the format hints in comments.
sed -e "s|PROJ-XXX|${ID}|g" \
    -e "s|__REPO_ID__|$(sed_escape_replacement "$(get_repo_id)")|g" \
    -e "s|^created_at: YYYY-MM-DD|created_at: $(today)|" \
    -e "s|<Short Title — the wave of work>|$(sed_escape_replacement "$TITLE")|g" \
    -e "s|^value_case: null|value_case: ${VALUE:-null}|" "$TEMPLATE" > "$DIR/brief.md"

success "Created ${DIR#"$REPO_ROOT"/}/brief.md"
echo "Next:"
echo "  1. Fill in the brief (Prompt 1b in FIRST_SESSION_PROMPTS.md) and set project.status: active"
echo "  2. just new-stage \"first stage\" ${ID}"
