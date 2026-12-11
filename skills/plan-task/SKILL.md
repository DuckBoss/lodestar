# Skill: plan-task

Open a new lodestar task and drive it through the propose phase, ending at
the plan gate for human sign-off.

## When to use

The user asks for non-trivial work in a lodestar-onboarded repo: a feature,
a fix, a refactor, an investigation. Rule of thumb: if the change is not a
purely mechanical edit (docs, comments, formatting), it needs a task. When
in doubt, open one — the plan gate is cheap.

## Inputs

- A description of the desired work from the user; any constraints,
  deadlines, and preferences they state.

## Outputs

- A scaffolded task directory (`.lodestar/work/NNNN-slug/`).
- A completed `proposal.md` awaiting the plan gate.
- A question-and-answer log with the user, if material decisions were
  ambiguous (see Steps 5).

## Steps

1. **Restate the goal** in one sentence to the user. If you cannot, ask
   before scaffolding — a task built from a misunderstood goal wastes a
   plan-gate cycle.
2. **Survey before proposing.** Look at the code/docs the task touches.
   Identify blast radius empirically (imports/callers/config), not by
   assumption. A proposal that cites real symbols beats one that guesses.
3. **Scaffold.** Run the CLI from the repo root:
   `lodestar new "<title>"` — append `--type bug` for defect work.
4. **Propose the tier honestly.** Apply the rubric in
   `LODESTAR/docs/lifecycle.md` (public API, security, data, dependencies,
   migrations → T2; mechanical → T0). Die on the side of the higher tier.
   Record tier + one-line justification in the Risk tier section.
5. **Ask the user goal-level questions** while drafting, not after. Good
   candidates: approach preference among 2 viable options; how they want
   success measured; scope boundaries. If an answer materially changes the
   approach, update the proposal, not just your intent.
6. **Write the full proposal** using the required headings
   (`LODESTAR/docs/conventions.md`): Problem, Context, Approach,
   Alternatives considered (at least two, with why-not), Blast radius,
   Risk tier, Verification plan, Scope. The verification plan is the
   contract for phase `verify` — list the exact commands a skeptic would
   demand.
7. **Self-check.** Run `lodestar status <id>` and `lodestar check <id>`.
   Fix findings.
8. **Present the plan** to the user: task id, proposed tier + why, approach
   in three bullets, alternatives in one line each, what evidence will
   prove completion. Then ask them to sign:
   ```sh
   lodestar signoff --gate plan --reviewer "<their name>"
   ```
   Include the command ready to run. If they ask questions or adjust
   direction: amend, re-run `lodestar check`, present again.
9. **Stop.** Implementation belongs to implement-task and may not begin
   before the gate block shows `status: approved`. If the user rejects the
   plan, journal the rejection, update the proposal, and re-present.

## Guardrails

- Never sign the plan gate yourself; never run `signoff` unattended.
- Never lower a tier the user previously confirmed. Raising one mid-flight
  is encouraged when you discover new blast radius — say so, then update
  the proposal + journal.
- Do not start coding "while waiting". The gate is cheap; a review of code
  written against an unapproved plan is not.
- Amendments after approval: new `## Amendment N` section + journal entry —
  the approved text stays intact.

## References

- `LODESTAR/docs/lifecycle.md` — phases, tiers, gates
- `LODESTAR/docs/conventions.md` — proposal format, sign-off blocks
- `LODESTAR/templates/task/proposal.md` — skeleton
