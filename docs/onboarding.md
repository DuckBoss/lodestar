# Onboarding

How a consuming repo adopts lodestar. Two decisions up front, then wiring.

## Decision 1: how the harness is vendored

| Method | When | Commands (from consuming repo root) |
|---|---|---|
| **Submodule** (default) | harness evolves independently; consumers pin versions | `git submodule add <url> vendor/lodestar` |
| **Subtree** | team dislikes submodules; repo mirror-ability matters | `git subtree add --prefix=vendor/lodestar <url> main --squash` |
| **Plain copy** | one-shot snapshot, fork-and-own | `git clone <url> vendor/lodestar && rm -rf vendor/lodestar/.git` |

Updating a submodule: `git submodule update --remote vendor/lodestar`, bump
in a PR — harness changes get reviewed like code.

## Decision 2: agent tooling wiring

lodestar's contract is markdown; every serious agent reads `AGENTS.md` when
it starts. The pointer paragraph injected by `onboard` (below) is sufficient
for most agents. For richer integration (native skill invocation), see
[adapters/](../adapters/) — opencode and Claude Code get exact snippets;
anything else gets the generic pattern.

## Wiring (one command)

From the consuming repo root, with the harness vendored:

```sh
vendor/lodestar/scripts/lodestar onboard .
```

This:

1. Creates `.lodestar/state/counter` (starting at 0).
2. Creates `.lodestar/work/` and `.lodestar/archive/`.
3. Creates or appends the pointer block (see below) to `AGENTS.md` — and to
   `CLAUDE.md` if one exists (Claude Code reads that name).
4. Leaves git alone (`git add`/commit is yours to do).

Idempotent: re-running refreshes the pointer block in place.

### The pointer block

```markdown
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
```

Adjust the vendored path if you placed lodestar elsewhere. The authoritative
copy of this block lives at `templates/consuming-repo/agents-pointer.md`.

## First task (smoke test)

Immediately after onboarding, run the lifecycle once on something small:

```sh
vendor/lodestar/scripts/lodestar new "Smoke test the harness onboarding"
# fill proposal.md, sign the plan gate, make the trivial change,
vendor/lodestar/scripts/lodestar capture --label smoke -- true
vendor/lodestar/scripts/lodestar check
vendor/lodestar/scripts/lodestar signoff --gate review --reviewer "<you>"
vendor/lodestar/scripts/lodestar archive
```

If every command behaved, the harness is wired correctly. Delete the task if
it was pure smoke — or keep it as the repo's worked example.

## CI

There is nothing lodestar-specific required in CI. Recommended once a repo
has several concurrent tasks:

```sh
vendor/lodestar/scripts/lodestar check   # non-zero if any task is inconsistent
```

Parseable findings (`FND` lines) make it easy to gate PRs that touch files
under `.lodestar/work/` while leaving the gate decision itself to humans.

## Removing lodestar

Delete the vendored path and the `.lodestar/` tree. Everything the harness
wrote is plain files; there are no hooks, no daemons, no external state to
unwind. Archived tasks remain fully readable markdown.
