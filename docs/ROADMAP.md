# Roadmap — spec-driven-template's own direction

The template's forward-looking backlog: improvements to **the template itself**
(distinct from ideas for apps *built with* it). Consolidates what was scattered
across `docs/decisions/`, `CHANGELOG.md`, and the dogfood harvests.

**Discipline (non-negotiable):** nothing here is a commitment. Priority is driven
by the **next dogfood harvest**, not by this list — codify a lesson only once it
recurs (N=3 same-outcome / N=2 paired-opposing). "Don't push it to codify sooner."
Full ranked detail + evidence lives in
[`docs/harvests/2026-07-06-three-project-dogfood-harvest.md`](harvests/2026-07-06-three-project-dogfood-harvest.md).

**Signal provenance — a new category (2026-08-12).** Until now every input to
this list came from an instance we own: the template grading its own corpus. The
external-comparison harvest folded in below is the first exception — a read
against *Kalendar Part 1*, an independently-developed spec-driven process. Worth
naming as its own provenance category, because an outside process is the only
source that can surface a hole we have no vocabulary for. Corpus at that survey
was reported as **362 specs (352 shipped) · 208 DECs across 8 live instances**.

> **⚠ Corrected 2026-08-13 — the baseline was inflated.** `bragfile-report` is
> **not an instance**: it is a stale checkout of `bragfile000` — same remote,
> same first three projects, 195 commits into the same 296-commit history,
> verified a **strict ancestor with no divergence**. Every figure that counted it
> double-counted **41 specs / 40 shipped / 25 DECs**, including the 2026-07-06
> harvest and the 2026-08-12 comparison. **Actual live corpus: 6 instances (+1
> dead `uw`) · 318 specs · 306 shipped · 183 DECs**, mean DEC confidence ~0.80.
> Registry fixed in [`instances.md`](harvests/instances.md).
>
> Two things worth separating. **The practice was never at fault** — the clone is
> a strict ancestor, so the "a clone forks the memory" hazard argued below still
> has *zero* observed instances. **The registry was.** And the failure mode is
> the interesting part: a stale checkout is indistinguishable from an instance
> by directory shape alone, so it got counted for months by three separate
> analyses, each inheriting the last one's number. Remaining unverified
> checkouts — crustyimg ×3, a zany worktree, standup ×3 — should be treated as
> suspect until someone checks their remotes the same way.

## Proposed — awaiting a real project to validate

- ~~**Expected-vs-actual estimation loop (raised 2026-07-18).**~~ **✅ Shipped v0.6.26** — the cheap half is built (t-shirt `XS|S|M|L|XL|XXL` expected size + `task.complexity_actual` at ship + optional `cost.tokens_estimate` + `just calibration`, warn-only). The size→token band is **derived from this repo's own shipped specs** rather than a shipped lookup table, so it earns trust as n grows. Still open, and deliberately not built cold: whether the drift view belongs in the project-close rollup, and whether stage-level estimates are worth capturing at all. Original capture:

- **Expected-vs-actual estimation loop (raised 2026-07-18).** Capture the
  prediction alongside the outcome so the template can tell you *how good your
  estimates are* — the feedback loop, not the number, is the value. Two axes:
  - **Size** — expand `task.complexity` (`S | M | L`) to a t-shirt scale
    `XS | S | M | L | XL | XXL`, recorded as the **expected** size at design/frame,
    plus an **actual** size stamped at ship. ("L means split it" shifts: `XL`/`XXL`
    almost certainly means it's a stage, not a spec.)
  - **Tokens** — an optional token **estimate** at design vs the **actual**
    (`cost.totals.tokens_total`, already captured). Ideal refinement: map each
    t-shirt size to a coarse token **band** (calibrated per-repo over time) so the
    size *is* a rough token estimate — answering "can we even estimate tokens?"
    with "yes, via the size you already assign."
  - **The loop** — a `just calibration` view (or a `specs-by-stage` column) showing
    expected-vs-actual drift per spec/stage: are we systematically under- or
    over-estimating? Feeds [DEC-009](decisions/DEC-009-business-value-metrics.md)
    (predicted-vs-realized), the orchestration **cost-gap** thread, and the
    project-close rollup (close is where the whole wave's drift is knowable).
  - **Discipline:** warn-only, never a gate. **Start cheap** — expected size +
    actual size + actual tokens are all near-free (the fields mostly exist); add
    the size→token-band mapping only once there's real data to calibrate against.
    Don't build the calibration view cold.

- **Closing / ending a project (raised 2026-07-18) — ✅ SHIPPED v0.6.34
  (2026-08-13).** `just close-project PROJ-NNN` + `closed_reason:`, with the
  three hard refusals below and `--dry-run`/`--json`. **What was cut, and why:**
  `close-stage` (the evidence is 28 *project* closes; stage close inherits the
  shared machinery free once it earns itself), and the "ready to close"
  informational state (a `status`/`dash` concern — bundling it would have
  blocked this on agreeing a second surface). The density × supersession line
  shipped **inside the rollup, not as a dashboard lens**, as argued below.
  Original capture: this entry carried a "don't build cold" gate. **28 projects
  have now closed**; the gate is spent.

  A sharper framing than "close is thin," which this entry carried and which was
  never quite right — the close *ritual* is genuinely detailed (Prompt 1d is
  eight steps, 1e seven-plus, and its signal-disposition step is more rigorous
  than anything in the external source). The real finding is an **asymmetry:
  close is the only major ritual with no mechanical counterpart.**

  | Ritual | Prompt | Command |
  |---|---|---|
  | Spec ship | ✅ | `archive-spec` — stamps `shipped_at`, computes `cost.totals`, runs `cost-audit` |
  | Patch ship | ✅ | `archive-patch` |
  | Spike land | ✅ | `archive-spike` — *refuses* without `spike.outcome` |
  | Stage close | ✅ 1d | — |
  | Project close | ✅ 1e | — |

  The spike lane refuses to land without an outcome; project close will happily
  flip a status with specs in flight, an empty Project-Level Reflection, and four
  signals silently carried. The honest minimum below still stands — but the
  command has earned itself. Ideas to shape:
  - **Name the end states honestly.** `shipped` (delivered the thesis) is not the
    only ending. A project can be **abandoned** (stopped, thesis unproven),
    **superseded** (its thesis moved into another project), or **parked**
    (`on_hold`, may resume). Today `cancelled` flattens all three, which destroys
    the most interesting signal — *why* work stops. Cheap fix: keep the coarse
    enum, add an optional `closed_reason:` (open set, warn-only — the
    `activity` precedent).
  - **A guided `just close-project`** — the ritual, not just a status flip:
    refuse (or loudly warn) while specs are still in flight; stamp `shipped_at`;
    prompt the Project-Level Reflection; force the open **signals** to a
    disposition (the v0.5.18 close ritual already says dispositions happen at
    project close — nothing enforces it); print the final cost + value rollup.
  - **Predicted-vs-realized at close** — the natural home for
    [DEC-009](decisions/DEC-009-business-value-metrics.md)'s loop: compare the
    brief's `value.thesis` / `success_signals` against what actually shipped, and
    record time-to-value (`created_at` → `shipped_at`). Closing is the *only*
    moment the whole wave is knowable.
  - **A "ready to close" calm state** — a project whose specs are all shipped is
    *informational*, not a nag. (standup currently raises a `NEEDS_CLOSE` warning;
    its own lifecycle proposal wants this downgraded. Producer-side support here
    would settle it for every consumer.)
  - **Where the artifacts go** — closing is the natural trigger for the
    client/delivery handover (#11) and ties to the open "where do spec-driven
    artifacts live / repo declutter" question. A closed project probably wants to
    stop cluttering active views without being deleted.
  - **Decision-density × supersession, in the close rollup (new 2026-08-12).**
    A diagnostic from the scale survey. Density alone is noise; the *shape over a
    project's life, paired with the supersession rate*, is the signal. Three
    instances, three distinct shapes: zany **decays** (0.38 → 0.08), bragfile is
    **flat** (~0.6), crustyimg **re-spikes** (0.96 … 0.78, 0.52, 1.00, 0.88).
    crustyimg's sustained ~0.9 reads as thrash until you pair it with
    supersession — 86 DECs, 3 superseded (**3%**). Not an unsettled architecture:
    a genuinely novel domain, well recorded, where decisions hold. The pair is
    the diagnostic:

    |  | Low supersession | High supersession |
    |---|---|---|
    | **High density** | Novel domain, well recorded — *crustyimg* | Thrash: architecture won't settle |
    | **Low density** | Settled, executing — *zany, late* | **Under-recording** — decisions made and lost |

    Bottom-right is the dangerous cell **because it looks calm**: low density
    reads as maturity, and only the supersession rate distinguishes "we settled"
    from "we stopped writing things down." **Do not build a ninth dashboard lens
    for this** — it changes a decision at exactly one moment, project close, as
    input to "is the architecture settling?" It belongs in the close rollup or
    nowhere. *Caveat: n=3 instances across very different domains — a diagnostic
    to try at a close, not an established metric.* Corpus baseline worth
    recording: 159 decisions across the three largest instances, mean confidence
    **0.82–0.85**, no 1.0s, 2–14% supersession — the strongest quality evidence
    the template has produced.
  - **Don't over-build:** the honest minimum is still *(a)* `closed_reason:` and
    *(b)* a close checklist in `AGENTS.md`. What changed 2026-08-12 is only the
    gate — `just close-project` no longer has to wait for a real close to earn
    itself; 28 of them have happened.

- **Requirements traceability matrix (RTM) — the external steal (raised
  2026-08-12).** The strongest idea in the external comparison, and a genuine
  hole here: *"a requirements traceability matrix that a CI linter regenerates on
  every change and that no human is allowed to hand-edit. Traceability runs from
  requirement to spec to code to test, and the build fails if a thread is
  broken."*

  **We have every edge and nothing that walks the graph.** Specs carry
  `references.decisions`, `references.constraints`, `depends_on`, `value_link`;
  DECs carry `affected_scope`, `supersedes`, `project.id`. `validate` checks
  shape, `decisions-audit` checks the DEC graph in isolation, `cost-audit` checks
  cost. **No check asks whether a thread runs end to end.**

  The argument for promoting it: **three existing items on this list collapse
  into one traversal** — harvest signal #7 (reserve→adoption; DEC-024 shipped a
  provenance namespace with zero readers) is *a decision node with no downstream
  edge*; the never-populated `value_link` failure signature is *a spec with no
  edge up to the thesis*; #14's cross-project `depends_on:` is *a missing edge
  type*. Three symptoms, one missing check.

  Phased like DEC-001:
  - **Phase 1 — `decisions/INDEX.md`** (now-tier item 4 above). The decision
    axis, shippable on its own. Not a detour from the RTM; its first slice.
  - **Phase 2 — spec→DEC and spec→constraint closure**, warning on dangling
    refs. Buildable now against existing data.
  - **Phase 3 — spec→code→test. Do not build cold.** The open question to settle
    first: *what is the unit at the code end* — file, module, symbol, test name?
    And does the linter check that a thread **exists**, or that it is
    **current**? Phase 3 is where every RTM in the wild dies; the answer decides
    whether this is a live guard or a decorative matrix.
    - **One worked answer, from outside (AIUP, read 2026-11-24).** The unit is
      the *test*: tests carry `@UseCase(id=…)`, enforcing code carries a
      `UC-xxx BR-yyy` comment, and a deterministic lint builds the matrix and
      can gate CI. It checks that a thread **exists**, not that it is
      **current**. AIUP is honest about the second half by other means: specs
      are edited first and code is reconciled against them. That is one real
      system choosing "exists". It is an input to the open question, not an
      answer to it. Our analogue would be a `SPEC-NNN` tag in a test name, and
      nothing in the corpus has been counted for that yet.
    - **A second worked answer, which splits the question (Sabatelli,
      "Pinky swear", read 2026-12-02).** Each rule carries a `Check:` line
      naming the test or drill that proves it, or the literal `none`. That
      answers **exists**, and `none` stays visible instead of reading as a
      missing edge. **Current** is answered by something else: an LLM reviewer
      on every change that traces each rule the change could affect through the
      code. It does not walk a matrix, and there is no glue code. So one system
      answers both halves, with two different mechanisms. It is still an input,
      not an answer: it is one author, and its evidence is two planted bugs and
      anecdotes. Detail under the 2026-11-22 contract-doc item.

- **[DEC-011](decisions/DEC-011-roadmap-structure.md) — roadmap structure
  (drafted 2026-07-13). ✅ Phase 1 shipped v0.6.32 (2026-08-12); accepted.**
  Unifies the two roadmaps that already existed and disagreed: the template's
  **derived** roadmap (`just roadmap` = framed + planned stages) and standup's
  **declared** `roadmap:` brief block (pillars + `resume_when`). One
  project-level structure fed by *derive + declare*, a small `kind` set
  (`framed|planned|pillar|goal`), buckets-first horizon (`now|next|later` +
  optional `resume_when`/`target`), emitted via `just roadmap --json` so
  **standup consumes one typed surface** instead of re-parsing briefs. Optional +
  degradable (not every tracked repo is spec-driven). Sits **below** the
  Goals/Plans layer and **beside** DEC-009 (a roadmap `goal` is where a
  `value_metric` attaches).
  - **Shipped:** the block is blessed in both variants' brief scaffold +
    `schema-reference.md`, parsed by `parse_declared_roadmap()` in `_lib.sh`,
    merged into `just roadmap` (human output + a new `declared` bucket in
    `--json`), and warned-on-but-never-gated by `validate`. Open questions 2–5
    are resolved in the DEC — notably **reconciliation**: a declared
    `item: STAGE-004` is not double-listed; the derived row wins on status and
    dates and carries the declared horizon as an annotation.
  - **Phase 2 is standup-side and unstarted.** The "don't build cold" gate was
    half-satisfied: the schema is real and tested, but *nothing consumes it yet*,
    so the producer/consumer fit is still unvalidated. **Wiring standup is the
    next move**, and it is the only thing that can prove this was the right
    shape.

- **Higher-level Goals + Plans layer (raised 2026-07-12).** A layer *above* the
  current `Repo → Project → Stage → Spec → Cycle` hierarchy, for capturing intent
  at portfolio scale (and the parent of [DEC-011](decisions/DEC-011-roadmap-structure.md)'s
  per-project roadmap — a Plan's roadmap is the union of its projects'):
  - **Plan** — groups **multiple Projects** into one initiative/program (a Project
    is a single wave; a Plan is the arc across several).
  - **Goal** — an outcome that can connect to a Plan and/or a Project, **and can
    also stand alone** as lightweight data capture (not every goal needs a home in
    the tree; some are just recorded, no deep modeling required).

  **Deliberately not designing the data model yet** — capture the intent first, let
  real use shape it. Strong tie to
  [DEC-009](decisions/DEC-009-business-value-metrics.md): a Goal is the natural
  parent of DEC-009's outcome-target / `value_metric` (value/outcome lives on a
  Goal), so the two should co-design. Open (later, not now): is a Plan a new
  artifact dir or just metadata linking existing `PROJ-*`? Do Goals live in a
  ledger (like `guidance/signals.yaml`) or as front-matter with links? How do
  goal↔plan↔project connections express — fields vs a link graph? Earn the design
  via a real Plan spanning ≥2 projects.

- **[DEC-009](decisions/DEC-009-business-value-metrics.md) — measurable value +
  time-to-value.** *(Flagged important 2026-07-12.)* Spine (outcome targets on the
  stage) is likely right, but the **metric-derivation aid** must be validated at a
  real project's *frame* (deriving the target metric live), **and it must handle
  goal-less/exploratory projects** with an honest escape hatch — proxy / checkable
  signal / explicit "exploratory" (open question #5). Do not build cold — the
  3-disciplined-project harvest is its validation path, and the Goals layer above
  is its likely parent.
  - **Gap noted 2026-11-08 — no outcome signal from outside the builder.**
    Raised by an external comparison (ByteByteGo's "How to Build Software You
    Can Trust", branch *Verified workflow → measure outcomes and reliability*).
    DEC-009's `value_metric` measures *technical* targets the builder sets and
    checks (routing accuracy, RTP, ms, MiB). Once a project ships, nothing records
    whether **anyone besides the maintainer** got value from it: no adoption,
    usage, issue, or user-feedback signal, and no post-ship reliability readout.
    Today the only judge of value is "I find it useful", which is a legitimate
    outcome for a personal tool but should be **stated as one** (beneficiary: the
    maintainer) rather than left implied. The released instances (bragfile,
    crustyimg, irradiance, zany) are where an outside signal could first be
    observed. Not to be built cold: the first step is noticing, at the next
    project close, what outside evidence existed and whether anything captured it.

## Deferred — accepted, phase/track pending

- **[DEC-004](decisions/DEC-004-subagent-execution-mode.md) Phase 3** — mechanical
  per-agent `git worktree` isolation. Rule 2 ("one sub-agent, no interleaved tree
  ops") covers the hazard as convention; open Q1 (worth the bash-3.2 complexity?)
  unresolved. **Direction confirmed 2026-07-12: the guidance is right.** Added axis
  — if built, the isolation helper need not be bash; consider a compiled
  single-binary runtime (**Zig** or similar) that owns the worktree lifecycle more
  safely, weighed against the zero-dep portability promise (see DEC-004 open Q1).
- **[DEC-001](decisions/DEC-001-interface-contract.md) Phase 4** — an **MCP server**
  over the `--json` surface (`status` / `dash` / `validate` / cost as typed tools).
  Unblocked by Phase 1; a small, on-brand project that dogfoods the interface contract.
  - **"Turn the template into an app" (raised 2026-07-12) resolves *into* this.** The
    real question is *which layer* you productize. An app that generates the **content**
    (specs / design prose from a brief) is an anti-pattern — it re-wraps the agent and
    hides the disciplined thinking that *is* the value ("coach, don't wrap"). Productize
    the **read / governance / orchestration surface** instead — which is exactly this MCP
    server. Build it *as a real `PROJ` that dogfoods the template* (not speculative
    feature-work); that project also generates the orchestration-cost data the co-design
    item below needs. One move, two payoffs.
- **[DEC-002](decisions/DEC-002-cost-convention.md)** — contribute the `cost.*`
  convention upstream to ContextCore (which has no cost/USD convention). Proposed;
  ready prompt in the DEC appendix.

## Open harvest backlog — buildable now

Ranked by (evidence × leverage) / cost after the 2026-08-12 external-comparison
harvest. **The first four need no new project.** Items 2→3→4 are one chain and
must land in that order.

1. **Run the verify-the-verify study, Tier 0.** *Cost: one command.* The
   template's headline claim — that independent verify and the DEC log are the
   two things that actually prevented errors (2026-07-06 harvest,
   meta-conclusion #1) — is derived from retros written by *the same process
   that produced the artifacts*. **The process grading its own homework, one
   level up.** It has never been measured, and the instrument already exists:
   [`scripts/defects-view.sh`](../scripts/defects-view.sh) reads ship Reflection
   Q4 over `design | build | verify | ship | escaped`, and its own header says
   `escaped` is the number that matters. We wrote the reader and never ran it as
   a study. Run `just dash defects` across all instances; record verify's catch
   rate and the escaped count against the **306-shipped-spec** denominator
   (corrected from 352 — see the baseline note at the top).
   **Pre-commit the branch before running it:** if verify's catch rate is near
   zero, the honest response is to thin the cycle and reinvest in the
   design-time probe (harvest signal #2, N=17 — the highest-frequency efficiency
   lesson we have). Trading an unproven gate for a measured one is a real
   outcome; without a pre-committed branch this is a reassurance exercise.

   > ### ✅ RUN 2026-08-13 — and the pre-committed branch does NOT fire
   >
   > **364 artifacts across all 7 live instances. Zero parseable Q4 answers.**
   >
   > This is not "verify's catch rate is near zero." It is **no catch rate at
   > all**: the measurement apparatus never worked, so the branch above — which
   > was conditioned on a *measured* near-zero — must not be taken. Thinning the
   > cycle on this result would be acting on absence of data as if it were data,
   > the exact error the pre-commitment existed to prevent.
   >
   > Three findings, and the first is much bigger than the study:
   >
   > 1. **Template improvements do not propagate to existing instances, and
   >    nothing ever told us.** `scripts/defects-view.sh` does not exist in a
   >    single instance — the reader was written here and never reached the
   >    repos holding the data. Worse, in bragfile000, crustyimg and zany the
   >    **Q4 question itself is absent from their spec template**: they were
   >    scaffolded before it existed and there is no update path. Those three
   >    have 81 / 117 / 134 filled-in ship reflections — people *did* the
   >    reflection ritual faithfully for years against a template missing the
   >    field. **Every field shipped today (`verify_verdict`, `golden-path`,
   >    `orchestration_cost`'s reader, `decisions-index`) reaches new scaffolds
   >    only.** This is the template's biggest structural gap and it is not on
   >    this roadmap anywhere.
   > 2. **Where the question does exist, it is answered in prose.** standup
   >    (v0.6.12, the newest instance) carries Q4 in 8 specs: 7 are untouched
   >    template text (`— <one word>`), and the 1 real answer is a paragraph
   >    describing a caught defect rather than a vocabulary word — so it is
   >    invisible to the parser. The fixed vocabulary is what makes the field
   >    greppable, and it is not being used.
   > 3. **A claim in the tooling has no data behind it.** `defects-view.sh`'s own
   >    header asserts *"Across the dogfood, EVERY escaped defect was
   >    operational/runtime rather than spec-logic"* — and the Tier-2 capture
   >    below cites that assertion as the reason to weight seeded defects toward
   >    operational. **The corpus contains zero recorded escaped defects.** The
   >    claim may still be true from memory, but it is not evidence, and it is
   >    currently laundering into the roadmap as if it were. This is precisely
   >    the self-grading pattern the study was built to catch — caught, just not
   >    where anyone was looking.
   >
   > **What this changes.** The headline claim is not merely unmeasured, it is
   > **unmeasurable retrospectively** — no amount of analysis recovers data that
   > was never captured. Only forward instrumentation can answer it, which is
   > what `task.verify_verdict` (v0.6.33) now provides. The incoming projects are
   > scaffolded from v0.6.33 and will carry both Q4 and the verdict field, so
   > **re-run this study after their first stage ships** — that is the earliest
   > honest answer. Doing the capture seams before kickoff turned out to be the
   > difference between a study that can happen and one that cannot.

2. ~~**Teach the auditor to see the template's own decisions.**~~ **✅ Shipped
   v0.6.31.** Pointing it at `docs/decisions/` for the first time reported **13
   structural errors immediately** — the fork below, mechanically confirmed
   rather than argued. Original capture: `find_all_decisions()`
   ([`scripts/_lib.sh:1253`](../scripts/_lib.sh)) and `decisions-audit.sh` both
   hardcode `${REPO_ROOT}/decisions`. **This repo has no top-level `decisions/`** —
   its 13 DECs live in `docs/decisions/`, so the decision records governing the
   template itself receive zero structural checking, and `test.sh` only ever
   exercises the auditor against a scaffolded fixture. That blind spot is *how
   the schema fork below survived, and how `type: architecture` stayed
   out-of-enum on 11 files*. Fix: resolve `decisions/`, fall back to
   `docs/decisions/`. One path change — and it goes first because it is causal.

3. ~~**Harvest the DEC schema fork back into the shipped template.**~~ **✅
   Shipped v0.6.31** — `status:` and `deciders:` are now optional shipped fields
   (absent = the old derived behavior, so no migration), and the template's own
   13 DECs were conformed to `created_at:`. **One correction to the finding:**
   `type: architecture` is not a missing enum value, it is a **category error** —
   all 13 already carried `architecture` in `tags:`, so the domain was leaking
   into the insight-*kind* field. Fixed to `type: decision`; the enum is
   unchanged and `schema-reference.md` now says so. The ID-allocation question
   below is **still open**. Original capture: Verified
   13/13: the template's own DECs carry three fields the shipped
   `variants/*/decisions/_template.md` does not — `status: accepted|proposed`,
   `date:` (vs the shipped `created_at:`), and `deciders: [jysf, claude]` — and
   use `type: architecture` on 11 of 13, which **is not in the shipped enum**
   (`decision|analysis|recommendation|observation`). This is a **harvest, not a
   new convention**: it closes a fork between two copies of a convention already
   in use, so the N=3 bar (which exists to stop codifying *thin* evidence) does
   not apply. The honest alternative is equally fine — write down *why* a
   template repo's DECs need `status`/`deciders` and an app repo's don't.
   Neither has happened. Three consequences, in order of interest:
   - **`deciders:` matters most.** The shipped schema records only the agent, so
     it is *structurally incapable* of distinguishing "the human made this call"
     from "the agent made this call." [`PLAYBOOK.md`](PLAYBOOK.md) names four
     calls that must not be delegated and names the failure mode — agent-graded
     homework, where "every artifact is present, every gate is green, and the
     record is fiction." `deciders:` is the cheapest mechanical trace of exactly
     that.
   - **`status:` is the only ADR-shaped gap in the DEC format** (see the rejected
     list below). Add `rejected` and `deprecated` while we're here: today a
     rejected decision has nowhere to live but prose in this file — the
     instance-registration entry, which literally says *"Recorded here so the
     question doesn't get re-asked,"* is a rejected-decision record in exile.
   - **Nothing reads `status` even in our own log.** There is no
     `get_dec_status()` in `_lib.sh`, and `decisions-view.sh` computes status
     purely from `superseded_by` — so `just dash decisions` renders a `proposed`
     DEC as `active`. Wire the reader and lint the combination
     (`status: superseded` XOR `superseded_by: null`).

   **Related, and a real question:** DEC-002, DEC-009 and DEC-011 hold allocated
   IDs while being roadmap proposals with no binding force — a permanent ID with
   no field saying it isn't real. Either give them `status: proposed`, or don't
   burn an ID until acceptance. **Lean:** proposals live *here* in ROADMAP (which
   already carries the evidence and the N-counts a bare `status: proposed` DEC
   would lose); IDs get allocated on acceptance.

4. ~~**`decisions/INDEX.md` — the wall it predicted has arrived.**~~ **✅ Shipped
   v0.6.31** — `just decisions-index` writes a generated table (active and
   superseded split), `--check` is wired into both variants' CI, and
   `affected_scope` was left out as planned. One design addition the capture
   didn't anticipate: the index is **opt-in by existence** — `--check` passes
   quietly until a repo generates one, which is what makes shipping the CI gate
   to every instance safe. Original capture: *(Promoted from
   #14's "watching" list 2026-07-17; re-evidenced 2026-08-12.)* **183 DECs**
   across the corpus, **crustyimg alone at 86** — this list logged crustyimg at
   73, so it grew 18% while the item sat. A generated table, one row per DEC,
   regenerated from front-matter and **never hand-edited**. Ship it in the
   template as `scripts/decisions-index.sh` + `just decisions-index`, not as a
   per-instance script. Small, because every reader already exists in `_lib.sh`
   (`get_dec_id`, `get_dec_title`, `get_dec_confidence`, `get_dec_superseded_by`,
   `get_dec_affected_scope`); the only new one is `get_dec_status`, **which item
   3 requires anyway — so 3 lands first.** What it buys at this scale: cold-read
   collapse (answering "what has already been decided about X?" opens 86 files in
   crustyimg today — ties `context-coldread-cost`), and supersession chains
   visible at a glance (crustyimg's 3-of-86 reversal rate currently takes a bash
   loop to compute). **Discipline:** regenerate + `git diff --exit-code` in CI,
   so a stale index fails the build — that is the difference between a derived
   artifact and a decorative one.
   - **Scope caution.** The survey also wants `confidence`, `project` and
     `affected_scope` columns. Take the first two; **leave `affected_scope` out**
     — multi-valued path globs make an unreadable table at 86 rows, and "which
     paths are governed, which aren't" is a *different view* (that is RTM Phase 2
     below, not the index).

5. ~~**Capture the verify verdict in front-matter.**~~ **✅ Shipped v0.6.33** —
   `task.verify_verdict` (`approved | punch-list | rejected` — Prompt 4's own
   three verdicts, so nothing new is asked of the verifier), surfaced by
   `just dash defects` as the second axis alongside the catch-stage
   distribution. **One correction to the capture:** stamping "at
   `advance-cycle … ship`" would have recorded every approval and **silently
   dropped every rejection** — precisely the number worth having. It stamps when
   a spec *leaves* verify in **either** direction, inferring from the
   destination, with `--verdict rejected` for the one call the destination
   cannot make.

6. ~~**Lint unattributed decisions.**~~ **✅ Shipped v0.6.31** — `decisions-audit`
   now warns (advisory) on a DEC with no `project.id`, suppressed in a repo with
   no `projects/` to attribute to. It did fall out of items 2–3 nearly free, as
   predicted. The survey's 10 orphans (7 crustyimg, 3 bragfile, 0 zany) had to be
   excluded from every per-project computation — the concrete cost of a broken
   traceability edge, and a miniature of the RTM below.

**Still optional, unchanged:** **#9** — a per-language "known gotchas" appendix
the build prompt links *(2026-08-10: reframed as one half of the **golden paths +
gotchas** candidate below — the gap is not the appendix, it is that the template
has no instance-to-instance transfer mechanism at all)*; **#10** — a
scheduled-advisory CI convention (cron gate for vuln-DB drift).

~~**#8** — `roadmap` surface *planned-but-unframed* stages (parse the brief's
`## Stage Plan` checkboxes).~~ **✅ Shipped v0.6.14** — `just roadmap` renders a
`planned` bucket (human + `--json`) from the brief's Stage Plan, de-duped against
framed `STAGE-*.md` files. Scoped to `roadmap` only (not `backlog`): backlog's
"stage backlog" is un-promoted *specs* inside a framed stage, a different layer
from un-framed *stages*.

> **What changed 2026-08-12:** this section went from one non-speculative
> now-tier build to six, and the top item is a **measurement, not a build**.
> **Items 2, 3, 4 and 6 shipped the same day (v0.6.31)** — the whole decisions
> chain, which turned out to be one causal thread: the auditor couldn't see the
> template's own decision log, so a schema fork grew there unnoticed, so the
> index that fork blocked couldn't be built. Fixing the blind spot surfaced the
> fork within seconds of running it.
>
> **What's left here: item 1 (the verify study) and item 5 (the verify verdict
> field) — and item 1 is now the most valuable thing on this page.** Everything
> shipped today made the *record* better. None of it tested whether the process
> works. Next leverage is still *using* the template on real projects, but the
> case for measuring before building more keeps getting stronger.

## Co-design with the next project(s)

These are shaped by real usage — start them *on* a live project, not in the abstract:

> **1–3 `claude-plus-agents` projects are starting (2026-08-12).** This closes a
> standing variant blind spot: **uw is dead, and it was the only plus-agents
> instance — never harvested.** Every lesson in this file was learned on
> `claude-only`. Decide what to measure *before the first one starts*:
> first-run friction happens once, and it is the one observation these projects
> can produce that no later session can recover.

- **Verify-the-verify, Tiers 2 and 3 (raised 2026-08-12).** Tier 0 (above) is a
  one-command count; these two need a live bed.
  - **Tier 2 — seeded-defect injection.** Pick 8–10 shipped specs, inject one
    plausible defect each into the build output, run a cold verify blind, score
    catch rate per defect class. Cheap, because the work order already exists:
    306 shipped specs with written acceptance criteria and prescribed failing
    tests. This is mutation testing pointed at a process.
    > **Corrected 2026-08-13.** This item said to "draw the defects from our own
    > escape taxonomy… weight toward operational/runtime, since
    > `defects-view.sh` records that every escaped defect was operational rather
    > than spec-logic." **There is no such taxonomy.** The Tier-0 run found zero
    > recorded escaped defects in the entire corpus; that claim lives only in a
    > header comment in `defects-view.sh` and had been cited here as if it were
    > data. Until Tier 0 is re-run against instrumented projects, **invent the
    > defect classes deliberately and say so** — a made-up taxonomy you label as
    > made-up is honest; a remembered one dressed as evidence is not.
  - **Tier 3 — the independence test.** The claim is not that verify works, it
    is that **independence** is what makes it work. [`PLAYBOOK.md`](PLAYBOOK.md)
    states flatly that "build and verify in one session produces a review that
    finds nothing" — *an untested assertion presented as fact in our own
    documentation*. Run verify twice on 3–5 specs (build-session continuation vs
    cold) and diff the findings. plus-agents gives a third arm free, where the
    implementer is genuinely a different tool rather than a different session.
  - Both design constraints transfer from the **build bake-off** below — it is
    the same harness pointed at the other cycle: **the scorer must not be a
    verifier**, and **record the misses, not just the catches.**

- **DEC-009's derivation aid** (above) — the frame-time metric prompt + escape hatch.
- **#4 — contract-tests-as-guards kit** — a starter kit + named constraints
  (contrast-aa, state-not-color-only, compositor-only-keyframes) that turn subjective
  quality (motion/perf/a11y) into CI guards. A creative/visual project is its natural
  first user.
- **#11 — client-handover artifact + user-vs-contributor docs split → a future DEC**
  (the DEC-011 number went to roadmap structure; client-handover is unwritten and
  will take the next free number when it earns one).
  A deliverable handover to the person you built it for (distinct from the internal
  agent↔agent `HANDOFF-*`). Needs a real external delivery to shape it.
- **Orchestration + framing cost attribution (raised 2026-07-12).** The cost model
  meters only where there's a boundary — the **sub-agent** (`build`/`verify` tokens come
  back in the Agent result; see the comment block in `scripts/cost-audit.sh`). Everything
  in the **main loop** — `frame`/`design`/`ship` plus all cross-spec orchestration — is
  nullable today, and *pre-spec* framing (deciding the stage breakdown before any spec
  exists) has no home at all (no `stage.cost`). Net effect: recorded cost is
  systematically **under-counted**, which quietly corrupts DEC-009's predicted-vs-realized
  loop. Two attribution boundaries:
  - **(a) session boundary** — a dedicated framing/orchestration session, one meter read
    at the end → a coarse `overhead` cost line. Portable; degrades to `null` where there's
    no meter (DEC-005). Manual but honest.
  - **(b) sub-task boundary** — push the work into sub-agents (the *same* trick
    `build`/`verify` already use) and define **orchestration = session total −
    Σ(metered sub-agents)** — the top-level residual you can never sub-task to zero.
    More elegant, but Claude-Code-specific; gate it like `metering_source`.

  Lean: coarse `overhead` bucket first, per-sub-task residual later. **Don't build cold —
  this is N=1.** It co-designs naturally *on the MCP-server project above* (orchestrating
  sub-agents to build it produces exactly this framing+orchestration spend).

  > **Update 2026-08-10 — the handback materially unblocked (b).** Approach (b) was
  > stuck because the residual is only computable when every delegated cycle is
  > metered, and non-Claude agents weren't. The **`handback:` block** (v0.6.28) now
  > yields Σ(delegated cost) for *any* agent, so **orchestration = session total −
  > Σ(handbacks)** is computable outside Claude Code for the first time. Two gaps
  > remain, and the second is the interesting one:
  > 1. Reading the orchestrator's own session total (manual `/cost` — fine).
  > 2. ~~**Pre-spec framing still has nowhere to live.**~~ **✅ Partly closed
  >    v0.6.33 — and the diagnosis above was wrong.** The slot was not missing:
  >    `orchestration_cost:` already existed on the stage template. **Nothing
  >    read it** — the only references anywhere were tests asserting the slot was
  >    *present*. That is the reserved-but-unwired pattern (harvest signal #7)
  >    reappearing in the very thread that named it, and it is why the field was
  >    never filled: a field nothing reads is a field nobody fills. `just roadmap`
  >    now sums and surfaces it per stage, human + `--json`, and stays outside
  >    `cost-audit` (a test asserts the gate's verdict is unchanged). Stage grain
  >    only, as argued: **per-spec attribution of orchestration is a split you
  >    cannot observe**, so any number is invented.
  >
  > What remains is **collection, not schema** — nobody has recorded a real
  > orchestrator session total yet. The incoming projects are the bed: read
  > `/cost` at stage close, paste one entry, let real numbers shape the tooling.

  Touches
  [DEC-002](decisions/DEC-002-cost-convention.md) (cost convention),
  [DEC-004](decisions/DEC-004-subagent-execution-mode.md) (delegated-exec cost
  attribution), [DEC-009](decisions/DEC-009-business-value-metrics.md)
  (predicted-vs-realized). Future home: its own DEC once it recurs.

## Candidate conventions — unearned, watching

- **Cycle prompts as skills (raised 2026-12-28, from DEC-016).** Ship
  `/design SPEC-NNN`, `/build`, `/verify` and `/ship` as Claude Code skills
  that load on demand, in place of pasting from `FIRST_SESSION_PROMPTS.md`.
  Unearned: the whole 9-instance corpus has 8 `Skill` calls, and the one
  repo-local skill (bragfile's `brag-capture`) is a checklist, not a cycle.
  There is no evidence that pasting fails. Watch for a cycle prompt drifting
  between an instance's copy and the template's, which a skill would fix.
- **Toolchain-brief length (raised 2026-12-28, N=1).** irradiance's brief is
  286 lines against the template's 55, and only 18% of diamond-exif's dispatch
  prompts cite its brief at all. A brief long enough to skip is not doing
  DEC-004 rule 5's job. Codify a cap (warn-only in `validate`) if a second
  instance passes ~100 lines.

- **Productization axiom (from the "turn it into an app" discussion, 2026-07-12).**
  When productizing *any* layer, ask *which layer*: **the discipline is the value, not
  the artifact.** Tooling that exposes the **contract** (read / governance / orchestration,
  `--json`, MCP) amplifies adoption; tooling that generates the **content / judgment**
  dissolves the discipline it's meant to enforce. A rule of thumb for every future
  "should we automate this?" call. See DEC-001 Phase 4 above.
- **Repo-level vision + idea parking lot.** The template captures direction well
  *once* an idea is a `PROJ-NNN` brief, but has no home for pre-commitment vision or
  a candidate-idea backlog. A workspace-level `ideas.md` is the **live experiment**;
  fold a convention into the scaffold only if it earns N≥2 across projects.
- **Where do the spec-driven artifacts live? — repo-declutter / artifact storage
  (raised 2026-07-17).** Across many waves, shipped **specs already self-clean** to git
  history (a dogfood survey found bragfile at 6 waves keeps 1 spec file on disk, zany 0),
  but the **DEC log and cold-read corpus grow monotonically** (crustyimg 73 DECs). The
  open, unanswered question: must governance/spec artifacts always live *in* the app repo?
  This collides head-on with the deliberate **"the repo is the app"** axiom
  ([blog](blog/2026-06-02-the-repo-is-the-app.md)) + literal-artifact-as-spec. Two honest
  resolutions, kept strictly separate:
  - **(a) within the axiom — better in-repo cleanup.** Archive completed waves, the
    `decisions/INDEX.md` fix above, sub-template extraction to relieve cold-read cost
    (ties `context-coldread-cost`). This is the template's lane; earn each piece from a
    real project hitting the wall (crustyimg's 73 DECs is one such wall).
  - **(b) departing from the axiom — an external artifact store** that projects into the
    repo on demand. This does **NOT** belong in the template (it breaks the axiom the
    template is built on); it is the natural **second pillar of the helper-app**
    (`~/PSeven/ideas.md` #6 — "own the artifacts so they don't clutter the app repo").
    Do not fold (b) into the template.
- **#14 — scale-tier growth** (informational, from bragfile's scale-recs): AGENTS.md
  cold-read cost at ~40KB, constraint-linting vs honor-system, cross-project
  `depends_on:`. A "what breaks past this scale" list, not current defects. *(The
  `decisions/INDEX.md`-past-~25-DECs item graduated to the buildable backlog above,
  2026-07-17 — crustyimg's 73 DECs made it real.)*

- **Build bake-off — N-version build, and what it really buys (raised 2026-08-10).**
  Run the *same* spec through two or more build agents, verify each independently,
  then pick. The template accidentally already emits the artifact a fair bake-off
  needs: a self-contained work order with testable acceptance criteria and
  prescribed failing tests. Two design constraints, both learned from the existing
  lanes:
  - **Verify must not select.** The moment a verify session picks a winner it is
    invested in that winner and stops being a cold reviewer for it. Verify each
    build independently against the spec; make selection a *separate* step.
  - **Record the losers.** Two builds = two branches, two `## Build Completion`
    blocks, two cost entries, one discard. Throwing the loser away discards the
    actual prize.

  **The prize is not the better build — it's learning which agent is better at
  what.** `spec.agent.tier_map` is currently set once, by judgement, with zero
  evidence behind it; a handful of bake-offs turns it into a *measured* setting
  that compounds across every later spec. It is N× build cost, so it is a **stakes
  tier, not a default** (same shape as the patch lane, pointed the other way).
  Open: where a bake-off is recorded (N `claimed_by` holders on one spec breaks
  the single-holder lease); whether the loser's cost counts toward the spec.
  **Do not build tooling first** — run it by hand on 3–5 high-stakes specs and
  record which agent won and why. grebe (two external agents already configured)
  is the natural first bed.

- **Golden paths + per-language gotchas — the sideways gap (raised 2026-08-10).**
  Two faces of one thing: **gotchas are the anti-pattern list, golden paths the
  pattern list**, and both are per-stack knowledge. What makes this more than
  roadmap #9: `guidance/toolchain-brief.md` is **per-repo and instance-local**,
  but this knowledge wants to be **cross-repo** — the whole point is carrying what
  bragfile learned into grebe. **The template has no instance-to-instance transfer
  mechanism at all.** Everything flows *up* through harvests into the template and
  *down* into new scaffolds; there is no sideways. That absence is the real
  finding.
  - ~~Capture seam that already fits~~ **✅ Shipped v0.6.33 — the seam, not the
    mechanism.** `guidance/signals.yaml` types were all *problems* (`lesson` /
    `process-debt` / `product` / `risk`), with **no type for "this worked so well
    another project should copy it wholesale."** `golden-path` now exists,
    dispositioned at project close, inheriting the ritual unchanged.
    **Be clear about what this does and doesn't do:** it makes the knowledge
    *capturable*, so a close stops discarding it. It does **not** move anything
    sideways between repos — the transfer mechanism is still missing, and that
    remains the real finding. The incoming projects are the first chance to see
    whether captured golden paths are worth transferring at all.
  - **The bar applies harder here, not softer.** A wrong paved road is worse than
    no road, because people follow it. Capture candidates aggressively; promote
    almost nothing. N=3 or it stays a preference.
  - Open: does a golden path live in the template (shipped to every scaffold), in
    a cross-instance store, or only as a harvest note? Ties to the artifact-storage
    question above and to the `instances.md` registry.

- **"One owner per field. No fact is authored in two places." (raised
  2026-08-12) — needs a deliberate call, not a default.** The external source's
  central rule; we do not state it. Three violations surfaced without looking:
  the DEC schema forked between `docs/decisions/` and `variants/*/decisions/`
  (now-tier item 3); two roadmaps that, in DEC-011's own words, "already exist
  and disagree"; and every variant file existing twice (two `AGENTS.md`, two full
  `docs/` trees, two `guidance/` trees).

  **The counter-argument is strong enough to lead with:** all three are
  duplication-by-copy — *one finding wearing three hats*, which makes it N=1, not
  N=3. And the third is not a violation at all: variant duplication is a
  *deliberate* choice (each scaffold must be self-contained after `init` consumes
  `variants/`), so counting it as accidental duplication misreads the design.
  What is left is the DEC schema fork, which is already being fixed on its own
  merits. **Lean: don't codify the axiom.** Note we already apply it correctly
  where it matters — `CLAUDE.md` is a pointer to `AGENTS.md` with a suggested
  symlink — so the instinct exists; it simply doesn't generalize as cleanly as
  the rule implies.

- **Steering-doc split: product / tech / structure (raised 2026-08-12) — below
  bar.** The external source splits steering docs three ways, read first by every
  task. `AGENTS.md` mixes all three — repo purpose (product), stack and
  conventions (tech), work hierarchy and layout (structure) — and signal #14
  already flags its cold-read cost via the standing `context-coldread-cost`
  signal. A build session needs tech + structure and can skip product. **That is
  the shape of the fix when it bites; it has not bitten yet.**

- **Two-tier QA as a named routing principle (raised 2026-08-12) — below bar,
  but the cheapest item here.** The external source separates *mechanical
  linting* (hard-fails: missing sections, broken traceability) from *judgment
  review* ("is this statement actually observable, does this design truly realize
  the spec"). **We have both and have never named the split** — which shows in
  the verify checklist, where "acceptance criteria met? tests pass?" sits beside
  "build reflection answered honestly?" Naming it gives a routing rule for every
  future check: *can a linter decide it → script; needs judgment → prompt.* Costs
  a paragraph; earns itself the first time it stops a judgment call from being
  written as a gate.

- **A completeness check inside verify (raised 2026-08-12) — below bar.** Their
  "completeness checker" is a *role* we should not adopt (see the rejected list),
  but the question is one verify never asks. **"What is missing?" is a different
  question from "is this correct?"** A line in the verify prompt, not an agent.

- **Extend the design-time probe to visual/interaction surfaces (raised
  2026-08-12) — below bar.** Their UX artifact is "explored as runnable
  components and approved before it is built" — which is `AGENTS.md` §12's
  design-time probe, pointed at pixels. Ties to harvest signal #4
  (contract-tests-as-guards, from zany inventing CI guards for motion/contrast/
  perf). Not a new artifact; a one-line extension of an existing rule, when a
  visual project turns up.

- **Instance registration has no trigger (raised 2026-08-10) — parked, owner
  sees no value now.** Nothing registers a new instance in
  [`instances.md`](harvests/instances.md): no script or recipe touches it, and
  every row currently there was added retroactively in one bulk pass. The
  structural reason it will keep happening is that **registration belongs in the
  template repo, but the event that should trigger it — scaffolding a project —
  happens in a different repo**, where nothing prompts you. Cheap fix if it ever
  earns its way in: `just init` / `just fresh-start` already knows the repo name,
  variant and template version at exactly the right moment, so it could print a
  paste-ready registry row (it can't edit the template repo, but it can hand you
  the line).

  **Deliberately not built.** Asked 2026-08-10; the owner's answer was "I don't
  see the value right now." Record that as evidence, not as a deferral — the
  Discipline column in `instances.md` was *removed* on exactly this signal
  (nobody could fill it, so it was noise). A registry maintained in bulk every
  few months may simply be good enough for a handful of instances; the prompt
  only earns itself if a harvest is ever actually blocked by a missing row.

- **Clone-per-agent — asked and answered (2026-08-10): no.** When several coding
  agents work one repo, isolate with **`git worktree`, not clones**. The rule:
  **the code can be isolated; the record must not be.** A clone forks the memory —
  a spec's cost lands in one copy and its `DEC-*` in another, `signals.yaml`
  diverges — which destroys the one thing the template exists to protect. Recorded
  here so the question doesn't get re-asked; it strengthens the case for
  [DEC-004](decisions/DEC-004-subagent-execution-mode.md) Phase 3 rather than
  competing with it. If the real need is *different instructions per agent*, that
  is a `guidance/agents/<name>.md` the handoff links (sibling of the toolchain
  brief), not a repo fork.

**External comparison, 2026-11-08 — ByteByteGo's "How to Build Software You Can
Trust".** A map of XP practice (Kent Beck) applied to trust and AI-assisted work.
The template matched or went past it on evidence, agent contracts, estimates and
review. The three gaps below had no equivalent here. A fourth, measuring outcomes
from outside the builder, sits under DEC-009 above. The open question for each is
*whether* and *how* to layer it in, not a commitment to build it.

- **Product stage awareness: Explore / Expand / Extract (raised 2026-11-08) —
  below bar, needs a real project.** Beck's 3X model says the right amount of
  rigor depends on the product's stage: explore cheaply, expand to prove value,
  extract for dependable operation. The template has the Explore end (the spike
  lane, DEC-012) and the Extract end (the release spec, DEC-006; the patch lane,
  DEC-003). But a **project** gets the same full design→build→verify→ship cycle
  whether it is a first experiment or a mature product, and nothing records which
  stage it is in. DEC-009 already reaches for this twice: "value tracks stakes,
  not size", and its open question on an "exploratory" escape hatch.
  - Possible shape: a project-level `phase: explore | expand | extract`, read by
    `status`/`dash`, which *advises* how much ceremony fits. It warns and never
    gates, per "warn by default".
  - Open: is the stage a property of the project or of the whole repo/app? Does
    it change mid-project, and who decides? Would it ever relax verify, or only
    change what verify looks for?
  - Earn it: at the next project's frame, ask which stage it is in, and note at
    close whether the full cycle was the right weight.

- **Separate structure changes from behavior changes, Tidy First (raised
  2026-11-08) — checked against the specs: Tidy First is N=1 (below bar); a
  narrower convention is at N=3.** Beck: never mix a change in how code is
  arranged with a change in what it does, in one step. `AGENTS.md` does not say
  this anywhere. The first draft of this entry claimed N=3 from brag summaries.
  Reading the specs' design-time Goal, Acceptance Criteria, Failing Tests and
  Non-Goals sections did not hold that up:
  - **irradiance SPEC-048 (demosaic fast path): pure structure, from design.**
    Goal: "the arithmetic is unchanged, so the output is bit-identical".
    Acceptance requires "no public API change"; Non-Goals forbid any change to
    the kernel or output bytes. Counts.
  - **irradiance SPEC-049: mixed by design.** Its Goal names "two
    output-preserving changes": a memory fuse (structure) *and* a new public
    `develop_color_f32_into` (new behavior, additive). Tidy First would make
    these two specs. It is also the spec whose first build slowed demosaic ~2.8×
    and cost ~2× SPEC-048. That regression was in the fuse half, though, not
    caused by the mixing, so it is not a paired-opposing case. Does not count.
  - **diamond-exif SPEC-018: mixed spec, but a deliberate refactor split.** It
    adds new API (`ReportBuilder`, `Format`, `render`) while rerouting the
    one-shot renderers through it. Its Context says it was "split out of
    SPEC-016 so the binary's spec does not carry a refactor of the renderers".
    That is Tidy First's preparatory refactor at spec level, even though the
    spec itself is not pure structure. Half a count.
  - **So: don't codify Tidy First yet.** Watch for the split being made (or
    missed) at design in the next projects.

  **What *is* at N=3: the equivalence proof as the acceptance test for
  output-preserving changes.** All three specs name a byte-for-byte equivalence
  test at design: `interior_fast_path_matches_the_reference_demosaic` (048),
  `fused_develop_color_is_byte_identical_to_the_reference` (049), and
  `builder_equals_the_one_shot_*` with a fuzz guard (018). Each also requires
  the existing goldens to pass unchanged. That is the same outcome three times
  across two projects. It holds whether or not the spec also adds behavior,
  because it covers the part that must not change.
  - **The template seam it exposes:** the spec template's `## Failing Tests`
    assumes red→green. SPEC-048 had to explain itself in prose: "because the
    change is output-invariant, the test is an equivalence/invariance gate
    rather than a red→green feature test." That is the missing **refactor** step
    of red→green→refactor; §12 never names it.
  - **Possible shape, smallest first:** (1) one paragraph in §12 and the spec
    template's Failing Tests guidance: when a change must preserve output, the
    failing test is an equivalence gate (new output == reference output, plus
    goldens unchanged). (2) A verify-checklist line: for a claimed
    output-preserving change, was the equivalence gate shown to fail on a
    planted difference? All three specs did this (adversarial mutations, plants).
    (3) Only if (1) gets skipped: a `change_kind: structure | behavior | mixed`
    field with a reader in `dash`.
  - Both variants, and coverage in `test.sh` if any field or reader lands.

- **Small, reversible steps (raised 2026-11-08) — below bar, two halves.** No
  section of `AGENTS.md` talks about reversibility; the only related rule is
  rollback in the release pre-flight (DEC-006).
  - **Small:** the XL/XXL "split it" warning works on the size *predicted* at
    design. Nothing reacts to a spec that turns out large. irradiance SPEC-049
    was reported at ~60M tokens over 4 sessions, and its first build slowed
    demosaic ~2.8× before a revision. `just calibration` has the data to flag
    this once enough specs ship. A ship-time advisory when actual size beats the
    expected size by two steps is the cheapest form.
  - **Reversible:** design never asks "how would we undo this?". Harvest signal
    #6 (2026-07-06) is related: it wants the mechanical-prep / irreversible-cut
    split made first-class for releases. Possible shape: one design question,
    asked only when a spec touches a one-way door (data migration, public API,
    published artifact, tag). A prompt line, not a field.
  - Cost caveat: the token figures above come from brag and mix metering
    regimes. Use them as direction, not as numbers to cite.

**External comparison, 2026-11-08 — [minimumcd.org](https://minimumcd.org).** The
minimum practices for continuous delivery, plus its "Agentic CD" page: extra
rules for agent-written code. Pages read: home, practices index, trunk-based
development, definition of deployable, FAQ, Agentic CD. The metrics, rollback and
anti-pattern pages were not read.

**Where we already match.** The template already meets six of Agentic CD's eight
rules, mostly by construction: human-owned intent (brief → stage → spec), intent
and architecture versioned with the change ("the repo is the app"), behavior
specified apart from the code (failing tests written at design), consistency
checked (cold verify + `decisions-audit --changed`), written constraints
(`constraints.yaml`), and agents not promoting their own work (separate verify
session; release sessions stop before the tag). Two caveats: consistency is
checked by an agent's judgment rather than enforced by the pipeline, and
constraints are honor-system (see #14). Its anti-patterns "rubber-stamping AI
code" and "high coverage, weak tests" are already countered in instances by
red-proof CI jobs (irradiance) and mutants shown red (diamond-exif). Its line
"continuous delivery is not continuous deployment; deploy is not release" matches
the separate release spec (DEC-006).

The gaps, cheapest first:

- **Stop the line when main is red (raised 2026-11-08) — below bar, but
  costs one paragraph.** minimumcd: all feature work stops while the main
  pipeline is red. Agentic CD rule 8: while red, agents may only make changes that
  restore health. `AGENTS.md` says nothing about a red main. Possible shape: one
  rule in §13 (the next spec is the repair, not new work), and an advisory in
  `status` *only if* it can read CI state without a new dependency. A prompt rule
  first; tooling only if the rule gets skipped.

- **Merge order: build reaches main before verify (raised 2026-11-08) — checked,
  needs a decision.** In irradiance the build PR merges to `main` before the
  verify PR: #137 → #138 (SPEC-047), #142 → #143 (SPEC-048), #147 → #148
  (SPEC-049). For SPEC-049 the build with the ~2.8× demosaic slowdown sat on
  `main` for ~14 minutes before the follow-up fixed it. Under minimumcd, the
  merge to trunk is where the deployable verdict happens, so verify would gate
  the merge rather than follow it. This is the most consequential finding here.
  - Two honest options: (a) verify approves the build PR before it merges, so
    the verify record rides in the same PR or as a required review; or (b) keep
    merge-then-verify but say so explicitly, and never cut a release from a
    commit whose spec is unverified.
  - Open: is this an irradiance habit or the template's default? Check whether
    the other plus-agents instances (diamond-exif, grebe) and the claude-only
    ones do the same before deciding.

- **Definition of deployable, automated (raised 2026-11-08) — below bar; an
  instance already built it.** minimumcd: the pipeline's verdict on readiness is
  final; checks are automated, identical across environments, and fail fast.
  The scaffolded `ci.yml` gates only process records (cost audit, `validate`,
  decisions index) and leaves app checks as "add per stack". Release readiness
  is a checklist a person ticks in the release spec. irradiance grew its own:
  ~318 lines covering fmt, clippy, tests, fuzz smoke, MSRV, license policy, and
  red-proof jobs that must fail.
  - Possible shape: a "definition of deployable" comment block in the
    scaffolded `ci.yml` naming the categories (security, functionality,
    performance, reliability, code quality), and a release pre-flight rule that
    each item names the CI job proving it wherever one can. This is the
    "two-tier QA" routing rule above applied to releases: if a script can
    decide it, it belongs in CI.
  - Candidate golden path: **red-proof jobs** (a CI job that plants a known-bad
    change and must go red). Count instances that have them before promoting.

- **DORA-style health metrics from existing fields (raised 2026-11-08) —
  buildable, a reader over data we already have.** minimumcd uses lead time,
  change failure rate and time to restore as diagnostics, and its nav names
  "DORA metrics as improvement goals" as an anti-pattern. Every input exists:
  `created_at` → `shipped_at` (lead time), patches against shipped specs (change
  failure), the defects view (what escaped). A read-only `dash` lens needs no new
  field, which satisfies "ship the reader with the field" in the easy direction.
  It is also the first concrete step on the reliability half of DEC-009's
  outside-outcome gap above. Advisory only, never a target: warn by default.
  - Caveat: a spec is not a deploy. Decide whether "deployment frequency"
    means specs shipped or releases cut before naming anything after DORA.
  - **First measurement, 2026-11-08, via the sdt-warehouse (`wh`, 9
    instances).** Prototype numbers, not a baseline. diamond-exif and bragfile
    were not fast-forwarded, so theirs may be slightly stale.
    - *Lead time, spec created → shipped:* median 0 days in zany (104 specs),
      crustyimg (141), irradiance (26); 1 day in bragfile (79). p90 ≤ 5 days
      everywhere, max 53 (crustyimg). This is design → ship, not DORA's
      commit → production.
    - *Ship → release* (next git tag after a spec ships), the closer match to
      DORA lead time: crustyimg median 9.5 days (14 tags, median gap between
      tags 1 day), bragfile 1 day (10 tags), irradiance 32.5 days (2 tags, 10
      of 44 shipped specs not yet released). This needs git tags joined in,
      which `wh` does not have yet; it came from a one-off script. zany has no
      tags but is a live site, so "no tags" is not "no deploys".
    - *Change failure / time to restore:* **cannot be measured.** Only 9
      patches exist and none carry `created_at`/`shipped_at` or a link to the
      spec they fix. Making them measurable is a template change: date patches
      and name the fixed spec, and ship the reader with the field. irradiance
      PATCH-001 ("CI has been red for four specs") is direct evidence for the
      stop-the-line gap above.
    - *Quality caught before trunk:* verify first-pass approval runs 43/44
      (irradiance), 13/17 (diamond-exif), 1/5 (grebe). Rework (shipped specs
      with >1 build or verify session) runs crustyimg 13%, irradiance 11%,
      diamond-exif 29%. zany's 0% likely reflects how its cost sessions were
      recorded, not clean work.
    - *Beyond DORA, also worth a lens:* estimates miss in one direction only
      (irradiance: 8 of 44 larger than expected, 0 smaller); stale work in
      flight (grebe 10 of 15 specs open; bragfile 6 open, nothing shipped
      since August); stage cycle-time outliers (median 0.5–2 days, but 65 days
      in crustyimg and 73 in irradiance).
    - Where it lives: the warehouse is where these are tried first. Only the
      lenses that keep getting used move into `dash`, per its own "promote what
      proves useful" rule.

- **One path to production (raised 2026-11-08) — one checklist line.**
  minimumcd: every deploy goes through the pipeline, no deploys from a local
  machine, artifacts immutable after build, rollback on demand. DEC-008
  (provenance) and the release spec's rollback item cover most of it. The release
  pre-flight never asks whether the published artifact was built by CI or on a
  laptop. Add the question; whether each instance can answer "CI" is itself the
  finding.

- **Small batches — measured, looks fine (2026-11-08).** irradiance's last 80
  merged PRs: median ~13 minutes open → merge, p90 ~2.3 h, 2 open over a day.
  That measures PR open time, not branch age, so it understates branch life; but
  nothing suggests long-lived branches. Not a gap; recorded so it isn't
  re-measured. (minimumcd's bar: integrate at least daily, branches under a day,
  Agentic CD work increments of two days or less.)

- **Decision rights: what the agent may decide alone (raised 2026-11-24, AIUP)
  — unearned.** AIUP ships an optional `docs/architecture/decision-rights.md`
  with three lists: what the agent decides alone, what it asks about first,
  and what it never decides. Departing from an ADR is always a question for a
  human. **We have no equivalent:** `AGENTS.md` says nothing about agent
  autonomy (grep, 2026-11-24). It is the only idea in that comparison with no
  counterpart here, and it fits "warn, don't refuse", since it routes a
  question and gates nothing. **Bar not met.** Before building, count the
  corpus: build reflections and verify punch lists where the agent made a
  call the human later reversed, or where the agent stopped to ask about
  something the human considered obviously its call. Both directions matter,
  which makes this an N=2 paired-opposing candidate if both turn up.

- **Blocking open questions (raised 2026-11-24, AIUP) — below bar.** AIUP
  keeps `docs/open_questions.md` (`OQ-*`). A question marked blocking stops
  that use case, and the agent is told never to guess. We have
  `guidance/questions.yaml`, but no spec references it and nothing blocks on
  it. The cheap version is an optional `references.questions:` on a spec, with
  `validate` warning when a referenced question is still `open` at ship. **Ship
  the reader with the field**, or don't add the field.

## Parked with a note — ContextCore alignment (2026-08-13)

Two threads, deliberately deferred. Recorded so they aren't rediscovered:

- **[`CONTEXTCORE_ALIGNMENT.md`](../variants/claude-only/docs/CONTEXTCORE_ALIGNMENT.md)
  is stale.** It documents the namespaces we borrow as of an early read.
  A fetch on 2026-08-13 found ContextCore's registry now carries **eight** —
  `task` · `sprint` · `project` · `business` · `agent` · `insight` · `guidance` ·
  `handoff`. DEC-002's own verification note (2026-06-18) recorded "only
  agent/project/sprint/task", so **it grew underneath us and nothing checks**.
  Also: their `insight.type` includes **`blocker`**, which our enum lacks, while
  `recommendation`/`observation` may be ours rather than theirs — so the two
  enums have quietly drifted in *both* directions. Re-read and refresh the
  alignment doc before relying on it again.
- **`status:` and `deciders:` are the real upstream candidates**, not
  `architecture`. Neither appears in ContextCore's insight namespace, and
  `deciders` solves a *general* problem for any agent-observability convention:
  you cannot otherwise tell a human decision from an agent one. This is
  [DEC-002](decisions/DEC-002-cost-convention.md)'s sibling and can reuse the
  drafting prompt in its appendix. **Do not propose `architecture`** — we
  concluded it is a category error (see now-tier item 3); proposing it would
  export a mistake upstream.

## Now-tier, added 2026-08-13 — nobody knows which instance has what

> **⚠ Reframed 2026-08-13 (same day), and the first framing was wrong.** This
> item was written as *"instances freeze at scaffold time; there is no update
> path."* **False** — the owner has repeatedly hand-ported scripts between
> repos with Claude Code (`lifetime-report` went template → crustyimg → zany),
> and that works fine. Corrected by a script-by-script scan:
>
> | Instance | Template scripts present | Notably missing |
> |---|---|---|
> | standup | 29 / 45 | `defects-view`, `calibration`, `decisions-index` |
> | zany-animal-slots | 19 / 45 | `defects-view`, `calibration`, `validate`-era views |
> | crustyimg | 17 / 45 | `defects-view`, `dash`, `validate` |
> | rspeed | 13 / 45 | `lifetime-report`, `cost-audit`, `validate` |
> | bragfile000 | 10 / 45 | **every gate** — `validate`, `cost-audit`, `decisions-audit`, `test` |
>
> **The real finding is the selection bias, not the absence of a mechanism.**
> You port what you need *today*. That is rational every single time, and in
> aggregate it systematically strands the **cross-cutting analytical tooling** —
> the readers whose entire value is being present in every repo at once, which
> is precisely the value that never feels urgent in any one repo. `defects-view`
> is in **zero** instances for exactly this reason, and that is why the Tier-0
> study had nothing to read.
>
> This is **reserve-then-strand at the distribution layer**: not a field with no
> reader, but a reader with no distribution. Same pathology, one level up.
>
> It also explains bragfile000's zero cost data. It has no `cost-audit`, no
> `validate`, no `test` — the discipline did not lapse; nothing was ever there
> to enforce it. Its 72 shipped specs are uncosted structurally, not carelessly.
>
> **So the fix is much cheaper than an update mechanism.** Hand-porting already
> works. What is missing is *knowing what is where*: a capability diff — which
> instances lack which scripts — turns an invisible gap into a two-line answer.
> Everything below still stands, but rung one is now clearly the whole job.

## Now-tier, added 2026-08-13 — no update path to existing instances (superseded framing, kept for the record)

**Raised by the Tier-0 run, which could not proceed because of it.** An instance
is scaffolded once and then frozen: `just init` copies a variant to the root and
deletes `variants/`, and **nothing afterwards ever pulls template improvements
in**. Evidence, from a disk scan of all 7 live instances:

| Instance | Template version | Has `defects-view.sh`? | Has Q4 in its spec template? |
|---|---|---|---|
| bragfile000 | no `VERSION` file at all | no | **no** |
| crustyimg | no `VERSION` file at all | no | **no** |
| zany-animal-slots | no `VERSION` file at all | no | **no** |
| standup | v0.6.12 | no | yes |
| *(template today)* | v0.6.33 | yes | yes |

Three instances predate the `VERSION` file entirely. The newest is 21 patch
versions behind. **Every improvement in this file's shipped-log reaches new
scaffolds only** — which quietly halves the value of template work, because the
repos with the most accumulated data are the ones that can never use it.

This is not the "instance-to-instance transfer" gap (that is sideways). This is
the **downward** path failing after the first copy, which is more surprising:
the template's whole delivery model assumes scaffolding is a one-time event and
never says what happens next.

Shape of a fix, cheapest first — **do not build past the first one yet**:
- **Say the version out loud.** `just status` (or `template-version`) warns when
  the instance's `VERSION` is behind the template it came from. Requires knowing
  the upstream version, so probably a recorded remote + a manual check. Cheap,
  honest, and turns an invisible gap into a visible one.
- **A documented manual update recipe** — which files are safe to re-copy
  (`scripts/`, `justfile`) versus which are yours forever (`AGENTS.md`,
  `guidance/`, `projects/`). The split already exists in the `app.just`
  convention; it has just never been written down for updates.
- **`just template-update`** — later, and only if the manual recipe proves it
  earns automation. It has to survive local edits to shipped files, which is the
  hard part and the reason not to start here.

Open, and a real question: **is freezing actually wrong?** A frozen instance is
reproducible and never breaks under you. The cost is only visible when the
template gains a *reader* for data the instance already holds — which is exactly
what happened here. That may be a narrow enough case to solve with the warning
alone.

## Now-tier, added 2026-11-05 — a Go `sdt` binary, built incrementally

**Decided in [DEC-014](decisions/DEC-014-go-sdt-binary.md).** The 2026-11 harvest
found bash cannot reliably read the front-matter format (irradiance added Ruby
and python3 to do it), and instances never receive template fixes. One optional
Go binary answers both: real YAML handling, and `brew upgrade` as the update
channel. It is **not** a rewrite of `scripts/`; commands move over only when bash
is shown failing at them.

Order:
1. **Batch 2 (bash, now):** optional Ruby parse in `validate` with a bash
   fallback; `validate` in the template's CI. This sets up the fallback chain
   `sdt` → `ruby` → bash that the binary will plug into.
2. **First `sdt` spec:** `sdt validate`, `sdt fm get|set` (comment-preserving),
   `sdt template-update`. Settle DEC-014's open questions first (source
   location, version coupling, YAML library).
3. **`sdt mcp serve`**, reusing brag's MCP patterns, once the CLI commands are
   stable. Update `CONTEXTCORE_ALIGNMENT.md` in the same change.
4. Everything else stays in bash until a harvest says otherwise.

This supersedes the "documented manual update recipe → `just template-update`"
sequence in the 2026-08-13 update-path entry above: the update channel becomes
an `sdt` command.

> **Amended 2026-11-09:** the update channel shipped in bash first, as
> `just template-update` (v0.6.49; DEC-014 amendment). On a dry run, four of
> the five instances with a `VERSION` file conflict in `_lib.sh` (1–3 hunks),
> which holds back their script updates until that is resolved. skillport
> updates completely after one `--take`. The four instances with no `VERSION`
> (bragfile, crustyimg, zany, rspeed) get a comparison only.

## Now-tier, added 2026-11-22 — the contract doc has no reader

**Provenance: external comparison (OpenSpec v2.1.1) read against the corpus.**
OpenSpec's one durable idea is unchanged since its first release: a
**living spec of current behavior** (`openspec/specs/<domain>/spec.md`,
`Requirement: … SHALL` + Scenarios). Every change carries ADDED / MODIFIED /
REMOVED deltas against it, and `archive` merges them back. We never adopted it.
The corpus says our instances rebuilt it anyway, by hand.

**The gap.** Both variants ship `docs/api-contract.md` as a 48-line stub.
Nothing reads it: no script, no line in `AGENTS.md`, no section in the spec
template, no ritual at verify or ship. It is a field with no reader, the
repo's most recurring defect (see CLAUDE.md, "ship the reader with the field").

**What instances did with it** (warehouse + `git log`, 2026-11-22, 546 specs /
496 shipped across 10 instances):

| Instance | Durable behavior record | Size | Commits | Specs citing it |
|---|---|---|---|---|
| crustyimg | `docs/api-contract.md` | 746 lines | 64 | 162 |
| bragfile000 | `docs/api-contract.md` | 1,544 lines | 51 | 79 |
| irradiance | `docs/oracle-contract.md` | 292 lines | 8 | — |
| zany | 10 × `*.contract.test.ts` (api-contract left a 13-line stub) | — | — | — |
| diamond-exif | 9 × `fuzz/shared/*_invariants.rs` (api-contract left a stub) | — | — | — |

Every instance with more than ~30 specs built a durable record of current
behavior, in one of two forms: **prose contract** (N=3) or **executable
invariants** (N=2). That clears the codification bar either way. Instances
under ~20 specs (rspeed, grebe, standup, skillport) kept it small (40–144
lines, at most 2 commits), which is the expected shape: the need arrives with surface area.

**Why the hand-built version is not enough.** crustyimg's late bug specs are
almost all **cross-command invariants**, not local defects: SPEC-113 "`optimize`
never silently grows a pinned same-format output", SPEC-115 "never passes
through bytes it cannot name", SPEC-126 "`apply` and `build` agree on output
format", SPEC-149 "No flag is accepted and ignored". SPEC-113 names the
mechanism itself: *"the guarantee and the reporting both exist; the pinned path
simply never reaches them."* The contract is organized per command, so a
guarantee written under one command is never checked against the others. A
delta step at ship time is what forces that question. (Reading: titles of all
45 `type: bug` specs + one full body. Not yet a classification. Run that
before building.)

**Proposal, warn-only throughout:**

1. **A `## Contract changes` section in the spec template.** Optional. Lists
   what the spec adds, changes or removes in the contract, or `none`. Same
   vocabulary as OpenSpec's deltas, without the merge machinery: the agent edits
   the contract directly in the build.
2. **The reader, in the same change.** At `ship` (and in `validate`): a spec
   whose section claims a change but whose diff does not touch the contract
   file (or a `*contract*` / `*invariant*` test) gets a warning. A spec that
   omits the section gets nothing. Never refuse; the missing thing is not the
   failure this ritual exists to prevent.
3. **An `## Invariants` section in the `api-contract.md` stub**, for
   guarantees that cut across commands. This is the slot the crustyimg bug
   wave had nowhere to go. Point at executable invariants as an equal
   alternative, since two instances chose that form.
4. **`AGENTS.md` verify step**: read the contract's invariants against the
   spec's surface. One line, both variants.

**Assert in `test.sh`:** the warning fires on a claimed-but-untouched contract,
stays silent on `none`, stays silent when only a `*.contract.test.*` file
changed. Assert on the warning, not on the section's presence.

**Also, while here:** `variants/claude-plus-agents/GETTING_STARTED.md:263`
says "Want multiple implementers in parallel → consider OpenSpec". The corpus
does not support it: parallelism was never the constraint, contract drift was.
Drop the line when this lands.

**Not borrowed from OpenSpec, and why** (see also *Explicitly rejected* below):
custom workflow schemas, stores and worksets (beta), the 30-tool skill
installer. DEC-015 and DEC-005 already cover what we need. One smaller idea
is worth a separate look later: OpenSpec's `instructions <artifact> --json`
(an agent asks "what does this step need for this change?") is a cheap
extension of DEC-001.

> **Amended 2026-12-02 — the reader above only catches changes someone
> declared** (provenance: Alessandro Sabatelli, "Pinky swear",
> puterlab.com/blog/pinky-swear, 2026-11-29, read against this item). The post
> describes the same artifact: user-visible promises with permanent IDs and
> Given/When/Then, where a change keeps every promise or edits it in the same
> commit. It adds a **witness**: a model reviewer on every pull request.
>
> **The gap it exposes in item 2.** The ship-time warning fires when a spec
> *claims* a contract change and its diff does not touch the contract. That
> catches a declared change that wasn't written down. It cannot catch the class
> this item was raised for: a guarantee broken by a change that never mentions
> it. SPEC-113 ("the pinned path simply never reaches them") is that class. Keep
> item 2, because it is cheap and deterministic, but it is not the reader that
> addresses the crustyimg bug wave.
>
> **What to take, warn-only throughout:**
>
> 5. **Verify check 9 in `AGENTS.md`, both variants, replacing item 4's one
>    line.** For each contract rule this spec's surface could affect, start
>    where the rule starts (the command's entry point, the input boundary) and
>    read down through the code it depends on: callers, init order, what
>    registers when. Do not stop at the diff. Then ask whether the rule's
>    Then is still true. The post's second planted bug is the argument: a
>    removed notify call in reload code broke a boot promise through init
>    order, and the diff touched no boot code. Doing this inside verify, not in
>    a new CI job, keeps it in the metered cycle and adds no dependency.
> 6. **"Broken" requires a named path.** A rule counts as broken only if the
>    verifier can name the code path that makes its Then false. It is the rule
>    that keeps a model check from crying wolf, and it fits "warn by default".
>    A false alarm is a spec bug: tighten the rule.
> 7. **A quiet check shows its work.** The verifier lists every rule it
>    checked, kept or broken, in the verify handback, so "no findings" is
>    tellable apart from "never looked".
> 8. **The rule shape for the `## Invariants` stub in item 3:** a permanent ID
>    (`AREA-N`, never reused; retired rules stay, struck through, with date and
>    reason), Given/When/Then (a "never" rule has no When), a `Status:` and a
>    `Check:` naming the test or drill that proves it, or `none`. Statuses:
>    `true on main`, `broken (#issue)`, `untested` (code exists, nothing
>    proves it), `not built`. The post's device spec adds `true on main, not
>    deployed` and `live` (checked on the device, dated): merged is not
>    running. Offer those two for instances with a runtime that outlives a
>    merge, and tie them to DEC-006's pre-flight, not a new ritual.
> 9. **Cite rule IDs in commits and specs.** This is the contract→code edge
>    the RTM's Phase 3 lacks, and it costs nothing.
> 10. **Bootstrap from existing code.** An instance with a hand-built contract
>    (crustyimg, bragfile000) gets an agent pass that rewrites it into rule
>    shape, with every rule starting as `untested` unless a named check proves
>    it. The post's own device spec was under half verified on the day it was
>    written, and writing it caught a privacy bug. An honest map is useful
>    before anything enforces it.
>
> **Assert in `test.sh`:** item 2's assertions are unchanged. Items 5–7 are
> prose in `AGENTS.md`, and the suite cannot check a model's reading. Assert
> only that both variants carry the verify line (variant parity), and say
> plainly that this is a presence check on instructions, not a reader.
>
> **Not taken:** a template-shipped GitHub Action that runs a model on every
> PR (a dependency and a per-PR cost outside the metered cycles; an instance
> can add one); CODEOWNERS on the spec (solo builders, the same reason as
> AIUP's business-review gate); "observable to a user only" as a hard rule
> (crustyimg's invariants are CLI-contract level and are the evidence for this
> item; keep it as advice).
>
> **Still open before building:** the classification of crustyimg's 45
> `type: bug` specs that this item already asks for. The post is N=1 outside
> evidence. It changes how to build the reader, not whether the item has met
> the bar. The instances already show that.

## Now-tier, added 2026-12-28 — delegated agents get no tool configuration

**Decided as proposed in [DEC-016](decisions/DEC-016-harness-native-delegation.md);
the evidence table and method are there.** Provenance: main and `subagents/`
transcripts from all 9 instances, mined 2026-12-28. The template ships no
`.claude/` directory, so every DEC-004 rule reaches a delegated agent only if
the orchestrator retypes it into the prompt. The counts show where that fails.

**Phase 1, buildable now (prose plus one ignore line, both variants):**

1. **Scratch goes in a git-ignored `.scratch/` in the worktree.** Add it to
   `AGENTS.md` "During build", `_templates/handoff.md` and `.gitignore`.
   Evidence: 451 worktree-isolation refusals in diamond-exif, from 140
   prompts that pointed at `/private/tmp`, plus 9 in crustyimg. That is N=2
   instances with the same outcome, and one of them has volume.
2. **Rule 6: wait with `run_in_background` + `Monitor`, never `sleep`.** More
   than 30 blocked polls across 3 instances (N=3).
3. **DEC-004 amendments:** Phase 3 retired in favour of `isolation:
   "worktree"`; rule 2 becomes "isolated or sequential".
4. **Handback wording for Claude sub-agents:** the orchestrator copies
   `tokens_total` from the `Agent` result, `basis: agent-result`. This
   corrects the doc to match 244 of 245 diamond-exif handbacks.

**Assert in `test.sh`:** `.scratch/` is ignored in a scaffolded repo
(`git check-ignore`); both variants carry the rule-6 line (parity, which is a
presence check on instructions, said plainly).

**Phase 2 (field names checked against the Claude Code docs 2026-12-28; see
DEC-016 open questions 1–2):**

5. **`.claude/agents/`**: `implementer`, `reviewer-correctness`,
   `reviewer-design`, `qa-close`, built from the existing briefs. Reviewers
   get no `Edit`/`Write` tool; they keep Bash, which can still write files,
   so the briefs must not claim more than that. `model:` takes the
   `tier_map` id as is; `implementer` sets `isolation: worktree`.
6. **The reader:** `validate` warns when an agent's `model:` disagrees with
   `tier_map`. Evidence for rule 3 slipping: bragfile set it on 0 of 52 calls,
   crustyimg on 21 of 52, and irradiance's 2026-08-18 mismatch.
7. **A baseline `.claude/settings.json`** (`just *`, read-only git, the
   instance's test command filled in at `init`; nothing that pushes). It is
   instance-owned after the first copy. Evidence: 111–182 ad-hoc allow rules
   per active instance.

**Phase 3:** a `SubagentStop` hook or `just reconcile SPEC-NNN` that runs
rule 1's `git log` / `git ls-remote` / `handback-sync --check` and warns.
DEC-004 rejected a wrapper as low-value; the reconcile habit's track record
reopens that, but build it last.

**Not in this item:**
- `sdt mcp serve` stays at step 3 of the DEC-014 sequence above. Typed tools
  would let agents stop parsing hook-truncated Bash output, which is one
  more reason for it, not a reason to reorder.
- Cycle prompts as skills (`/design`, `/build`, `/verify`, `/ship`): see
  *Candidate conventions*. There are 8 skill calls in the whole corpus, so it
  is unearned.
- A toolchain-brief length cap: N=1 (irradiance at 286 lines). Watch it.

## Explicitly rejected — recorded so it isn't re-asked

From the 2026-08-12 external comparison. *(This section is itself the evidence
for now-tier item 3's `status: rejected` — a rejected decision currently has
nowhere to live but prose in this file.)*

- **Adopting ADRs alongside DECs.** DEC is a structural *superset*: every Nygard
  element, plus `confidence` (wired to three gates), plus `affected_scope` +
  `--changed` (which solves the actual ADR failure mode — records nobody
  re-reads), plus supersession-graph linting. The only missing element is
  `status`, which item 3 adds. **Two decision logs is strictly worse than one.**
- **Immutable decision records.** The external source's own history is the
  argument against: reversing one platform choice took ADR-005, 008 *and* 009.
  Our supersession model does it in one record and tells you how confident
  anyone was.
- **Role-based agent personas** (product owner / spec author / tech lead / task
  generator / reviewer / completeness checker). **Independence is bought with the
  session boundary, not the persona** — personas sharing a context window do not
  produce a cold reader. `claude-plus-agents` is the honest version of this idea
  and is about to get its first real evidence.
- **A six-artifact pre-code pipeline.** Their day-13 / 41,000-words-before-first-code
  against our same-day-or-next-day first ship across three projects. They name the
  cost themselves — five domains fully specified with zero code, and the decay
  risk stated outright: *"a spec written months before its code can be quietly
  wrong by the time anyone implements it."* [`PLAYBOOK.md`](PLAYBOOK.md) Phase 1
  already forbids this.
- **Adopting OpenSpec** (re-checked 2026-11-22, against v2.1.1). It covers the
  change-to-living-spec loop and nothing above it: no project / stage / thesis,
  cost, provenance, verify verdict, DECs, spikes or patches. It is also a Node 22
  tool with breaking renames twice in ten months (`/opsx:*` → skills in v2.0),
  against our zero-dependency bash 3.2 constraint. Running both would mean two
  systems. Its one load-bearing idea is taken on its own terms in the
  2026-11-22 now-tier item above.
- **Adopting AIUP, the AI Unified Process** (unifiedprocess.ai, read
  2026-11-24; site pages and GitHub org only, plugin source not read). It is a
  requirements method: RUP's four phases, use cases as the unit of work,
  Apache-2.0 Claude Code plugins split by stack layer (mostly Java/Vaadin),
  with a paid Studio, book and workshops. It complements this template more
  than it competes: it has no cost, harvest, retrospective or cross-project
  learning loop, and we have nothing about the content of requirements. Not
  borrowed: **the pre-code artifact set** (vision, requirements, glossary,
  entity model, use-case diagram, BPMN), which is the same shape as the
  rejected six-artifact pipeline above; **layer plugins**, which conflict with
  zero dependencies and any stack; and **business-reader use cases with a
  business-review gate**, since our instances are solo builders with no
  stakeholder to review. Its living spec reconciled in place makes it the
  second outside system, after OpenSpec, that points at the 2026-11-22
  contract-doc item. The instances' hand-built contracts are still the
  evidence that counts. Its other ideas are recorded where they apply:
  test-level trace markers under the RTM's Phase 3, and decision rights and
  blocking open questions under *Candidate conventions*.

## Hygiene — not roadmap items, just do them

- ~~**Mark uw dead in `instances.md`.**~~ **✅ Done 2026-08-12.** It read as an
  unharvested blind spot when it is an abandoned project. Same `closed_reason:`
  gap as the close-project item, one level up: *"never harvested"* and
  *"abandoned, nothing to harvest"* are different facts the registry could not
  express.
- **`git pull` the `maintenance_of_experiments/bragfile000` checkout.** Last
  fetched 2026-08-08, strictly an ancestor of live `origin/main` — stale, not
  diverged. Worth recording explicitly: the "a clone forks the memory" hazard
  argued above is sound but **has not occurred** — two clones, zero forks. That
  is evidence the discipline is holding, not evidence against it.
- **Audit the eight advisory view scripts.** 43 scripts / 28 recipes / 8
  `*-view.sh` for a corpus of 8 instances. The *gating* audits (`validate`,
  `cost-audit`, `decisions-audit`) are well earned; the open question is only the
  advisory views — **which has ever changed a decision?** Keep those; let the
  rest be a `--json` query. The **productization axiom cuts here**: a
  proliferation of read surfaces is a soft form of wrapping.
- **`docs/` is 47,750 words against 25,858 shipped per variant.** Meta-commentary
  about the process is **~1.8× the process we ship**. Not an action — a number
  worth having in front of us before the next doc lands. (Whole repo: 124,044
  words / 117 markdown files.)
- ~~**Re-confirm the dead `frame` cycle at the new scale.**~~ **✅ Checked
  2026-08-13 — and the signal is measuring the wrong thing.** Result: **1 of 359**
  specs currently at `cycle: frame` (signal #12 recorded 0/122). So the raw
  number holds at ~0%.
  **But do not act on it.** `task.cycle` is a **current-state** field, not a
  history: a spec that passed through `frame` on its way to `ship` reads `ship`
  today. "0 specs in frame" therefore means *"nothing is parked in frame right
  now"* — exactly what a healthy, fast-moving cycle looks like — and cannot
  support the conclusion that frame is unused. `just frame-stage` literally
  creates specs at `cycle: frame`, so the cycle is mechanically in use.
  **Absorbing `frame` into `design` on this evidence would be the same error the
  Tier-0 study just caught** one level up: a metric that cannot answer the
  question it is being cited for. To answer it properly you would need cycle
  *transitions*, which nothing records. Park it, or add transition logging first.

---

*Shipped work is in [`CHANGELOG.md`](../CHANGELOG.md); the decision record is in
[`docs/decisions/`](decisions/); projects built with the template are catalogued in
[`PROJECTS.md`](../PROJECTS.md).*
