---
insight:
  id: SDT-016
  type: decision
  confidence: 0.85
status: accepted            # proposed | accepted | superseded
created_at: 2026-11-29
deciders: [jysf, claude]
supersedes: null
superseded_by: null
affected_scope:
  - "docs/decisions/**"
  - "scripts/_lib.sh"
  - "scripts/decisions-audit.sh"
  - "scripts/decisions-index.sh"
  - "scripts/id-audit.sh"
  - "scripts/pr-body.sh"
  - "scripts/template-update.sh"
  - "variants/*/AGENTS.md"
tags: [ids, decisions, scaffold, template-update]
---

# SDT-016: the template's own decisions are SDT-NNN; DEC-NNN is always the instance's

> **This is the template's own decision log** (meta), separate from the
> `decisions/` that ships *inside* each variant. **Accepted 2026-11-29.**

## Context

The template numbered its own decisions DEC-001…DEC-015, and so does every
instance, starting at DEC-001. `scaffold-clean` keeps the template's copy in
each instance's `docs/decisions/` on purpose, because the scaffolded AGENTS.md,
`_templates`, schema reference and script messages cite it as the reasoning
behind the process (about 180 bare citations across both variants and the
shared scripts).

So in every instance, "DEC-004" pointed at two decisions. Counted 2026-11-29:

| Instance | Own DECs | Template copy | Template numbers cited bare in AGENTS.md |
|---|---|---|---|
| monorail-000 | 128 | 15 | 10 |
| irradiance | 92 | 13 | 12 |
| grebe | 31 | 13 | 11 |
| diamond-exif | 23 | 13 | 9 |
| standup | 17 | 10 | 7 |
| crustyimg | 116 | 0 | 9 |

In irradiance, AGENTS.md's "DEC-004 rule 4" means the template's subagent
execution mode, and `decisions/DEC-004` is "levels verified analytically".
crustyimg has no template copy, so its citations could only resolve to its own,
unrelated decisions. The tools were never confused (`decisions_dir()` reads
only the instance's `decisions/`). Readers were: an agent following a
citation got the wrong decision and nothing looked wrong.

## Decision

The template's own decisions take the prefix **`SDT`** (spec-driven template)
and keep their numbers: DEC-004 is SDT-004. `DEC-NNN` always means the
repo's own `decisions/`.

- **Readers take the prefix from `decisions_prefix()`** in `_lib.sh`, which
  follows `decisions_dir()`: `SDT` for the template's `docs/decisions/`, `DEC`
  for an instance's `decisions/`. `decisions-audit`, `decisions-index`,
  `id-audit` and `pr-body` use it, so the template's own log stays audited.
- **Shipped content cites `SDT-NNN`.** The scaffolded AGENTS.md says so in
  one line next to the decisions pointer.
- **`template-update` migrates existing instances.** It now manages
  `docs/decisions/SDT-*.md` and `INDEX.md` (they arrive as `add`), retires each
  `docs/decisions/DEC-*.md` that is byte-for-byte a version the template
  shipped, and leaves an edited one in place. Instance-owned files (AGENTS.md
  and the rest) are still never written. Instead it lists their lines that the
  template shipped verbatim and that still cite DEC-001…DEC-015, so the
  instance's own citations are never flagged.
- **History is not rewritten.** CHANGELOG entries, harvests, blog posts,
  session notes and feedback keep the DEC-NNN they were written with. The
  numbers match, so DEC-NNN in a dated record before 0.6.56 maps to SDT-NNN.

## Alternatives considered

- **Qualify every citation** ("template DEC-004 (docs/decisions/…)") and add a
  convention line. Cheaper, and the template keeps its numbering. Rejected: the
  id itself stays ambiguous, so every new citation has to remember the
  qualifier, and a bare one passes unnoticed. With a prefix, each id names
  one decision.
- **Start instance numbering at DEC-101.** Fixes nothing for the instances
  that already exist, and they are the ones with the problem.
- **Stop shipping the template's decisions to instances.** Leaves ~180
  citations with nothing to point at, which is crustyimg's state today.

## Consequences

- A citation is unambiguous wherever it is read, including in an instance's
  AGENTS.md read cold by a delegated build agent.
- The id format of the template's own log changed. Its CHANGELOG and old notes
  use DEC-NNN for the same decisions, so read them through the number.
- Instances need one `template-update --apply` plus a hand edit of the listed
  AGENTS.md lines. Until then they read the same as before.
