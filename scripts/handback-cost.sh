#!/usr/bin/env bash
# scripts/handback-cost.sh — fill a handoff's handback cost fields from the
# totals Claude Code recorded for the session that ran the cycle.
#
# When a session stops, Claude Code appends a `cost-state` line to its
# transcript: tokens per model (subagents included) and the dollars it priced
# them at. Reading that line needs no message dedupe and no price table here.
# It is an undocumented format, so everything that doesn't look right is
# refused, never guessed: no record, messages after the last record (the
# session is live, or was resumed and hasn't stopped again), zero tokens.
#
# It measures a WHOLE session. Use it when the cycle had a session of its own,
# and run it after that session has ended: a session can't measure itself.
# See docs/cost-tracking.md "Measuring a cycle". `handback-sync` then carries
# the numbers into the spec.
#
# Usage: handback-cost.sh HANDOFF-NNN <session-id|transcript.jsonl> [--dry-run] [--force] [--json]
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

USAGE="just handback-cost HANDOFF-NNN <session-id|transcript.jsonl> [--dry-run] [--force] [--json]"

require_initialized

HANDOFF_ID=""; SESSION=""; DRY_RUN=0; FORCE=0
for a in "$@"; do
    case "$a" in
        --dry-run) DRY_RUN=1 ;;
        --force) FORCE=1 ;;
        --json) : ;;   # handled via has_json_flag
        -*) usage_error "$USAGE (unknown flag: $a)" ;;
        "") : ;;
        *)
            if [ -z "$HANDOFF_ID" ]; then HANDOFF_ID="$a"
            elif [ -z "$SESSION" ]; then SESSION="$a"
            else usage_error "$USAGE"; fi ;;
    esac
done
JSON_OUT=$(has_json_flag "$@")
[ -n "$SESSION" ] || usage_error "$USAGE"
printf '%s\n' "$HANDOFF_ID" | grep -qE '^HANDOFF-[0-9]+$' || usage_error "$USAGE (not a handoff id: $HANDOFF_ID)"

HANDOFF_FILE=$(find "${REPO_ROOT}/projects" -type f -path '*/handoffs/*' -name "${HANDOFF_ID}-*.md" 2>/dev/null | sort | sed -n 1p)
[ -n "$HANDOFF_FILE" ] || die "Handoff not found: ${HANDOFF_ID}"

# --- Find the transcript ------------------------------------------------------
if [ -f "$SESSION" ]; then
    TRANSCRIPT="$SESSION"
else
    case "$SESSION" in
        *[!A-Za-z0-9-]*) die "Transcript not found: ${SESSION}" ;;
    esac
    # A session in a git worktree has its own directory, so search them all.
    CLAUDE_PROJECTS="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects"
    TRANSCRIPT=$(find "$CLAUDE_PROJECTS" -mindepth 2 -maxdepth 2 -type f -name "${SESSION}.jsonl" 2>/dev/null | sort | sed -n 1p)
    [ -n "$TRANSCRIPT" ] || die "No transcript for session ${SESSION} under ${CLAUDE_PROJECTS}"
fi
SESSION_ID=$(basename "$TRANSCRIPT" .jsonl)

# --- Read the last cost-state record ------------------------------------------
# Prints: status tokens usd minutes unknown_cost model
# Records are cumulative across resumes, so the last one is the session's total.
# Quotes inside message text are escaped (\"), so the raw patterns below match
# JSON structure, not something a message said.
RECORD=$(LC_ALL=C awk '
    function num(s, key,   r) {
        if (!match(s, "\"" key "\":-?[0-9][0-9.eE+-]*")) return 0
        r = substr(s, RSTART, RLENGTH); sub(/^[^:]*:/, "", r)
        return r + 0
    }
    /^\{"type":"cost-state"/ { rec = $0; stale = 0; next }
    rec != "" && /"type":"assistant"/ && /"usage":\{/ { stale = 1 }
    END {
        if (rec == "") { print "none 0 0 0 0 -"; exit }
        if (stale)     { print "stale 0 0 0 0 -"; exit }
        usage = rec
        if (!sub(/^.*"modelUsage":\{/, "", usage)) { print "empty 0 0 0 0 -"; exit }
        tokens = 0; best = -1; model = "-"
        while (match(usage, /^,?"[^"]+":\{[^{}]*\}/)) {
            entry = substr(usage, RSTART, RLENGTH); usage = substr(usage, RSTART + RLENGTH)
            name = entry; sub(/^,?"/, "", name); sub(/".*$/, "", name); sub(/\[.*$/, "", name)
            tokens += num(entry, "inputTokens") + num(entry, "cacheCreationInputTokens") \
                    + num(entry, "cacheReadInputTokens") + num(entry, "outputTokens")
            # The model that did the cycle is the one most was spent on.
            cost = num(entry, "costUSD")
            if (cost > best) { best = cost; model = name }
        }
        if (tokens <= 0) { print "empty 0 0 0 0 -"; exit }
        # Active time (API + tools), not totalDuration, which counts idle hours.
        mins = (num(rec, "totalAPIDuration") + num(rec, "totalToolDuration")) / 60000
        mins = (mins < 1) ? 1 : int(mins + 0.5)
        printf "ok %.0f %.2f %d %d %s\n", tokens, num(rec, "totalCostUSD"), mins, \
            (rec ~ /"hasUnknownModelCost":true/), model
    }
' "$TRANSCRIPT")
read -r STATUS TOKENS USD MINUTES UNKNOWN_COST MODEL <<EOF
$RECORD
EOF

MANUAL="Measure it by hand instead: docs/cost-tracking.md \"Measuring a cycle\"."
case "$STATUS" in
    ok) : ;;
    none) die "Session ${SESSION_ID} has no cost-state record. Claude Code writes it when a session stops, so a live session has none, and a subagent's transcript never does. End the session and retry. ${MANUAL}" ;;
    stale) die "Session ${SESSION_ID} has messages after its last cost-state record, so that total is too low. The session is still live, or was resumed. End it and retry. ${MANUAL}" ;;
    *) die "Session ${SESSION_ID} has a cost-state record with no readable token counts; Claude Code may have changed the format. ${MANUAL}" ;;
esac
# `agent` is written as a bare YAML scalar.
case "$MODEL" in
    *[!A-Za-z0-9._/@:-]*) die "Unexpected model name in the cost-state record: ${MODEL}" ;;
esac
if [ "$UNKNOWN_COST" = 1 ]; then
    USD="null"
    warn "Claude Code had no price for a model in this session; estimated_usd is left null." >&2
fi

# --- Don't overwrite or double-count ------------------------------------------
is_set() { [ -n "$1" ] && [ "$1" != "null" ]; }

if is_set "$(get_handback_field "$HANDOFF_FILE" synced_at)"; then
    die "${HANDOFF_ID} is already synced into its spec; changing it now would not reach cost.sessions."
fi
CURRENT=$(get_handback_field "$HANDOFF_FILE" tokens_total)
if is_set "$CURRENT" && [ "$FORCE" = 0 ]; then
    die "${HANDOFF_ID} already reports tokens_total: ${CURRENT}. Pass --force to replace it."
fi
# One session total can only belong to one cycle. The session id is kept in
# `notes`, which is what makes a second use detectable.
while IFS= read -r other; do
    [ -n "$other" ] && [ "$other" != "$HANDOFF_FILE" ] || continue
    case "$(get_handback_field "$other" notes)" in
        *"$SESSION_ID"*) die "Session ${SESSION_ID} is already recorded on $(basename "$other" .md). One session covering two cycles can't be split by this command. ${MANUAL}" ;;
    esac
done < <(find "${REPO_ROOT}/projects" -type f -path '*/handoffs/*' -name 'HANDOFF-*.md' 2>/dev/null | sort)

NOTES=$(get_handback_field "$HANDOFF_FILE" notes)
if [ "$DRY_RUN" = 0 ]; then
    upsert_frontmatter_scalar "$HANDOFF_FILE" handback.agent "$MODEL"
    upsert_frontmatter_scalar "$HANDOFF_FILE" handback.basis cost-state
    upsert_frontmatter_scalar "$HANDOFF_FILE" handback.tokens_total "$TOKENS"
    upsert_frontmatter_scalar "$HANDOFF_FILE" handback.estimated_usd "$USD"
    upsert_frontmatter_scalar "$HANDOFF_FILE" handback.duration_minutes "$MINUTES"
    if is_set "$NOTES"; then
        case "$NOTES" in
            *"$SESSION_ID"*) : ;;
            *) warn "notes is already filled, so the session id was not recorded; a second use of this session won't be caught." >&2 ;;
        esac
    else
        upsert_frontmatter_scalar "$HANDOFF_FILE" handback.notes "\"Claude Code session ${SESSION_ID}\""
    fi
fi

if [ "$JSON_OUT" = 1 ]; then
    json_emit handback-cost "$(json_obj \
        "handoff.id" "$(json_qs "$HANDOFF_ID")" \
        "session.id" "$(json_qs "$SESSION_ID")" \
        dry_run "$([ "$DRY_RUN" = 1 ] && echo true || echo false)" \
        agent "$(json_qs "$MODEL")" \
        basis "$(json_qs cost-state)" \
        "cost.tokens_total" "$TOKENS" \
        "cost.estimated_usd" "$USD" \
        duration_minutes "$MINUTES")"
    exit 0
fi

prefix=""
[ "$DRY_RUN" = 1 ] && prefix="[dry-run] "
success "${prefix}${HANDOFF_ID}: ${MODEL}, ${TOKENS} tokens, USD ${USD}, ${MINUTES} active min (basis: cost-state)"
SPEC_ID=$(awk '/^---$/{f=!f; next} f && /^[[:space:]]+spec_id:/{print $2; exit}' "$HANDOFF_FILE")
echo "  ${DIM}Next: just handback-sync ${SPEC_ID} (once handback.status is set)${RESET}"
