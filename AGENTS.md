# AGENTS.md

This file is the entry point for any software agent working in this
repository, and the template for how consuming repos will point agents at
lodestar. Read it before doing anything non-trivial.

## What this repository is

`lodestar` is a language-agnostic development harness. Consuming repos vendor
this repository (submodule/subtree) and their agents run the lifecycle
defined in:

- [docs/lifecycle.md](docs/lifecycle.md) — phases, gates, risk tiers
- [docs/evidence.md](docs/evidence.md) — what counts as evidence and how it's laid out
- [docs/conventions.md](docs/conventions.md) — file formats (state, sign-offs, journal)
- [skills/](skills/) — operational skill files an agent loads per activity

If you are an agent working **in a consuming repo**, read the `AGENTS.md` of
that repo first — it points into its vendored copy of lodestar. Everything
below applies here and there.

## The operating contract (short form)

1. **No non-trivial work without a task.** Bugs, features, refactors,
   investigations: create one with `scripts/lodestar new` and work inside it.
2. **Nothing is "done" without evidence.** Every claim — tests pass, build OK,
   behavior confirmed — must cite captured evidence under the task's
   `evidence/` directory. Capture failures too.
3. **Respect gates.** For tier 1+ tasks, implementation may not start before
   the plan gate sign-off. Merge may not be claimed before the review gate
   sign-off. Do not self-sign gates: gates are signed by humans.
4. **Propose the tier honestly.** Assess blast radius (public API, security,
   data, migrations, dependencies). Underrating risk is the most harmful lie
   an agent can tell here.
5. **Never fabricate or amend raw evidence.** `output.txt` and `meta.txt` are
  append-only records. Corrections go in the journal or a new run.
6. **Journal as you go.** An unrecorded step is deniable; a journaled step is
   reviewable.

## Dogfooding

Changes to this repository itself follow this lifecycle (tier is assessed
normally — many harness edits are T1). The example task used to demonstrate
the format lives in `examples/demo-repo/`, which also serves as the CLI's
self-test fixture.

## Repo conventions for agents

- Shell code must be POSIX sh (`sh scripts/lodestar` must work on dash).
- Python helpers must run on 3.8+ and be optional: the CLI must degrade
  gracefully when `python3` is absent.
- Documentation over configuration: prefer one clear markdown contract over
  many knobs.
- No tool-specific lock-in in `docs/`, `skills/`, or `templates/`; tool wiring
  belongs in `adapters/`.

<!-- lodestar pointer block — injected by `lodestar init`. Treat the
     idempotent re-run as the way to update these paths if they move. -->

## Development harness: lodestar

This repository uses the lodestar development harness
(`.`). Before starting any non-trivial task (feature, fix,
refactor, investigation), read and follow its contract:

1. Create a task: `./scripts/lodestar new "<title>"`
2. Read `./AGENTS.md` and the docs it references
   (`docs/lifecycle.md`, `docs/evidence.md`, `docs/conventions.md`).
3. Follow the lifecycle: propose → plan (human gate) → implement → verify →
   review (human gate) → merge. Never claim completion without captured
   evidence under the task's `evidence/` directory.
4. Tier guidelines and gate rules: `./docs/lifecycle.md`.

Non-trivial means: anything beyond a mechanical change (see T0/T1/T2 in the
lifecycle doc). When in doubt, create a task — the plan gate is cheap.

<!-- /lodestar pointer block -->
