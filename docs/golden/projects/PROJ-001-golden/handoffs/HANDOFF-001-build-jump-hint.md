---
handoff:
  id: HANDOFF-001
  cycle: build
  from_agent: claude-opus-5-6
  to_agent: claude-opus-5-6
  from_role: architect
  to_role: implementer
  created_at: 2026-01-08
  status: completed
task:
  spec_id: SPEC-001
project:
  id: PROJ-001
  stage: STAGE-001
repo:
  id: golden
handback:
  status: completed
  agent: claude-opus-5-6
  verdict: null
  basis: cost-state
  tokens_total: 200000
  estimated_usd: 1.25
  duration_minutes: 20
  branch: feat/spec-001-jump-hint
  pr: 7
  completed_at: 2026-01-08
  notes: null
  synced_at: 2026-01-08
run:
  outcome: success
  reason: null
  tool: claude-code
  session_id: build-session
  budget_usd: 5
  base_sha: '0000000'
  head_sha: '1111111'
  started_at: 2026-01-08T10:00:00Z
  ended_at: 2026-01-08T10:20:00Z
  satisfaction: null
  merged_at: 2026-01-09T12:00:00Z
  merge_sha: '2222222'
  ci_minutes: 3
---

# HANDOFF-001: Jump hint
