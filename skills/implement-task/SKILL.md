# Skill: implement-task

Execute a plan-gate-approved task through the implement and verify phases:
code, journal, and evidence — ending ready for prepare-review.

## When to use

The task's `state.yaml` shows `phase: implement` and an approved plan gate.
(If not, go through plan-task first.)

## Inputs

- Task id (e.g. `0007`).

## Outputs

- Implemented change (code/docs in the working tree).
- Current `journal.md`; populated `evidence/` with runs + INDEX;
  `checkpoints.md` signed (T2).

## Steps

1. **Load context.** Read `proposal.md`, the approved plan gate, and the
   journal. Verify with `lodestar status <id>` that the plan is approved
   and note the confirmed tier. If the human adjusted the tier at the gate,
   adopt the confirmed tier as truth.
2. **Journal the intent before each non-trivial step** — what and why.
   For reversible-but-unexpected choices, journal the alternative and the
   reason it lost. Entries are append-only, one per meaningful step.
3. **Implement in small reversible steps.** Each step should leave the tree
   coherent (buildable/testable). Between steps, journal what happened and
   what surprised you. "Surprises" is the most valuable section in review:
   zero surprises is a red flag for the reviewer, not a goal.
4. **Capture evidence while you work, not at the end:**
   ```sh
   lodestar capture --label unit-tests-failing -- make test
   ```
   Capture failures as they happen (they anchor hypotheses and later
   demonstrate the fix). Run `lodestar index <id>` after each capture.
   Never edit `output.txt`/`meta.txt`; add a new run instead.
5. **T2: honor the implement checkpoint.** At natural mid-points (or when
   the plan's riskiest step completes), stop coding, write a checkpoint
   entry in `checkpoints.md` (progress, diff summary, questions), and ask
   the human to sign:
   ```sh
   lodestar signoff --gate implement --reviewer "<name>"
   ```
   Wait. If they request changes, journal the direction and continue.
   If `gate_implement` was never created (task promoted to T2 late), that
   promotion itself should have added it.
6. **Enter verify when the code is complete.** Transition:
   ```sh
   lodestar phase <id> verify
   ```
7. **Run the declared verification plan exactly.** Every command from the
   proposal's Verification plan gets captured (adjusting names/paths if the
   plan trivially misremembered them — journal the adjustment). A command
   that fails: fix the code (or the claim), then re-capture. A command you
   cannot run (missing deps, environment): say so explicitly in the
   journal, never skip silently; missing verification must surface at the
   review gate as an open question.
8. **Close out.** Final `lodestar index <id>`, then `lodestar check <id>`.
   If check is clean, tell the user the task is ready for
   prepare-review. Do not author `review.md` here — that skill iterates
   with the user on claims.

## Guardrails

- **Never fabricate or amend evidence.** No edits to `output.txt`, `meta.txt`,
  or `INDEX.md` by hand. No `--allow-fail` cosmetics. A red failing run is
  information; a greened-up run is fraud.
- **No deviation left unjournaled.** If you had to deviate from the plan
  (different approach, extra file, dropped sub-goal), the journal entry is
  written at the moment of deviation, and prepare-review will surface it in
  Deviations.
- **No evidence, no phase transition** — `lodestar phase` enforces the
  minimums; do not fight it with `--force` (that flag is a human override,
  recorded with their name).
- Keep raw secrets out of captured output (redact upstream with
  environment flags if possible; if a secret leak is captured, delete the
  run dir and note why in the journal).
- Stop and escalate to the user if: the fix is worse than the problem, the
  blast radius is visibly larger than the plan claimed (promote tier), or
  you need a decision that is a value call, not a technical one.

## References

- `LODESTAR/docs/evidence.md` — capture format, immutability rules
- `LODESTAR/docs/conventions.md` — journal and checkpoint formats
- `LODESTAR/skills/investigate-bug/SKILL.md` — when a defect needs a hypothesis loop mid-implementation
