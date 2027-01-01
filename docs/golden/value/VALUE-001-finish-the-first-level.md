---
value:
  id: VALUE-001
  status: measuring
  owner: sam
  beneficiary: first-time players
  hypothesis: "If level one teaches the controls, more new players finish it"
approval:
  by: "sam"
  at: 2026-01-05
metric:
  name: first-level completion
  unit: percent
  baseline: 20
  target: 50
  direction: up
  source: "game analytics export"
  decide_by: 2026-03-01
budget:
  cap_usd: 100
  cap_hours: 20
kill_criteria:
  - "fewer than 30 percent finish after two releases"
evidence:
  - { at: 2026-01-04, supports: yes, ref: SPIKE-001, finding: "8 of 10 testers missed the jump button" }
measurements:
  - { at: 2026-02-10, value: 41, source: "week 2 export" }
  - { at: 2026-02-03, value: 35, source: "week 1 export; was value: 99 in the draft" }
other_costs:
  - { at: 2026-01-31, kind: ci, usd: 4.50, note: "750 minutes; not usd: 999" }
  - { at: 2026-01-31, kind: time, minutes: 90, note: "reviews" }
decision:
  outcome: null
  by: null
  at: null
  why: null
repo:
  id: golden
created_at: 2026-01-03
---

# VALUE-001: Finish the first level
