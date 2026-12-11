# examples/demo-repo

A mock *consuming repository* for the lodestar harness: a one-script
"project" (`lib/greet.sh`) with one complete, pre-built task
(`.lodestar/work/0001-fix-timezone-greeting/`) frozen at the **merge
moment** — every gate signed, all evidence captured, archive imminent.

Reading it end-to-end is the fastest way to understand what lodestar asks
of agents and humans. Suggested order:

1. `AGENTS.md` — what an agent sees on arrival (pointer block as `lodestar
   onboard` injects it; in this demo the harness is assumed vendored at
   `vendor/lodestar/` — in a real repo that path is real).
2. `.lodestar/work/0001-fix-timezone-greeting/state.yaml` — task state.
3. `proposal.md` — start of every task. Note the filled plan-gate block at
   the bottom.
4. `journal.md` — the narrative: predictions journalled *before* probe
   runs, surprises recorded.
5. `hypothesis.md` — H1 refuted, H2 confirmed: falsification in action.
6. `evidence/` — five captured runs (`meta.txt` + `output.txt` each) and
   the generated `INDEX.md`. Note `01-bounds-check` proves nothing is
   wrong at UTC noon, and `02-repro-fail` fails with exit code 1 — right
   there in the output.
7. `review.md` — the bundle the human read at the review gate; claims
   cite evidence by path. The reviewer re-verified `04-fix-proof` against
   raw output before signing (see their `notes:`).

## Try it

```sh
# from the harness repo root:
LODESTAR_ROOT=examples/demo-repo scripts/lodestar status
LODESTAR_ROOT=examples/demo-repo scripts/lodestar check
LODESTAR_ROOT=examples/demo-repo scripts/lodestar archive 0001   # completes the story
```

`archive` moves the task to `examples/demo-repo/.lodestar/archive/2026/`
— the last lifecycle step, left for you to perform. To reset, restore the
task directory from git.

The prebuilt task also serves as a fixtures for `scripts/selftest.sh`.
