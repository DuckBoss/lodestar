# Skill: investigate-bug

Hypothesis-driven investigation of a defect or anomaly: convert "it's
broken" into falsified/confirmed hypotheses, captured evidence, and (when
the fix is in scope) a fixed task ready for review.

## When to use

- A bug report lands in a lodestar-onboarded repo and the cause is not
  immediately obvious, or
- an implement-task run hits a defect deeper than "expected failure" and
  needs a structured investigation, or
- the user asks "why does X happen?" about system behavior.

If the cause is already proven with evidence, skip to plan-task and treat
this as normal work.

## Inputs

- The symptom: repro steps, logs, environment, frequency.
- Task id (bug tasks are created with `lodestar new "<title>" --type bug`).

## Outputs

- `hypothesis.md` with numbered hypotheses and verdicts.
- Evidence runs: baseline repro, discrimination experiments, fix proof.
- Verdict for the plan gate: confirmed cause + proposed fix (or "not found
  yet" honestly stated), or full task ready for review when fix is small.

## Steps

1. **Reproduce first.** Capture a failing baseline:
   ```sh
   lodestar capture --label repro-fail -- <exact repro command>
   ```
   If you cannot reproduce, that fact *is* the first finding: capture the
   attempt, then investigate variance (environment, timing, data, version).
   Do not proceed to guessing.
2. **Formulate H1.** One sentence, falsifiable, aimed at the cheapest
   experiment that discriminates between plausible causes. Write it in
   `hypothesis.md` *with the prediction* before running anything:
   what exact outcome implies the hypothesis is true.
3. **Run the discrimination experiment.** Capture it. Read the run against
   the prediction — CONFIRMED, REFUTED, or INCONCLUSIVE. Journal the
   verdict, not just the log.
4. **Iterate.** REFUTED → next hypothesis (H2), keeping H1's record intact:
   a refuted hypothesis shrinks the search space. INCONCLUSIVE → state in
   the journal what would make it conclusive and design that experiment.
   Three INCONCLUSIVEs in a row → surface to the user with what you've
   narrowed and what instruments/data would help.
5. **Confirm the mechanism, not just the correlation.** A hypothesis that
   passes one experiment should survive a second look from a different
   angle (invert the trigger: does removing the cause remove the effect?).
6. **Then decide scope with the user.** Small fix (a line or two, low blast
   radius, plan is obvious): propose it in the same task, sign the plan
   gate, implement with the normal evidence discipline — your baseline
   repro becomes the before/after anchor pair. Bigger fix: capture the
   confirmed diagnosis in this task, hand it to plan-task for implementation
   as its own task (or the next phase of this one), citing this task.
7. **Prove the fix with the pair:** baseline failing run + same command
   passing after the change. If someone else already changed the system
   between the two runs, re-baseline.
8. **Clean up.** `lodestar index <id>`, `lodestar check <id>`, journal a
   closing entry summarizing cause → fix mapping.

## Guardrails

- **One hypothesis per experiment.** Experiments testing two things at once
  produce unattributable verdicts.
- **No post-hoc predictions.** The prediction is written before the run;
  rewriting it after seeing output is fraud even when nobody's looking. If
  you discover the prediction was poorly stated, write a new hypothesis
  (H2') rather than editing history.
- **Confirmations are provisional** until the mechanism is understood well
  enough to explain the evidence to a skeptic in two sentences.
- Never mark a hypothesis CONFIRMED because "the fix worked" — the fix
  working is one experiment; alternative explanations live one hypothesis
  away.
- Under time pressure, cut experiments from the end (nice-to-have
  robustness checks), never from the beginning (repro, discrimination).

## References

- `LODESTAR/docs/evidence.md` — hypothesis record format
- `LODESTAR/skills/plan-task/SKILL.md` — when diagnosis is done
- `LODESTAR/skills/implement-task/SKILL.md` — when implementing the fix inline
