#!/usr/bin/env bash
# scripts/gate.sh — the factory gates (template DEC-019).
#
#   just gate build SPEC-NNN [--budget USD]   may this spec be built?
#   just gate ship  SPEC-NNN                  may this work be merged?
#
# `advance-cycle` stays advisory ("cycles are tags, not gates"). This is the
# separate, opt-in check a runner or CI calls. It only reads.
#
# What an approver agreed to is read from the APPROVED REF (origin/main, or main
# without a remote; --ref overrides), never from the working tree. Anything a
# build agent can write, it can also forge; it can't write to main.
#
# Opt in with `spec.factory.enabled: true` in .repo-context.yaml. Off means exit
# 2, not 0: a gate that checked nothing must not look like one that passed.
#
# Exit status: 0 open · 1 refused · 2 usage error, or the gates are off.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

require_initialized
USAGE="just gate build|ship SPEC-NNN [--budget USD] [--ref REF] [--json]"

GATE=""; SPEC_ID=""; REF=""; BUDGET=0; JSON_OUT=0
while [ $# -gt 0 ]; do
    case "$1" in
        --json) JSON_OUT=1; shift ;;
        --ref) [ $# -ge 2 ] || usage_error "$USAGE"; REF="$2"; shift 2 ;;
        --budget) [ $# -ge 2 ] || usage_error "$USAGE"; BUDGET="$2"; shift 2 ;;
        build|ship) [ -z "$GATE" ] || usage_error "$USAGE"; GATE="$1"; shift ;;
        SPEC-[0-9]*) SPEC_ID="$1"; shift ;;
        "") shift ;;
        *) usage_error "$USAGE" ;;
    esac
done
[ -n "$GATE" ] && [ -n "$SPEC_ID" ] || usage_error "$USAGE"
case "$BUDGET" in -*) usage_error "--budget can't be negative" ;; esac
is_number "$BUDGET" || usage_error "$USAGE"

git -C "$REPO_ROOT" rev-parse -q --verify HEAD >/dev/null 2>&1 || die "The gates read approvals from git, and this is not a git repo with a commit."
if [ -z "$REF" ]; then
    REF=origin/main
    git -C "$REPO_ROOT" rev-parse -q --verify "$REF^{commit}" >/dev/null 2>&1 || REF=main
fi
git -C "$REPO_ROOT" rev-parse -q --verify "$REF^{commit}" >/dev/null 2>&1 || die "No such ref: ${REF}"

# The records as they stand on the approved ref, unpacked so the same readers
# work on both copies.
APPROVED=$(mktemp -d 2>/dev/null || mktemp -d -t sdt-gate)
trap 'rm -rf "$APPROVED"' EXIT
paths=()
for p in projects value .repo-context.yaml; do
    git -C "$REPO_ROOT" cat-file -e "${REF}:${p}" 2>/dev/null && paths+=("$p")
done
[ "${#paths[@]}" -eq 0 ] || git -C "$REPO_ROOT" archive "$REF" -- "${paths[@]}" | tar -x -C "$APPROVED"

# Either copy switches the gates on, so a branch can't switch them off.
if [ "$(get_factory_enabled)" != true ] && [ "$(REPO_ROOT="$APPROVED" get_factory_enabled)" != true ]; then
    echo "${YELLOW}The factory gates are off in this repo, so nothing was checked.${RESET}" >&2
    echo "Turn them on with spec.factory.enabled: true in .repo-context.yaml." >&2
    exit 2
fi

names=(); oks=(); notes=()
refused=0
# check NAME PROBLEM [NOTE]: an empty PROBLEM passes.
check() {
    names+=("$1")
    if [ -n "$2" ]; then oks+=(false); notes+=("$2"); refused=$((refused + 1))
    else oks+=(true); notes+=("${3:-}"); fi
}
finish() {
    local i=0 items=()
    if [ "$JSON_OUT" = 1 ]; then
        while [ "$i" -lt "${#names[@]}" ]; do
            items+=("$(json_obj check "$(json_qs "${names[$i]}")" ok "${oks[$i]}" detail "$(json_qs "${notes[$i]}")")")
            i=$((i + 1))
        done
        json_emit gate "$(json_obj gate "$(json_qs "$GATE")" "task.id" "$(json_qs "$SPEC_ID")" \
            approved_ref "$(json_qs "$REF")" open "$([ "$refused" -eq 0 ] && echo true || echo false)" \
            checks "$(json_arr "${items[@]}")")"
        [ "$refused" -eq 0 ] || exit 1
        exit 0
    fi
    while [ "$i" -lt "${#names[@]}" ]; do
        if [ "${oks[$i]}" = true ]; then
            printf "  ${GREEN}✓${RESET} %s%s\n" "${names[$i]}" "${notes[$i]:+  ${DIM}(${notes[$i]})${RESET}}"
        else
            printf "  ${RED}✗${RESET} %s: %s\n" "${names[$i]}" "${notes[$i]}"
        fi
        i=$((i + 1))
    done
    [ "$refused" -eq 0 ] || die "gate ${GATE}: ${SPEC_ID} is refused (${refused} problem(s); approvals read from ${REF})."
    success "gate ${GATE}: ${SPEC_ID} may proceed (approvals read from ${REF})."
    exit 0
}

# --- Both gates: what was approved, and that it is still what is being judged ---
HERE=$(find_spec_any "$SPEC_ID")
[ -n "$HERE" ] || die "Spec not found: ${SPEC_ID}"
THERE=$(REPO_ROOT="$APPROVED" find_spec_any "$SPEC_ID")
if [ -z "$THERE" ]; then
    check "spec approved" "${SPEC_ID} is not on ${REF}. Merge its design pull request first."
    finish
fi
by=$(_get_fm_block_scalar "$THERE" approval by); at=$(_get_fm_block_scalar "$THERE" approval at)
if is_set "$by" && is_set "$at"; then check "spec approved" "" "${by}, ${at}"
else check "spec approved" "no approval on ${REF}. Run just approve ${SPEC_ID} in its design pull request and merge it."; fi

gaps=$(REPO_ROOT="$APPROVED" spec_gaps "$THERE")
check "spec filled in" "${gaps:+still empty or template text: ${gaps}}"

changed=""
for s in "Goal" "Acceptance Criteria" "Failing Tests"; do
    a=$(md_section "$THERE" "$s" | sed 's/^- \[[xX]\]/- [ ]/')
    b=$(md_section "$HERE" "$s" | sed 's/^- \[[xX]\]/- [ ]/')
    [ "$a" = "$b" ] || changed="${changed}, ${s}"
done
for k in "approval by" "approval at" "holdout ref" "holdout count"; do
    # shellcheck disable=SC2086  # "block key" is meant to split
    [ "$(_get_fm_block_scalar "$THERE" $k)" = "$(_get_fm_block_scalar "$HERE" $k)" ] || changed="${changed}, ${k}"
done
[ "$(fm_string_list "$THERE" acceptance_tests)" = "$(fm_string_list "$HERE" acceptance_tests)" ] || changed="${changed}, acceptance_tests"
check "spec unchanged since approval" "${changed:+changed here: ${changed#, }. Get the change approved on ${REF} first.}"

bad=""; n=0
while IFS= read -r t; do
    [ -n "$t" ] || continue
    n=$((n + 1))
    case "$t" in /*|*..*) bad="${bad}; ${t} is not a path in this repo"; continue ;; esac
    if [ "$(git -C "$REPO_ROOT" cat-file -t "${REF}:${t}" 2>/dev/null)" != blob ]; then
        bad="${bad}; ${t} is not a file on ${REF}, so the builder would be writing its own test"
    elif ! git -C "$REPO_ROOT" diff --quiet "$REF" -- "$t"; then
        bad="${bad}; ${t} differs from ${REF} (edited here, or main has moved: update the branch)"
    fi
done < <(fm_string_list "$THERE" acceptance_tests)
check "acceptance tests untouched" "${bad#; }" "${n} file(s)"

PROJ_DIR=$(spec_project_dir "$THERE"); PROJ_HERE=$(spec_project_dir "$HERE")
case_id=$(get_fm_scalar "$PROJ_DIR/brief.md" value_case)
case_there=""; [ -z "$case_id" ] || case_there=$(REPO_ROOT="$APPROVED" find_value "$case_id")
if [ -z "$case_id" ]; then
    check "value case approved" "the project brief on ${REF} names no value_case."
elif [ -z "$case_there" ]; then
    check "value case approved" "${case_id} is not on ${REF}."
else
    vs=$(_get_fm_block_scalar "$case_there" value status)
    vgaps=$(value_gaps "$case_there"); why=""
    case "$vs" in approved|measuring) : ;; *) why="${case_id} is '${vs}' on ${REF}." ;; esac
    is_set "$(_get_fm_block_scalar "$case_there" approval by)" || why="${case_id} has no approval on ${REF}."
    [ -z "$vgaps" ] || why="${case_id} is missing: ${vgaps}"
    check "value case approved" "$why" "$case_id"
fi

# --- build: ready to start, and affordable -----------------------------------
if [ "$GATE" = build ]; then
    cyc=$(get_spec_cycle "$HERE"); why=""
    case "$cyc" in design|build) : ;; *) why="cycle is '${cyc}'; a build starts from design or build." ;; esac
    [ "$(get_task_scalar "$HERE" blocked)" != true ] || why="the spec is marked blocked."
    while IFS= read -r d; do
        [ -n "$d" ] || continue
        spec_is_shipped "$d" "$PROJ_DIR" || why="${why:+${why} }depends on ${d}, which hasn't shipped on ${REF}."
    done < <(get_spec_depends_on "$THERE")
    check "ready to build" "$why"

    if [ -n "$case_there" ]; then
        # The cap is the approved one. Spend is read here, where it is newest.
        cap=$(_get_fm_block_scalar "$case_there" budget cap_usd)
        case_here=$(find_value "$case_id"); [ -n "$case_here" ] || case_here="$case_there"
        usd=$(value_spend "$case_here"); usd="${usd%% *}"
        why=""; note=""
        if is_number "$cap"; then
            known="$usd"; is_number "$known" || known=0
            note="\$${known} recorded + \$${BUDGET} for this run, of \$${cap}"
            awk -v s="$known" -v b="$BUDGET" -v c="$cap" 'BEGIN { exit !(s + b <= c && s < c) }' \
                || why="${note}. Raise the cap on ${REF}, or stop."
        else
            why="no budget cap on ${REF}."
        fi
        check "within budget" "$why" "$note"
    fi
    finish
fi

# --- ship: verified by someone else, on this exact code, with cost recorded ---
cyc=$(get_spec_cycle "$HERE")
case "$cyc" in verify|ship) why="" ;; *) why="cycle is '${cyc}'; it hasn't been through verify." ;; esac
check "reached verify" "$why"

build_h=""; verify_h=""; no_outcome=""
while IFS= read -r h; do
    [ -n "$h" ] || continue
    [ "$(_get_fm_block_scalar "$h" task spec_id)" = "$SPEC_ID" ] || continue
    is_set "$(get_handback_field "$h" status)" || { [ "$(get_handoff_field "$h" status)" = rejected ] || continue; }
    hid=$(get_handoff_field "$h" id)
    is_set "$(get_run_field "$h" outcome)" || no_outcome="${no_outcome} ${hid}"
    # Sorted by id, so the last one of each kind is the latest.
    case "$(get_handoff_field "$h" cycle)" in build) build_h="$h" ;; verify) verify_h="$h" ;; esac
done < <(find "$PROJ_HERE/handoffs" -type f -name 'HANDOFF-*.md' 2>/dev/null | sort)

why=""; note=""
if [ -z "$verify_h" ]; then
    why="no verify handoff has been handed back."
else
    vid=$(get_handoff_field "$verify_h" id); note="$vid"
    v=$(get_handback_field "$verify_h" verdict)
    vv=$(get_spec_verify_verdict "$HERE")
    if [ "$v" != approved ]; then why="the latest verify (${vid}) says '${v}'."
    elif [ -n "$build_h" ] && [ "$(get_handoff_field "$build_h" id)" \> "$vid" ]; then
        why="$(get_handoff_field "$build_h" id) built again after ${vid} verified it."
    elif [ "$cyc" = ship ] && [ "$vv" != approved ]; then why="task.verify_verdict is '${vv:-null}'."; fi
fi
check "verify approved it" "$why" "$note"

why=""
if [ -z "$build_h" ]; then why="no build handoff has been handed back."
elif [ -n "$verify_h" ]; then
    a=$(get_run_field "$build_h" session_id); b=$(get_run_field "$verify_h" session_id)
    if ! is_set "$a" || ! is_set "$b"; then why="run.session_id is missing on a handoff, so nobody can tell who verified whose work."
    elif [ "$a" = "$b" ]; then why="the session that built it also verified it."; fi
fi
check "verified by another session" "$why"

if [ -n "$verify_h" ]; then
    sha=$(get_run_field "$verify_h" head_sha); why=""
    if ! is_set "$sha"; then why="run.head_sha is missing on $(get_handoff_field "$verify_h" id): which commit was verified?"
    elif ! git -C "$REPO_ROOT" rev-parse -q --verify "${sha}^{commit}" >/dev/null 2>&1; then
        why="the verified commit ${sha} isn't in this clone (fetch the full history)."
    else
        # Everything but the records. Untracked files count: they are code nobody saw.
        late=$( { git -C "$REPO_ROOT" diff --name-only "$sha" -- . ':(exclude)projects' ':(exclude)value' ':(exclude)spikes' ':(exclude)decisions' ':(exclude)guidance' ':(exclude)reports'
                  git -C "$REPO_ROOT" ls-files --others --exclude-standard -- . ':(exclude)projects' ':(exclude)value' ':(exclude)spikes' ':(exclude)decisions' ':(exclude)guidance' ':(exclude)reports'
                } | sort -u | tr '\n' ' ')
        [ -z "$late" ] || why="changed since it was verified: ${late% }"
    fi
    check "code unchanged since verify" "$why"

    count=$(_get_fm_block_scalar "$THERE" holdout count)
    if is_number "$count" && [ "$count" != 0 ]; then
        sat=$(get_run_field "$verify_h" satisfaction); why=""
        printf '%s\n' "$sat" | awk '/^(0(\.[0-9]+)?|1(\.0+)?)$/ { ok = 1 } END { exit !ok }' \
            || why="${count} holdout scenario(s), but run.satisfaction isn't a score from 0 to 1."
        check "holdouts scored" "$why" "satisfaction ${sat} over ${count} scenario(s); you judge if that is enough"
    fi
fi

check "every run has an outcome" "${no_outcome:+run.outcome is missing on${no_outcome}. Blocked runs cost money too.}"
missing=""
[ "$(get_metering_source)" = none ] || missing=$(spec_missing_cost_cycles "$HERE")
check "cost recorded" "${missing:+no tokens_total for: ${missing}. Run just handback-sync ${SPEC_ID}.}"
finish
