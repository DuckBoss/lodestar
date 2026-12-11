# Skill: prepare-review

Assemble the review bundle for a verified task and walk it through the
review gate to merge — the last agent-driven stretch of the lifecycle.

## When to use

The task is in `verify` (or `review`) phase, verification evidence is
captured and indexed (`lodestar check` clean). You are preparing what the
human will actually judge.

## Inputs

- Task id.

## Outputs

- `review.md` — complete, honest, claims mapped to evidence.
- A review-gate decision: sign-off (task archives) or rejection with
  direction (task returns to implement).

## Steps

1. **Re-read the plan and journal.** The review bundle is judged against
   the approved proposal, not against your memory of it. Note every place
   work diverged from the approved plan.
2. **Enter review phase:** `lodestar phase <id> review`.
3. **Write `review.md` with the required headings:**
   - **Summary**: 3–6 sentences: what changed, why, the shape of the
     solution.
   - **Claims**: the core table. One row per testable claim. Column
     "Evidence" contains evidence paths (relative to task root); "Exit" the
     captured exit codes. Example:
     | Claim | Evidence | Exit |
     |---|---|---|
     | repro passes as before the fix | `evidence/01-repro-fail`, `evidence/04-repro-pass` | 1 → 0 |
     | full test suite green | `evidence/03-full-tests` | 0 |
   - Only claims you can back with a run. Anything you believe but did not
     capture → Open questions, phrased as a limitation, not asserted.
   - **Deviations from plan**: every divergence found in step 1, each with
     one line on why. "None" is valid and common for small tasks.
   - **Open questions**: what the reviewer might reasonably ask that the
     evidence does not already answer; follow-ups you recommend.
4. **Self-audit before presenting** (the cheap second opinion):
   - Run `lodestar check <id>` — must pass.
   - Pick your two strongest claims; open the cited `output.txt` and
     re-read them like a hostile reviewer. If the output doesn't obviously
     support the claim, adjust the claim honesty, not the evidence.
5. **Present the bundle to the user.** In-session, lead with: task id +
   tier, summary, the claims table (it is the heart of the gate), open
   questions. Offer the sign-off command ready to run:
   ```sh
   lodestar signoff --gate review --reviewer "<name>"
   ```
   For T2 the reviewer should re-verify at least one claim against raw
   evidence — make the evidence paths clickable/prominent so verifying is
   easier than trusting.
6. **On sign-off:** complete merge-phase obligations: the change itself is
   integrated by whatever forge/flow the repo uses (PR, direct commit per
   repo convention). Then:
   ```sh
   lodestar phase <id> merge
   lodestar archive <id>
   ```
   Confirm the final task location to the user
   (`.lodestar/archive/<year>/<slug>/`).
7. **On rejection:** the state moves back to `implement` (state.yaml
   `gate_review: rejected`); journal the reviewer's direction verbatim-ish
   and hand back to implement-task. Re-reviews replace the gate block
   content (the change-fix loop stays visible in journal + git history).

## Guardrails

- **No new claims without new evidence.** Every row in Claims cites an
  existing captured run.
- **Never write the review before the journal is true.** If implement-work
  happened that was never journaled, journal it first (with honest
  late-entry marks), then review.
- **The bundle is for a skeptic,** not a stakeholder: its job is to make
  trust unnecessary, not comfortable.
- Do not archive before the change is actually merged/integrated — archive
  is the record of *completed* work. If the repo's merge flow is pending
  (PR in review by other humans), archive after that completes.
- Never sign or influence the reviewer's decision. You present, they judge.

## References

- `LODESTAR/docs/conventions.md` — review.md format
- `LODESTAR/docs/lifecycle.md` — review gate semantics
- `LODESTAR/examples/demo-repo/.lodestar/work/0001-*/review.md` — worked example
