# Hypothesis log

One hypothesis per experiment. State predictions before running. REFUTED
is progress, never hide it. INCONCLUSIVE must state what would make it
conclusive. See docs/evidence.md for the record format rules.

## H1 — case-statement bounds are wrong in lib/greet.sh

- Claim: the hour→greeting case statement misclassifies hours near
  category boundaries (12 landing in "good morning").
- Falsifying experiment: render noon with `TZ=UTC` (local == UTC, no
  offset in play); bounds are guilty iff noon is mis-classified there too.
- Prediction: bounds are innocent iff `TZ=UTC GREET_NOW=2026-12-10T12:00:00`
  prints "good afternoon".
- Run: evidence/01-bounds-check
- Verdict: REFUTED
- Note: output was "good afternoon" (exit 0); bounds classify correctly
  when UTC==local, so the cause needs the TZ offset to appear. Next: H2.

## H2 — greet.sh classifies the hour in UTC, not local time

- Claim: `date -u +%H` in the script makes greetings follow UTC; in Rome
  (UTC+1), local noon is classified as 11:00.
- Falsifying experiment: render the same Rome noon with and without `-u`.
- Prediction: local renders 12 while `-u` renders 11; if equal, H2 is
  refuted and the cause lies elsewhere (e.g. seam semantics).
- Run: evidence/03-local-noon-hour, evidence/04-utc-noon-hour
- Verdict: CONFIRMED
- Note: exactly 12 vs 11 as predicted, and the failing repro output
  ("good morning") matches the `-u` classification. Fix: drop `-u`.
