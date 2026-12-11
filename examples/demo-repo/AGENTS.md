# AGENTS.md — examples/demo-repo

Mock consuming repo for the lodestar harness; its AGENTS.md exists purely
to show what `lodestar onboard` injects. In a real repo, the block below
would point at a real vendored path.

<!-- lodestar pointer block — injected by `lodestar onboard`. Treat the
     idempotent re-run as the way to update the vendored path if it moves. -->

## Development harness: lodestar

This repository uses the lodestar development harness
(`vendor/lodestar/`). Before starting any non-trivial task (feature, fix,
refactor, investigation), read and follow its contract:

1. Create a task: `vendor/lodestar/scripts/lodestar new "<title>"`
2. Read `vendor/lodestar/AGENTS.md` and the docs it references
   (`docs/lifecycle.md`, `docs/evidence.md`, `docs/conventions.md`).
3. Follow the lifecycle: propose → plan (human gate) → implement → verify →
   review (human gate) → merge. Never claim completion without captured
   evidence under the task's `evidence/` directory.
4. Tier guidelines and gate rules: `vendor/lodestar/docs/lifecycle.md`.

Non-trivial means: anything beyond a mechanical change (see T0/T1/T2 in the
lifecycle doc). When in doubt, create a task — the plan gate is cheap.

<!-- /lodestar pointer block -->
