#!/usr/bin/env bash
# scripts/cost-audit.sh — the mechanical backstop for the Cost Tracking
# Discipline (AGENTS.md §4). Fails if any SHIPPED spec is missing real
# build/verify cost data (a positive `tokens_total` on those cycles), in any
# project.
#
# Why this exists: documentation alone tells agents to record cost, and
# documentation alone is skippable — cost tracking silently goes empty
# (all-null numerics) the moment a prompt says "leave it null". A check
# makes it stick. Same pattern as wiring a license policy into CI: a
# discipline made mechanical with a `just` check + a CI job.
#
# Scope: only build/verify cycles are required (those run as metered
# subagents whose token count is in the Agent result). design/ship are
# orchestrator main-loop cycles and may legitimately be null.
#
# Grandfathered pre-process specs are skipped — see
# COST_AUDIT_GRANDFATHERED in scripts/_lib.sh (empty in a fresh template
# instance; populate it only if you adopt the gate after shipping specs
# without it).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

require_initialized
JSON_OUT=$(has_json_flag "$@")

# template DEC-005: with no token meter on this platform, tokens_total can't exist, so
# the gate would block on an impossible number. Honor the configured metering
# source — `none` disables the gate (cost is still captured where possible).
METERING=$(get_metering_source)
if [ "$METERING" = none ]; then
    if [ "$JSON_OUT" = 1 ]; then
        json_emit cost-audit "$(json_obj gate "$(json_qs "disabled")" metering_source "$(json_qs "none")" offenders 0 ok true violations "[]")"
        exit 0
    fi
    info "cost-audit: metering_source=none — this platform exposes no token count, so the cost gate is disabled (template DEC-005). Capture cost where you can; see docs/cost-tracking.md."
    exit 0
fi

# A fresh scaffold has no project, so nothing has shipped: pass. (This runs in
# the instance's CI, which would otherwise fail on the first push.)
if ! has_projects; then
    if [ "$JSON_OUT" = 1 ]; then
        json_emit cost-audit "$(json_obj gate "$(json_qs "enforced")" metering_source "$(json_qs "$METERING")" offenders 0 ok true violations "[]" implausible "[]")"
        exit 0
    fi
    success "cost-audit: no projects yet — nothing shipped, nothing to audit."
    exit 0
fi
# Every project, not just the active one: a spec shipped without cost in another
# project used to leave this gate (and CI) green.
offenders=0
n_projects=0
warnings=()
off_names=(); off_missing=(); off_projects=()

# audit FILE PROJECT CYCLES... — record a shipped artifact that lacks real cost.
# "shipped" = archived under done/, or front-matter cycle == ship.
audit() {
    local f="$1" proj="$2" name missing imp; shift 2
    case "$f" in *-timeline.md) return 0 ;; esac
    name=$(basename "$f" .md)
    case "$f" in
        */done/*) : ;;
        *) [ "$(get_spec_cycle "$f")" = "ship" ] || return 0 ;;
    esac
    if is_grandfathered_cost "$name"; then return 0; fi
    missing=$(spec_missing_cost_cycles "$f" "$@")
    if [ -n "$missing" ]; then
        off_names+=("$name"); off_missing+=("$missing"); off_projects+=("$proj")
        [ "$JSON_OUT" = 1 ] || printf "  %-9s %-58s missing cost on: %s\n" "$proj" "$name" "$missing"
        offenders=$((offenders + 1))
    fi
    imp=$(spec_implausible_cost_cycles "$f" "$@")
    [ -z "$imp" ] || warnings+=("${name}: ${imp}")
}

while IFS= read -r project_dir; do
    n_projects=$((n_projects + 1))
    proj=$(basename "$project_dir" | awk -F- '{ print $1 "-" $2 }')
    while IFS= read -r f; do
        [ -z "$f" ] || audit "$f" "$proj" build verify
    done < <(find_all_specs "$project_dir")
    # Patches (template DEC-003) are gated the same way, but their metered
    # cycles are `patch verify` (a patch has no separate build cycle).
    while IFS= read -r f; do
        [ -z "$f" ] || audit "$f" "$proj" patch verify
    done < <(find_all_patches "$project_dir")
done < <(find "${REPO_ROOT}/projects" -maxdepth 1 -type d -name 'PROJ-*' | sort)

# Machine-readable findings (template DEC-001 §2) — which artifact is missing which
# metered cycle, so an agent can fix it rather than screen-scrape.
if [ "$JSON_OUT" = 1 ]; then
    items=()
    i=0
    while [ "$i" -lt "${#off_names[@]}" ]; do
        parts=(); for c in ${off_missing[$i]}; do parts+=("$(json_qs "$c")"); done
        [ "${#parts[@]}" -gt 0 ] && marr=$(json_arr "${parts[@]}") || marr="[]"
        items+=("$(json_obj artifact "$(json_qs "${off_names[$i]}")" project "$(json_qs "${off_projects[$i]}")" missing_cost "$marr")")
        i=$((i + 1))
    done
    [ "${#items[@]}" -gt 0 ] && arr=$(json_arr "${items[@]}") || arr="[]"
    witems=()
    for w in ${warnings[@]+"${warnings[@]}"}; do witems+=("$(json_qs "$w")"); done
    [ "${#witems[@]}" -gt 0 ] && warr=$(json_arr "${witems[@]}") || warr="[]"
    json_emit cost-audit "$(json_obj \
        gate "$(json_qs "enforced")" metering_source "$(json_qs "$METERING")" \
        offenders "$offenders" ok "$([ "$offenders" -eq 0 ] && echo true || echo false)" \
        violations "$arr" implausible "$warr")"
    [ "$offenders" -gt 0 ] && exit 1
    exit 0
fi

# Advisory (does NOT fail the gate): implausibly-low metered cost is a strong
# hint that sub-agent metering was truncated (e.g. a session-limit deflated
# subagent_tokens) — the number passes the non-null gate but silently
# undercounts. Surface it so cost/value rollups aren't quietly wrong (#5).
if [ "${#warnings[@]}" -gt 0 ]; then
    echo ""
    warn "cost-audit: implausibly-low metered cost (< ${COST_IMPLAUSIBLE_FLOOR} tokens) — sub-agent metering may have been truncated; verify these numbers:"
    for w in ${warnings[@]+"${warnings[@]}"}; do
        echo "    ${w}"
    done
fi

if [ "$offenders" -gt 0 ]; then
    echo ""
    die "cost-audit: ${offenders} shipped spec(s)/patch(es) missing metered-cycle cost. Record tokens_total per AGENTS.md §4 / docs/cost-tracking.md."
fi
success "cost-audit: all shipped specs and patches in ${n_projects} project(s) have their metered-cycle cost recorded."
