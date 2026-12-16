<!-- lodestar pointer block — injected by `lodestar init`. Treat the
     idempotent re-run as the way to update these paths if they move. -->

## Development harness: lodestar

This repository uses the lodestar development harness
(`@DOCS@`). Before starting any non-trivial task (feature, fix,
refactor, investigation), read and follow its contract:

1. Create a task: `@CLI@ new "<title>"`
2. Read `@DOCS@/AGENTS.md` and the docs it references
   (`docs/lifecycle.md`, `docs/evidence.md`, `docs/conventions.md`).
3. Follow the lifecycle: propose → plan (human gate) → implement → verify →
   review (human gate) → merge. Never claim completion without captured
   evidence under the task's `evidence/` directory.
4. Tier guidelines and gate rules: `@DOCS@/docs/lifecycle.md`.

Non-trivial means: anything beyond a mechanical change (see T0/T1/T2 in the
lifecycle doc). When in doubt, create a task — the plan gate is cheap.

<!-- /lodestar pointer block -->
