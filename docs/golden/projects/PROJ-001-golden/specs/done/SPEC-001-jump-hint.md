---
task:
  id: SPEC-001
  type: story
  cycle: ship
  blocked: false
  priority: high
  complexity: S
  verify_verdict: approved
  verify_rounds: [punch-list, approved]
project:
  id: PROJ-001
  stage: STAGE-001
repo:
  id: golden
approval:
  by: sam
  at: 2026-01-07
acceptance_tests: [tests/jump_hint_test.rs]
holdout:
  ref: SPEC-001
  count: 4
references:
  decisions: [DEC-001]
  constraints: []
  related_specs: []
depends_on: []
cost:
  sessions:
    - cycle: build
      handoff: HANDOFF-001
      agent: claude-opus-5-6
      interface: other
      basis: cost-state
      tokens_total: 200000
      estimated_usd: 1.25
      duration_minutes: 20
      recorded_at: 2026-01-08
    - cycle: verify
      handoff: HANDOFF-002
      agent: gpt-5-codex
      interface: other
      basis: estimate
      tokens_total: 100000
      estimated_usd: 0.75
      duration_minutes: 10
      recorded_at: 2026-01-09
  totals:
    tokens_total: 300000
    estimated_usd: 2.00
    session_count: 2
shipped_at: 2026-01-09
---

# SPEC-001: Jump hint
