#!/usr/bin/env bash
# scripts/value.sh — value cases (template DEC-017), and approvals of specs
# (template DEC-019): the writes behind
# `just new-value`, `approve`, `measure`, `add-cost` and `decide`.
# Reading is `just dash value` (value-view.sh).
#
# Exit status: 0 done · 1 refused · 2 usage error.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

require_initialized

CMD="${1:-}"; shift || true

# Sets FILE and STATUS for the value case in $1, or stops.
load() {
    case "${1:-}" in VALUE-[0-9]*) : ;; *) usage_error "$USAGE" ;; esac
    FILE=$(find_value "$1")
    [ -n "$FILE" ] || die "Value case not found: $1"
    STATUS=$(_get_fm_block_scalar "$FILE" value status)
}
field() { _get_fm_block_scalar "$FILE" "$1" "$2"; }
# update_frontmatter_scalar hands its value to awk -v, which eats backslashes.
set_text() { local q; q=$(yaml_dq "$3"); upsert_frontmatter_scalar "$FILE" "$1.$2" "${q//\\/\\\\}"; }
who() { local n="${1:-}"; [ -n "$n" ] || n=$(git config user.name 2>/dev/null || true)
    [ -n "$n" ] || die "Who is deciding? Pass a name, or set git's user.name."
    printf '%s' "$n"; }
when() {
    [ -n "${1:-}" ] || { today; return; }
    is_date "$1" || usage_error "dates are YYYY-MM-DD, got '$1'"
    printf '%s' "$1"
}

case "$CMD" in
new)
    TITLE="${1:-}"; HYP="${2:-}"
    [ -n "$TITLE" ] || usage_error "just new-value \"title\" [\"hypothesis\"]"
    TEMPLATE="${REPO_ROOT}/projects/_templates/value.md"
    [ -f "$TEMPLATE" ] || die "Template not found: ${TEMPLATE}"
    mkdir -p "${REPO_ROOT}/value"
    ID=$(next_id VALUE)
    FILE="${REPO_ROOT}/value/${ID}-$(slugify "$TITLE").md"
    hyp=null; [ -z "$HYP" ] || hyp=$(yaml_dq "$HYP")
    sed -e "s|VALUE-XXX|${ID}|g" \
        -e "s|__TITLE__|$(sed_escape_replacement "$TITLE")|g" \
        -e "s|__HYPOTHESIS__|$(sed_escape_replacement "$hyp")|g" \
        -e "s|__REPO_ID__|$(sed_escape_replacement "$(get_repo_id)")|g" \
        -e "s|__TODAY__|$(today)|g" "$TEMPLATE" > "$FILE"
    success "Created ${FILE#"$REPO_ROOT"/}"
    echo "Next: fill in the metric, budget and kill criteria, then: just approve ${ID}"
    ;;

approve)
    USAGE="just approve VALUE-NNN|SPEC-NNN [\"name\"]"
    # A spec's approval (template DEC-019) is the same act on another file.
    case "${1:-}" in SPEC-[0-9]*)
        FILE=$(find_spec "$1")
        [ -n "$FILE" ] || die "Spec not found: $1"
        ! is_set "$(field approval by)" || die "$1 is already approved by $(field approval by). If it changed, set approval.by back to null and approve it again."
        gaps=$(spec_gaps "$FILE")
        [ -z "$gaps" ] || die "$1 can't be approved yet. Still empty or template text: ${gaps}"
        by=$(who "${2:-}")
        set_text approval by "$by"
        upsert_frontmatter_scalar "$FILE" approval.at "$(today)"
        [ "$(field approval by)" = "$by" ] || die "$1 has no approval: block to fill in (it predates v0.6.67). Add 'approval:' to its front matter."
        success "Approved $1 (by ${by})"
        echo "It counts once it is merged to main."
        exit 0 ;;
    esac
    load "${1:-}"
    [ "$STATUS" = draft ] || die "$1 is '${STATUS}', not a draft. An approval is not re-stamped; set value.status back to draft if the case has changed."
    gaps=$(value_gaps "$FILE")
    [ -z "$gaps" ] || die "$1 can't be approved yet: nobody could say later whether it worked. Fill in: ${gaps}"
    by=$(who "${2:-}")
    set_text approval by "$by"
    upsert_frontmatter_scalar "$FILE" approval.at "$(today)"
    update_frontmatter_scalar "$FILE" value.status approved
    success "Approved $1 (by ${by})"
    echo "It counts once it is merged to main. Link the work to it: value_case: $1 in the project brief."
    ;;

measure)
    USAGE="just measure VALUE-NNN <number> [\"source\"] [YYYY-MM-DD]"
    load "${1:-}"
    is_number "${2:-}" || usage_error "$USAGE"
    case "$STATUS" in
        approved|measuring) : ;;
        draft) die "$1 is a draft. Approve it first, so the target is fixed before the number is known." ;;
        *) die "$1 is '${STATUS}'; its decision is made." ;;
    esac
    src="${3:-}"; [ -n "$src" ] || src=$(field metric source)
    at=$(when "${4:-}")
    append_fm_list_item "$FILE" measurements "{ at: ${at}, value: $2, source: $(yaml_dq "$src") }" \
        || die "No 'measurements:' list in ${FILE}"
    update_frontmatter_scalar "$FILE" value.status measuring
    success "Recorded $(field metric name) = $2 on ${at} (target $(field metric target))"
    ;;

add-cost)
    USAGE="just add-cost VALUE-NNN ci|infra|subscription|service|time|other <dollars|minutes m> [\"note\"] [YYYY-MM-DD]"
    load "${1:-}"
    KIND="${2:-}"; AMT="${3:-}"
    case " ci infra subscription service time other " in *" ${KIND:-?} "*) : ;; *) usage_error "$USAGE" ;; esac
    case "$AMT" in
        *m) is_number "${AMT%m}" || usage_error "$USAGE"; part="minutes: ${AMT%m}" ;;
        *)  is_number "$AMT" || usage_error "$USAGE"
            [ "$KIND" != time ] || usage_error "time is recorded in minutes, e.g. just add-cost $1 time 90m"
            part="usd: ${AMT}" ;;
    esac
    case "$AMT" in -*) usage_error "a cost can't be negative" ;; esac
    [ "$STATUS" != closed ] || warn "$1 is closed; recording a late cost."
    at=$(when "${5:-}")
    append_fm_list_item "$FILE" other_costs "{ at: ${at}, kind: ${KIND}, ${part}, note: $(yaml_dq "${4:-}") }" \
        || die "No 'other_costs:' list in ${FILE}"
    success "Recorded ${KIND} cost on $1: ${part}"
    spend=$(value_spend "$FILE"); cap=$(field budget cap_usd)
    if is_number "$cap" && is_number "${spend% *}" \
        && awk -v s="${spend% *}" -v c="$cap" 'BEGIN { exit !(s > c) }'; then
        warn "$1 is over its budget: \$${spend% *} spent of \$${cap}."
    fi
    ;;

decide)
    USAGE="just decide VALUE-NNN double-down|iterate|kill \"why\""
    load "${1:-}"
    OUT="${2:-}"; WHY="${3:-}"
    case " double-down iterate kill " in *" ${OUT:-?} "*) : ;; *) usage_error "$USAGE" ;; esac
    [ -n "$WHY" ] || usage_error "$USAGE"
    case "$STATUS" in
        draft) die "$1 was never approved, so there is no bet to decide." ;;
        closed) die "$1 is already decided: $(field decision outcome)." ;;
    esac
    # Killing unmeasured work is fine (a kill criterion, or no money left).
    # Doubling down on it is the failure this lane exists to prevent.
    if [ "$OUT" = double-down ] && [ "$(fm_list_count "$FILE" measurements)" -eq 0 ]; then
        die "$1 has no measurement, so there is nothing to double down on. Record one: just measure $1 <number>"
    fi
    by=$(who "")
    upsert_frontmatter_scalar "$FILE" decision.outcome "$OUT"
    set_text decision by "$by"
    upsert_frontmatter_scalar "$FILE" decision.at "$(today)"
    set_text decision why "$WHY"
    update_frontmatter_scalar "$FILE" value.status closed
    success "Decided $1: ${OUT} (by ${by})"
    [ "$OUT" = kill ] || echo "Next round gets its own case and budget: just new-value \"…\""
    ;;

*) usage_error "value.sh new|approve|measure|add-cost|decide …" ;;
esac
