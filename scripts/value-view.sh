#!/usr/bin/env bash
# scripts/value-view.sh — the `just dash value` lens (template DEC-017): each
# value case's metric against its target, spend against its cap, and decision.
# Spend is added up from the linked projects and spikes every time; the case
# stores no total. Read-only. --json for the typed surface.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

require_initialized
JSON_OUT=$(has_json_flag "$@")

num_or_null() { if is_number "$1"; then printf '%s' "$1"; else printf 'null'; fi; }
qs_or_null() { if is_set "$1"; then json_qs "$1"; else printf 'null'; fi; }

items=(); n=0
[ "$JSON_OUT" = 1 ] || printf "${BOLD}Value cases${RESET}\n"
while IFS= read -r f; do
    [ -n "$f" ] || continue
    n=$((n + 1))
    id=$(_get_fm_block_scalar "$f" value id)
    st=$(_get_fm_block_scalar "$f" value status)
    title=$(awk '/^# /{ sub(/^# (VALUE-[0-9]+: )?/, ""); print; exit }' "$f")
    metric=$(_get_fm_block_scalar "$f" metric name)
    unit=$(_get_fm_block_scalar "$f" metric unit)
    base=$(_get_fm_block_scalar "$f" metric baseline)
    target=$(_get_fm_block_scalar "$f" metric target)
    dir=$(_get_fm_block_scalar "$f" metric direction)
    by=$(_get_fm_block_scalar "$f" metric decide_by)
    cap=$(_get_fm_block_scalar "$f" budget cap_usd)
    out=$(_get_fm_block_scalar "$f" decision outcome)
    spend=$(value_spend "$f"); usd="${spend% *}"; mins="${spend#* }"
    # The latest measurement by date, not by position.
    latest=$(fm_list_lines "$f" measurements | awk '
        { gsub(/"([^"\\]|\\.)*"/, "") }
        /at:/ && match($0, /at:[[:space:]]*[0-9-]+/) { at = substr($0, RSTART, RLENGTH); sub(/at:[[:space:]]*/, "", at) }
        match($0, /value:[[:space:]]*-?[0-9]+(\.[0-9]+)?/) {
            v = substr($0, RSTART, RLENGTH); sub(/value:[[:space:]]*/, "", v)
            if (at >= best) { best = at; val = v } }
        END { print val }')
    hit=null
    if is_number "$latest" && is_number "$target"; then
        hit=$(awk -v v="$latest" -v t="$target" -v d="$dir" \
            'BEGIN { print ((d == "down" ? v <= t : v >= t) ? "true" : "false") }')
    fi
    over=false
    if is_number "$usd" && is_number "$cap"; then
        over=$(awk -v s="$usd" -v c="$cap" 'BEGIN { print (s > c ? "true" : "false") }')
    fi
    overdue=false
    if [ "$st" != closed ] && is_date "$by" && [ "$(today)" \> "$by" ]; then overdue=true; fi
    projs=(); names=""
    while IFS= read -r d; do
        [ -n "$d" ] || continue
        p=$(basename "$d" | awk -F- '{ print $1 "-" $2 }')
        projs+=("$(json_qs "$p")"); names="${names} ${p}"
    done < <(value_projects "$id")

    if [ "$JSON_OUT" = 1 ]; then
        [ "${#projs[@]}" -gt 0 ] && parr=$(json_arr "${projs[@]}") || parr="[]"
        items+=("$(json_obj \
            "value.id" "$(json_qs "$id")" title "$(json_qs "$title")" "value.status" "$(json_qs "$st")" \
            "metric.name" "$(qs_or_null "$metric")" "metric.unit" "$(qs_or_null "$unit")" \
            "metric.baseline" "$(num_or_null "$base")" "metric.target" "$(num_or_null "$target")" \
            "metric.latest" "$(num_or_null "$latest")" target_met "$hit" \
            "metric.decide_by" "$(qs_or_null "$by")" overdue "$overdue" \
            "budget.cap_usd" "$(num_or_null "$cap")" spent_usd "$(num_or_null "$usd")" \
            spent_minutes "$(num_or_null "$mins")" over_budget "$over" \
            "decision.outcome" "$(qs_or_null "$out")" projects "$parr")")
        continue
    fi
    if is_set "$out"; then st="${st}: ${out}"; fi
    printf "  ${BOLD}%s${RESET} [%s] %s\n" "$id" "$st" "$title"
    is_set "$metric" || metric="(no metric yet)"
    show() { if is_set "$1"; then printf '%s' "$1"; else printf '—'; fi; }
    note=""; [ "$hit" = true ] && note="  ${GREEN}target met${RESET}"
    [ "$overdue" = true ] && note="${note}  ${YELLOW}⚠ decision was due ${by}${RESET}"
    printf "      metric  %s: %s → target %s, latest %s  ${DIM}(decide by %s)${RESET}%s\n" \
        "$metric" "$(show "$base")" "$(show "$target")" "$(show "$latest")" "$(show "$by")" "$note"
    note=""; [ "$over" = true ] && note="  ${RED}over budget${RESET}"
    u="—"; is_number "$usd" && u="\$${usd}"
    c="—"; is_number "$cap" && c="\$${cap}"
    t=""; is_number "$mins" && t=" and ${mins} minutes"
    printf "      spent   %s of %s%s  ${DIM}(%s)${RESET}%s\n" "$u" "$c" "$t" "${names:- no linked project}" "$note"
done < <(find_all_values)

if [ "$JSON_OUT" = 1 ]; then
    [ "${#items[@]}" -gt 0 ] && arr=$(json_arr "${items[@]}") || arr="[]"
    json_emit value "$(json_obj total "$n" values "$arr")"
    exit 0
fi
[ "$n" -gt 0 ] || printf "  ${DIM}(none — start one with just new-value \"title\")${RESET}\n"
