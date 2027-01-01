---
insight:
  id: DEC-017
  type: decision
  confidence: 0.7
status: accepted            # proposed | accepted | superseded
created_at: 2026-12-31
deciders: [jysf, claude]
supersedes: null
superseded_by: null
affected_scope:
  - "scripts/value.sh"
  - "scripts/value-view.sh"
  - "scripts/validate.sh"
  - "variants/*/projects/_templates/value.md"
  - "variants/*/projects/_templates/project-brief.md"
  - "docs/golden/**"
tags: [architecture, value, cost, schema]
---

# DEC-017: value cases live in `value/`, and projects link up to them

> **This is the template's own decision log** (meta). **Accepted 2026-12-31.**

## Context

The template records what work cost, not whether it was worth it. A brief's
`value.thesis` is prose, scored once at close. [DEC-009](DEC-009-business-value-metrics.md)
proposed a metric per stage and was never built. Nothing holds a budget, a stop
condition, or a date by which someone has to decide.

The cost side is incomplete too: `cost.sessions` covers agent tokens only. CI,
hosting and subscriptions are real money, and CI grows with the number of pull
requests, so a faster factory spends more there.

## Decision

1. **A value case is a file at the repo root**, `value/VALUE-NNN-<slug>.md`. Like
   a spike, it exists before any project and may outlive several.
2. **One metric decides it**, with a target and a decide-by date.
3. **The link is stored once, on the child:** `value_case: VALUE-NNN` on a brief or
   spike. Specs reach it through their project.
4. **No totals are stored.** `just dash value` adds the recorded cost of linked work
   to the case's own `other_costs`. Unknown is `null`, never `0`.
5. **Every cost counts against the cap**, CI and subscriptions included. The
   owner's time is kept in minutes, beside the dollars, with no rate applied.
6. **Approval is a field that counts once it is on `main`.** The pull request
   review is the real approval; `just approve` only checks that the case can be
   judged and writes the field.
7. **Deciding closes the case.** Iterating means a new case with a new budget, so
   a target can't drift toward whatever the number turned out to be.

## Alternatives

- **Extend the brief's `value:` block.** A case can precede a project, span two, or
  be killed before one exists. The brief's thesis stays; it is the project's claim.
- **A metric per stage (DEC-009).** Stages are slices of work, rarely something a
  user would pay for. DEC-009 stays proposed and isn't needed by this.
- **A value field on every spec.** The optional `value_link` already goes mostly
  unfilled. The project link gives the same answer without asking again.

## Consequences

- Optional: a repo with no `value/` folder behaves as before.
- `docs/golden/` holds one example of every artifact with hand-worked totals, so
  this template and any reader of its files can be tested against the same numbers.
- CI cost is entered by hand with `just add-cost`. Reading it from the CI provider
  is later work.
- **Hard to undo** once cases exist: the folder, the ids and the link field are
  what other tools will read.
