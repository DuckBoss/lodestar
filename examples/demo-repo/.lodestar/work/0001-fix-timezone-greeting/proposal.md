# Proposal: Fix timezone-sensitive greeting in demo repo

`lib/greet.sh` mis-greets users outside UTC: a Rome user at 12:00 local
sees "good morning" because the script classifies the hour in UTC.

## Problem

Reported symptom: greeting disagrees with the wall clock in non-UTC time
zones. Concretely: with `TZ=Europe/Rome` at 12:00 local (11:00 UTC), the
script prints "good morning" (morning = hours 05–11) where 12:00 local
should yield "good afternoon".

## Context

`lib/greet.sh` is the repo's only "product": a POSIX sh script that
prints a greeting for the current local hour. It already exposes a
`GREET_NOW` test seam so `date` renders a fixed moment — repro commands
stay deterministic in evidence runs. Categories by hour: 00–04 good
night, 05–11 good morning, 12–17 good afternoon, 18–23 good evening.

## Approach

Test-first: write `tests/repro.sh` (asserts Rome noon greets
"good afternoon") and capture it failing. Form hypotheses about the
cause — case-statement bounds vs. hour computed in UTC — and discriminate
with the cheapest experiments (boundary probe via the seam, then local
vs. UTC hour probes). Fix the smallest true cause, prove with the
before/after repro pair, and sweep category boundaries with
`tests/sweep.sh`.

## Alternatives considered

- Keep `date -u` and add a TZ offset table in the script — reinvents zone
  handling that `date +%H` already provides; rejected.
- Make greeting thresholds configurable — expands scope beyond the defect;
  thresholds match the README today; rejected (recorded as open question).

## Blast radius

One script, one caller (the demo README), plus new tests under `tests/`.
No data, no security surface, no dependencies, no interface change.
Worst case: greeting categories shift for machines with a misconfigured
system clock/TZ — an improvement, not a risk.

## Risk tier

Proposed tier: T1 — behavior bug on an internal path; not mechanical
(T0) because observable behavior changes, but no API/security/data/
migration facets (T2).

## Verification plan

| Claim to settle | Command |
|---|---|
| Rome noon greets "good afternoon" (fails before fix) | `sh tests/repro.sh` |
| mechanism: local noon is 12; with `-u` it is 11 | `env TZ=Europe/Rome date -d 2026-12-10T12:00:00 +%H` |
| boundary categories intact across thresholds | `sh tests/sweep.sh` |

## Scope

In scope: the hour source line, its proof, and the two test scripts.
Out of scope: threshold configurability, i18n, porting the `-d` seam to
BSD date.

<!-- lodestar:gate:plan -->
status: approved
reviewer: Jason Jerome
approved_at: 2026-12-10T17:15:00+01:00
commit: 9d41c2b
notes: tier confirmed T1; test-first repro is the right shape. proceed.
<!-- /lodestar:gate:plan -->
