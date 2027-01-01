---
insight:
  id: DEC-018
  type: decision
  confidence: 0.75
status: accepted            # proposed | accepted | superseded
created_at: 2026-12-31
deciders: [jysf, claude]
supersedes: null
superseded_by: null
affected_scope:
  - "variants/claude-plus-agents/projects/_templates/handoff.md"
  - "scripts/handoffs-view.sh"
  - "scripts/validate.sh"
  - "scripts/gate.sh"
  - "docs/golden/**"
tags: [architecture, handoff, cost, schema]
---

# DEC-018: a run is a handoff, and one attempt is one handoff

> **This is the template's own decision log** (meta). **Accepted 2026-12-31.**

## Context

Measuring what delegated work is worth needs a record of each attempt: did it
succeed, what did it cost, which session and commit. The handoff
([DEC-013](DEC-013-handoff-handback-contract.md)) already holds the agent, cost
and verdict of one delegated cycle. It doesn't say what became of the attempt, and
an attempt that produced nothing tends to leave no trace, so its cost vanishes.

## Decision

1. **No new artifact.** A handoff gets a `run:` block beside `handback:`.
2. **`handback:` is what the agent reports; `run:` is what happened**, written by
   whoever ran the agent, not by the agent.
3. **One attempt is one handoff.** A retry gets a new one. Totals over handoffs then
   include failed attempts.
4. **Four outcomes:** `success`, `flawed`, `blocked`, `manual`. The set is closed and
   `validate` enforces it, because a ratio over a loose vocabulary means nothing.
5. **Holdout results are a score** from 0 to 1 in `run.satisfaction`. Scenario text
   never enters the repo.

## Alternatives

- **A `RUN-NNN` file per attempt.** Duplicates the agent, cost, spec and cycle the
  handoff already holds, and the two would drift.
- **Outcomes kept only in the runner's database.** Then the repo can't explain its
  own cost, and the record is lost with the runner.

## Consequences

- Handoffs without a `run:` block stay valid; only the ship gate asks for one.
- `claude-only` has no handoffs, so it has no run records and can't pass the ship
  gate. Running the factory means using `claude-plus-agents`.
- **Hard to undo** once runs are recorded: the field names and the four outcomes.
