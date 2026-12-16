# Conventions

On-disk formats and naming. These are the contract `scripts/lodestar`
implements; when docs and code disagree, code wins, and this file gets fixed.

## Locations (in a consuming repo)

```
.lodestar/
├── state/
│   └── counter            # last used task number, e.g. "7"
├── work/                  # in-flight tasks
│   └── 0007-add-retry-backoff/
└── archive/
    └── 2026/
        └── 0003-fix-locale-greeting/
```

- The harness location is not standardized: the repo's `AGENTS.md` pointer
  states where the contract lives (`.lodestar/contract/` after
  `lodestar init` — or the live tree in the harness's own repo); the CLI
  finds the `.lodestar/` root by searching
  upward from the working directory, or honors `LODESTAR_ROOT`.
- Only `.lodestar/` is harness-owned inside the consuming repo. Everything
  else in the consuming repo belongs to its project.

## Task directory anatomy

```
0007-add-retry-backoff/
├── state.yaml       # machine-readable task state (see below)
├── proposal.md      # the plan + plan gate
├── journal.md       # append-only dated log of what the agent did/saw
├── checkpoints.md   # T2 only: mid-implementation human checkpoints
├── hypothesis.md    # bug/investigation or T2 behavior claims
├── adr-01.md        # decision record (zero or more, when warranted)
├── evidence/        # captured runs (see evidence.md)
└── review.md        # review bundle + review gate (created at review phase)
```

Present-by-phase: `propose`/`plan` → state.yaml + proposal.md; `implement` →
+journal.md (+checkpoints.md for T2) (+evidence/ as soon as first run
happens); `verify` → +evidence/INDEX.md; `review` → +review.md; `archive/` →
all of it, under archive year.

## Naming

- Task dir: `NNNN-slug` — four-digit zero-padded sequence + kebab-case slug
  from the title (`"Add retry backoff!"` → `0007-add-retry-backoff`).
  Numbers come from `.lodestar/state/counter`; `lodestar new` reads,
  increments, and writes it.
- Task reference thereafter: the four digits (`0007`); unambiguous inside
  the repo.
- Evidence runs: `NN-label` — two-digit sequence + kebab label
  (`03-fix-tests`), assigned per task.

## state.yaml

Flat `key: value` YAML (one line each, sh-parsable, py-loadable):

```
schema: 1
id: 0007
title: Add retry backoff to API client
slug: 0007-add-retry-backoff
type: task
tier: 1
phase: implement
created: 2026-12-11T14:00:00+01:00
updated: 2026-12-11T15:10:00+01:00
gate_plan: approved
gate_implement: pending
gate_review: pending
```

- `type`: `task` | `bug` | `investigation` (bug/investigation seed
  `hypothesis.md`).
- `phase`: `propose` | `plan` | `implement` | `verify` | `review` | `merge`
  (phase `plan` spans the sign-off wait; see lifecycle.md).
- `gate_*`: `pending` | `approved` | `rejected`.
- `gate_implement` present only for tier 2.
- `updated` is touched by every CLI write.
- Forced transitions append lines: `override: <phase> by <actor> at <time>`.

## Sign-off blocks

Gates are signed by filling a block wrapped in HTML comments (invisible in
rendered markdown, greppable by the CLI). Scaffolds ship placeholders:

```
<!-- lodestar:gate:plan -->
status: pending
<!-- /lodestar:gate:plan -->
```

A sign-off replaces the placeholder content in the gate's home file
(plan → `proposal.md`, implement checkpoint → `checkpoints.md`,
review → `review.md`):

```
<!-- lodestar:gate:plan -->
status: approved
reviewer: Jason Jerome
approved_at: 2026-12-11T14:32:00+01:00
commit: 3f6c9e1
notes: tier confirmed at T1; verification plan sufficient
<!-- /lodestar:gate:plan -->
```

Rejection:

```
<!-- lodestar:gate:plan -->
status: rejected
reviewer: Jason Jerome
approved_at: 2026-12-11T14:32:00+01:00
notes: approach B (connection pooling) already rejected upstream; reconsider
<!-- /lodestar:gate:plan -->
```

A rejection moves the workflow back a phase (the agent transcribes the
rejection into the journal and the proposal's amendment section if needed).
One block per gate: a re-review after rejection **replaces** the block
(keeping the old one commented in the journal or git history) — the current
block reflects the latest human verdict.

Only humans sign. `lodestar signoff` prompts for a reviewer name and never
runs without one; agents may prepare the command but not execute it
unattended.

## journal.md

Append-only, newest entry last:

```
# Journal

Format: append-only. Never edit past entries. Every non-trivial step gets an
entry. Timestamps are local time with offset.

## 2026-12-11T14:05 +01:00 — scaffolded task

- ran `lodestar new "Add retry backoff to API client"`
- proposed tier T1: internal retry wrapper, no public signature change
- next: draft proposal
```

Entries record: what was done, why (decisions), surprises, next. Before
running an experiment whose prediction matters, journal the prediction
first, then the run reference.

## proposal.md

Required headings (in order):

```
# Proposal: <title>

Summary sentence.

## Problem

## Context

## Approach

## Alternatives considered

## Blast radius

## Risk tier

Proposed tier: T1 — <one-line justification>

## Verification plan

| Claim to settle | Command |
|---|---|

## Scope

In scope:
Out of scope:

<!-- lodestar:gate:plan -->
status: pending
<!-- /lodestar:gate:plan -->
```

Amendments after the plan gate: new `## Amendment N` sections + a journal
entry — never silently rewrite an approved plan.

## review.md

Created by the agent at review time (skill: prepare-review):

```
# Review: <title>

## Summary

## Claims

| Claim | Evidence | Exit |
|---|---|---|

## Deviations from plan

## Open questions

<!-- lodestar:gate:review -->
status: pending
<!-- /lodestar:gate:review -->
```

Every claim must cite an evidence path. "None" is a valid and useful value
in Deviations and Open questions.

## checkpoints.md (T2)

One block per checkpoint request; the human signs cycles:

```
# Implement checkpoints

## Checkpoint 1 — requested 2026-12-11T15:02 +01:00

- Progress since plan gate: ...
- Diff summary: ...
- Journal reference: latest 3 entries
- Question for reviewer: ...

<!-- lodestar:gate:implement -->
status: pending
<!-- /lodestar:gate:implement -->
```
