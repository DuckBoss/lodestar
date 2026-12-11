# Journal

Append-only, one entry per meaningful step, newest last. Never edit past
entries. Timestamps are local time with offset. Before running an
experiment whose prediction matters, journal the prediction first, then
the run reference.

## 2026-12-10T16:40:00+01:00 — task scaffolded

- created by `lodestar new`
- type: bug
- next: draft the proposal

## 2026-12-10T16:52:00+01:00 — wrote failing repro before proposing a cause

- added `tests/repro.sh`: asserts Rome noon (12:00 local) greets
  "good afternoon" via the pre-existing `GREET_NOW` seam
- prediction: it FAILs today (summary says "good morning"); failure
  output will be captured as the first evidence anchor once the task
  has a dir — captured in the propose phase as evidence/01 after the
  bounds experiment reordered things (see 17:01)
- no cause assumed yet; two live hypotheses: (a) case-statement bounds
  wrong, (b) hour computed in UTC

## 2026-12-10T17:00:00+01:00 — journalling prediction before the bounds probe

- H1 (bounds wrong): if bounds are guilty, rendering noon with TZ=UTC
  must still mis-classify, because local == UTC removes any offset issue
- prediction: bounds are innocent iff output at TZ=UTC noon is
  "good afternoon"

## 2026-12-10T17:01:00+01:00 — bounds probe: H1 refuted

- runs: evidence/01-bounds-check (exit 0, output "good afternoon")
- observation: bounds classify 12 correctly when no TZ offset is in play
- conclusion: H1 REFUTED; bias toward H2 (UTC hour) — nothing conclusive
  about the offset cause yet; discrimination probe next

## 2026-12-10T17:04:00+01:00 — captured the failing repro

- runs: evidence/02-repro-fail (exit 1: "FAIL: got good morning, want
  good afternoon")
- baseline anchored; proposal drafted and presented; phase → plan

## 2026-12-10T17:15:00+01:00 — gate plan approved

- reviewer: Jason Jerome
- notes: tier confirmed T1; test-first repro is the right shape. proceed.

## 2026-12-10T17:16:00+01:00 — phase → implement

- from: plan

## 2026-12-10T17:20:00+01:00 — journalling prediction before the mechanism probes

- H2 (hour computed in UTC): rendering the same Rome noon with and
  without `-u` must differ by one (12 vs 11); if they render equal, H2 is
  refuted and the cause is elsewhere
- prediction: local probe prints 12, `-u` probe prints 11

## 2026-12-10T17:27:00+01:00 — mechanism probes: H2 confirmed

- runs: evidence/03-local-noon-hour (12), evidence/04-utc-noon-hour (11)
- observation: exactly the predicted 12/11 split; the buggy script's
  `date -u +%H` lands on 11 → "good morning"
- H2 CONFIRMED; fix is the smallest true cause: drop `-u` in
  `lib/greet.sh`

## 2026-12-10T17:29:00+01:00 — fix applied

- single-line change in `lib/greet.sh`: `hour=$(date -u "$@" +%H)` →
  `hour=$(date "$@" +%H)`
- seam and categories untouched; diff reviewed in editor

## 2026-12-10T17:31:00+01:00 — before/after proof

- runs: evidence/05-repro-pass (exit 0, "PASS: good afternoon")
- the 02→05 pair is the same command failing then passing; nobody else
  touched the tree between runs

## 2026-12-10T17:36:00+01:00 — boundary sweep added and captured

- added `tests/sweep.sh` (8 threshold checks, TZ=UTC so categories are
  probed without offset interference)
- runs: evidence/06-sweep (exit 0, "sweep ok: 8 checks")

## 2026-12-10T17:38:00+01:00 — phase → verify

- from: implement

## 2026-12-10T17:39:00+01:00 — index regenerated, check clean

- `lodestar index` refreshed evidence/INDEX.md; `lodestar check` reports
  zero findings for the declared verification plan

## 2026-12-10T17:45:00+01:00 — phase → review

- from: verify
- next: draft the review bundle

## 2026-12-10T17:59:00+01:00 — review bundle written and presented

- claims in review.md cite 01–06 by path; deviations section notes the
  probe scripts materialized as tests/ (planned inline in the proposal)
- presented to Jason at 18:02; he deferred the review gate to tomorrow
  morning

## 2026-12-11T09:15:00+01:00 — gate review approved

- reviewer: Jason Jerome
- notes: re-verified 05-repro-pass output myself; PASS. claims map is
  honest — deviations recorded.

## 2026-12-11T09:20:00+01:00 — phase → merge

- from: review
- next: integrate (PR), then `lodestar archive 0001`
