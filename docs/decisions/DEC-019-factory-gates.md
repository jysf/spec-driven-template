---
insight:
  id: DEC-019
  type: decision
  confidence: 0.7
status: accepted            # proposed | accepted | superseded
created_at: 2026-12-31
deciders: [jysf, claude]
supersedes: null
superseded_by: null
affected_scope:
  - "scripts/gate.sh"
  - "scripts/value.sh"
  - "variants/*/.repo-context.yaml"
  - "variants/*/projects/_templates/spec.md"
  - "variants/*/projects/_templates/release-spec.md"
tags: [architecture, gates, security, automation]
---

# DEC-019: factory gates are opt-in and read approvals from `main`

> **This is the template's own decision log** (meta). **Accepted 2026-12-31.**

## Context

Cycle tags are advisory, which suits a person working with an agent. When
agents run unattended, something has to refuse work that nobody approved, that has
no budget left, or that was checked by the session that wrote it. An agent can write
any file in its checkout, so a check that trusts the checkout can be talked round.

## Decision

1. **`just gate build|ship SPEC-NNN` is separate from the cycle tags**, which stay
   advisory. It reads and never writes.
2. **Opt-in**, with `spec.factory.enabled: true`. When off it exits 2, not 0, so a
   caller can't mistake "nothing was checked" for "passed". If either `main` or the
   branch turns it on, it is on.
3. **Approvals, caps, criteria, dependencies and the list of acceptance tests are
   read from `origin/main`** (or `main` with no remote). The branch is compared with
   it: a changed goal, criterion, acceptance test or holdout count is refused.
4. **Something the builder can't change must judge the work**: acceptance tests
   already on `main`, or holdout scenarios kept elsewhere.
5. **Verify covers one commit.** Code changed after it, including new files, is
   refused. Records may change.
6. **The satisfaction score is shown, not thresholded.** The owner judges it.

## Alternatives

- **Make `advance-cycle` refuse.** Breaks every existing repo, and it runs in the
  agent's own checkout.
- **Trust the spec in the branch.** Simpler, and an agent could approve itself.

## Consequences

- **The gate is only as strong as where it runs.** Run from the agent's branch, the
  script itself could be edited. CI or a runner must use the copy from `main`.
- **`main` must be protected**, with changes needing the owner's review. Without that,
  an agent that can push to `main` can approve itself.
- Verdicts, sessions, scores and costs come from the branch's handoffs. They are
  evidence only when the runner, not the builder, writes them.
- The budget check uses recorded spend. It limits what starts; a cap on a run
  already going is the runner's job.
- A spec needs its design merged before its build starts, which is one more pull
  request per spec.
