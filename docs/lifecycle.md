# The lodestar lifecycle

Authoritative description of how a unit of agentic work flows from idea to
merge. File formats live in [conventions.md](conventions.md); evidence detail
lives in [evidence.md](evidence.md).

## The six phases

A **task** is one unit of agentic work — a feature, a fix, an investigation,
a refactor — tracked in one directory under `.lodestar/work/`. Every task
moves through the same six phases:

| # | Phase | Agent does | Human does | Exit condition |
|---|-------|-----------|------------|----------------|
| 1 | `propose` | Scaffold task (`lodestar new`), draft `proposal.md`: problem, approach, alternatives, blast radius, **proposed tier**, verification plan | Available for questions; confirms or adjusts the tier | Proposal is coherent and complete |
| 2 | `plan` (gate) | Presents the proposal (and verification plan) for sign-off | **Reads proposal**, signs plan gate (`lodestar signoff --gate plan`) or rejects with direction | Plan gate block says `status: approved` |
| 3 | `implement` | Codes in small steps; journals each; captures evidence per meaningful run. T2: pauses at the implement checkpoint | T2 only: signs implement checkpoint after reviewing diff + journal so far | Code complete; journal current |
| 4 | `verify` | Runs the systematic verification declared in the proposal (tests, lint, build, plus anything the change claimed to touch); `lodestar index` | Nothing (this is agent + CI territory) | All verification evidence captured; no unexplained failures |
| 5 | `review` (gate) | Assembles `review.md`: summary, claims→evidence map, deviations, open questions | **Reads review bundle**, verifies claims against evidence, signs review gate or rejects | Review gate block says `status: approved` |
| 6 | `merge` | Final integration; `lodestar archive` | Merges / approves in the forge | Task dir lives under `.lodestar/archive/YYYY/` |

Rules of engagement:

- Phases move **forward only**. A rejection at any gate returns the task to
  the previous phase (recorded in the journal), it does not fork reality.
- Rejection must state what would change the verdict. Vague rejections are
  process failures on the human side, but the agent may and should ask for
  specifics.
- The state of every phase is on disk (`state.yaml`) and checkable
  (`lodestar check`). "Trust me" is not a phase transition.

## Risk tiers

The tier is **proposed by the agent** (in `proposal.md`, with justification)
and **confirmed by the human** at the plan gate. Misrating is caught at the
first gate. The tier never decreases below human-confirmed; a task can be
promoted higher at any time when the agent discovers additional blast radius.

| | **T0 — mechanical** | **T1 — standard** | **T2 — consequential** |
|---|---|---|---|
| Examples | docs/comments, formatting, non-semantic renames | routine code change, internal refactor, bug fix on internal path | public API change, security-sensitive, data handling, dependency change, migrations, build/packaging, privilege boundaries |
| Plan gate | implied (proposal exists, brief is fine) | required sign-off | required sign-off, plan must include blast-radius analysis |
| Implement checkpoint | — | — | required sign-off mid-implementation |
| Verification evidence | at least one run proving the change (e.g. build/doc render) | full declared verification plan captured | full plan + coverage of every behavior claim |
| ADR | — | required if the choice is architectural | required |
| Hypothesis record | — | recommended for behavior claims | required for behavior claims |
| Review gate | single review at merge | required sign-off | required sign-off; reviewer should re-verify at least one claim against raw evidence |

**Tier rubric** (agent self-assessment, used in `proposal.md`):

- Public/unstable interface visible to other repos or users? → at least T2.
- Touches auth, secrets, privilege boundaries, or untrusted input? → T2.
- Can lose, corrupt, or migrate user data? → T2.
- Changes dependency versions, build, or packaging? → T2.
- Behavior change claims that can't be shown by a single test run? → record
  hypotheses, consider T2.
- Text-only, mechanical, trivially reversible? → T0.

When in doubt, propose the higher tier. The human demotes cheaply at the plan
gate; a passed gate at the wrong tier is expensive to discover later.

## Gates and sign-offs

Gates are the only places humans are required to act. A gate is **signed**
by writing a sign-off block (format in [conventions.md](conventions.md)) —
never by an agent on the human's behalf. `lodestar signoff` exists to make
signing one command instead of hand-editing, but its output is meant to be
invoked by the human (or recorded from their explicit instruction in the
session transcript), not produced unprompted.

A gate signature means:

- **Plan gate**: "I have read the proposal, I confirm the tier, this approach
  is what I want, and the verification plan would convince me."
- **Implement checkpoint** (T2): "The work so far matches the plan; continue."
- **Review gate**: "I have read the claims, sampled the evidence, and I
  accept this work into the shared tree."

Overrides: a human may force a phase transition (`lodestar phase --force`).
The override is recorded in `state.yaml` and the journal with the actor.
Overrides are expected to be rare and explainable.

## Phase transitions and the validator

`lodestar phase <id> <new-phase>` enforces gate preconditions:

- `implement` requires an approved plan gate (tier ≥ 1).
- `verify` requires the task to have at least one evidence run (tier ≥ 1).
- `merge` requires an approved review gate (tier ≥ 1) and, for T2, a
  satisfied implement checkpoint.

`lodestar check <id>` (or `check` for all in-flight tasks) re-derives the
task's consistency — schema valid, required artifacts present per tier, gates
signed before their successors — and exits non-zero with findings. Run it
before presenting any gate to a human; findings at a gate are an agent
process failure.
