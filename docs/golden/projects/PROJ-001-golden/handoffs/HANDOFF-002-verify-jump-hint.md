---
handoff:
  id: HANDOFF-002
  cycle: verify
  from_agent: claude-opus-5-6
  to_agent: gpt-5-codex
  from_role: architect
  to_role: verifier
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
  agent: gpt-5-codex
  verdict: approved
  basis: estimate
  tokens_total: 100000
  estimated_usd: 0.75
  duration_minutes: 10
  branch: feat/spec-001-jump-hint
  pr: 7
  completed_at: 2026-01-09
  notes: null
  synced_at: 2026-01-09
run:
  outcome: success
  reason: null
  tool: codex
  session_id: verify-session
  budget_usd: 5
  base_sha: '0000000'
  head_sha: '1111111'
  started_at: 2026-01-09T10:00:00Z
  ended_at: 2026-01-09T10:20:00Z
  satisfaction: 0.75
  merged_at: 2026-01-09T12:00:00Z
  merge_sha: '2222222'
  ci_minutes: 3
---

# HANDOFF-002: Jump hint
