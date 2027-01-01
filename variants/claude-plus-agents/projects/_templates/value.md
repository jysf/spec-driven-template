---
# A VALUE CASE says why something is worth building, before it is built, and
# records afterwards what it was worth. It lives at the REPO root (value/), like
# a spike, because it exists before any project (template DEC-017).
#
#   draft -> approved -> measuring -> closed
#   just approve VALUE-XXX      refuses until the case can be judged
#   just measure VALUE-XXX 42   append a measurement
#   just decide  VALUE-XXX iterate "why"
#
# Unknown is null, never 0. Totals are not stored here: `just dash value`
# adds them up from the linked projects.

value:
  id: VALUE-XXX
  status: draft                    # draft | approved | measuring | closed
  owner: null                      # who decides
  beneficiary: null                # who is better off, specifically
  hypothesis: __HYPOTHESIS__
                                   # A testable claim: "if we build X, Y changes by Z".

approval:                          # Written by `just approve`. It counts once it is on main.
  by: null
  at: null

metric:
  name: null                       # the ONE number that decides this
  unit: null
  baseline: null                   # today's value; null = not known yet
  target: null
  direction: up                    # up | down: which way is better
  source: null                     # where the number comes from
  decide_by: null                  # YYYY-MM-DD: decide then, whatever the number says

budget:                            # Everything spent counts: models, CI, services, hosting.
  cap_usd: null
  cap_hours: null                  # your own time, kept apart from dollars

# What would make you stop early. At least one, and checkable.
kill_criteria: []
# - "fewer than 20 people finish the first level in two weeks"

# What you learned before and during the build.
evidence: []
# - { at: 2026-01-31, supports: mixed, ref: SPIKE-001, finding: "..." }     supports: yes | no | mixed

# Appended by `just measure`.
measurements: []

# Costs no agent session records. Appended by `just add-cost`.
# kind: ci | infra | subscription | service | time | other
other_costs: []

decision:                          # Written by `just decide`.
  outcome: null                    # double-down | iterate | kill
  by: null
  at: null
  why: null

repo:
  id: __REPO_ID__
created_at: __TODAY__
---

# VALUE-XXX: __TITLE__

## The problem

Who has it, how often, and what they do about it today.

## Why this is worth the budget

What the target is worth if it is hit, and to whom.

## Cheapest way to find out

What you could learn before building anything. A spike linked with
`value_case: VALUE-XXX` is the usual answer.

## Decision notes

*Filled in when you decide: what the numbers said, and what they didn't.*
