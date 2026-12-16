# Skill: onboard-repo

Wire the lodestar harness into a repository that does not use it yet.

## When to use

The user asks to bring lodestar (or "the dev harness") into a repository.
Confirm the target repo does not already have `.lodestar/` at its root.

## Inputs

- Target repo.
- Install mode: standalone (default) or vendored (submodule/subtree/copy —
  see `LODESTAR/docs/onboarding.md` § Vendored harness).
- Agent tooling the repo's agents use (for adapters).

## Outputs

- A working `lodestar` CLI (standalone install or vendored in-repo).
- `.lodestar/` state tree with a `harness_version` stamp; `AGENTS.md`
  (and `CLAUDE.md` if present) carrying the pointer block.
- A smoke-test task proving the loop works end to end.

## Steps

1. **Install and init.** Standalone is the default:
   ```sh
   curl -fsSL https://github.com/DuckBoss/lodestar/raw/main/install.sh | sh
   lodestar init .                   # from the target repo root
   ```
   `init` copies the contract markdown (`AGENTS.md`, `docs/`, `skills/`,
   `adapters/`) into `.lodestar/contract/` so the repo is
   self-describing for agents even without the harness installed (the
   harness's own repo points at its live docs instead). A vendored copy
   works identically:
   ```sh
   vendor/lodestar/scripts/lodestar init .
   ```
   Both commands are idempotent: re-running refreshes the pointer block,
   the contract copy and the version stamp in place. Verify with
   `find .lodestar -maxdepth 1` and by checking the pointer block landed
   in AGENTS.md.
2. **Wire adapter(s)** if the team wants native skill invocation: follow the
   matching file in `LODESTAR/adapters/` (opencode, Claude Code, generic).
   Reference-only wiring (pointer block alone) is fine for v1; adapters can
   come later.
3. **Smoke test the loop** so the first real task isn't the first exercise
   (substitute `vendor/lodestar/scripts/lodestar` for `lodestar` in
   vendored mode):
   ```sh
   lodestar new "Harness onboarding smoke test"
   # draft a one-paragraph proposal (tier T0), have the user sign plan,
   # e.g.: lodestar signoff --gate plan --reviewer "<user>"
   lodestar capture --label smoke -- true
   lodestar phase <id> verify
   # prepare a minimal review.md, user signs review gate
   lodestar phase <id> merge
   lodestar archive <id>
   ```
   The user must sign both gates personally — this is deliberate: it
   teaches the sign-off mechanics on stakes that don't matter.
4. **Commit the wiring**: `.lodestar/` (state + contract copy), the
   `AGENTS.md`/`CLAUDE.md` pointer change — and in vendored mode
   `.gitmodules` plus the vendored path. Suggest a conventional commit
   (`chore: add lodestar development harness`) but let the user do or
   approve it — follow THEIR repo's norms above suggestions from this
   skill.
5. **Report**: where the contract lives (`.lodestar/contract/` or the
   vendored path), where tasks will live, which adapter(s) wired,
   smoke-test task id and location, and the one command team members
   should remember: `lodestar status`.

## Guardrails

- Never commit to the user's repo without their explicit approval.
- The pointer block must remain the single source of routing truth — don't
  duplicate harness instructions across agent config files; adapters
  reference it.
- Only the `.lodestar/` directory and pointer block belong in the consuming
  repo at this stage; no hooks, no CI enforcement (that's a later,
  explicit decision — see `LODESTAR/docs/onboarding.md` § CI).
- If the harness is updated later, re-run `init` so pointer,
  contract copy and version stamp move together — a stale stamp shows up
  as a `lodestar check` finding.

## References

- `LODESTAR/docs/onboarding.md` — authoritative adoption doc
- `LODESTAR/adapters/` — per-tool wiring
- `LODESTAR/templates/consuming-repo/agents-pointer.md` — the pointer block
