# Review: Fix timezone-sensitive greeting in demo repo

## Summary

`lib/greet.sh` classified the hour with `date -u`, so greetings followed
UTC instead of local time; users in UTC+1 zones were greeted from the
wrong category whenever the one-hour offset crossed a category threshold.
The fix is one line (drop `-u`) plus a test-first regression pair
(`tests/repro.sh`) and a boundary sweep (`tests/sweep.sh`). The
investigation ran two hypotheses: H1 (case-statement bounds) was refuted
by evidence/01; H2 (UTC hour source) was confirmed by the 03/04 probes
and is the fixed cause.

## Claims

| Claim | Evidence | Exit |
|---|---|---|
| Rome noon greets "good afternoon" after the fix — the same command failed before it | evidence/02-repro-fail, evidence/05-repro-pass | 1 → 0 |
| mechanism: Rome noon renders 12 locally and 11 via `-u` — the script used the latter | evidence/03-local-noon-hour, evidence/04-utc-noon-hour | 0 |
| category bounds were already correct when UTC == local (H1 refuted; the fix did not mask a bounds bug) | evidence/01-bounds-check | 0 |
| all eight category thresholds hold after the fix | evidence/06-sweep | 0 |

## Deviations from plan

- verification-plan probe commands materialized as `tests/repro.sh` and
  `tests/sweep.sh` (planned as inline one-liners; scripts keep the runs
  deterministic and leave the repo a regression suite)
- one evidence run beyond the declared plan (evidence/01-bounds-check) —
  the H1 discrimination probe; prediction journalled before the run

## Open questions

- greeting thresholds are not user-configurable; candidate follow-up if
  this demo ever grows a config surface
- the `GREET_NOW` seam relies on GNU `date -d`; on BSD/macOS the seam
  degrades — acceptable here, noted for real-world porting

<!-- lodestar:gate:review -->
status: approved
reviewer: Jason Jerome
approved_at: 2026-12-11T09:15:00+01:00
commit: c8f59e1
notes: re-verified 05-repro-pass output myself; PASS. claims map is honest — deviations recorded.
<!-- /lodestar:gate:review -->
