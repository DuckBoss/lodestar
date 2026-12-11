# Skill: onboard-repo

Wire the lodestar harness into a repository that does not use it yet.

## When to use

The user asks to bring lodestar (or "the dev harness") into a repository.
Confirm the target repo does not already have `.lodestar/` at its root.

## Inputs

- Target repo (default: repo containing the vendored lodestar copy).
- Preferred vendoring method if not already done: submodule (default),
  subtree, or plain copy (see `LODESTAR/docs/onboarding.md`).
- Agent tooling the repo's agents use (for adapters).

## Outputs

- Vendored harness at an agreed path (typically `vendor/lodestar/`).
- `.lodestar/` state tree; `AGENTS.md` (and `CLAUDE.md` if present)
  carrying the pointer block.
- A smoke-test task proving the loop works end to end.

## Steps

1. **Agree on placement** with the user: vendored path (`vendor/lodestar/`
   is the default; monorepos may prefer `<component>/vendor/lodestar/` with
   one pointer block per component). Vendoring the harness BEFORE wiring:
   ```sh
   git submodule add <lodestar remote> vendor/lodestar
   ```
   (or subtree/copy per user choice).
2. **Run the onboard command** from the repo root:
   ```sh
   vendor/lodestar/scripts/lodestar onboard .
   ```
   It is idempotent. Verify with `find .lodestar -maxdepth 1` and by
   checking the pointer block landed in AGENTS.md.
3. **Wire adapter(s)** if the team wants native skill invocation: follow the
   matching file in `LODESTAR/adapters/` (opencode, Claude Code, generic).
   Reference-only wiring (pointer block alone) is fine for v1; adapters can
   come later.
4. **Smoke test the loop** so the first real task isn't the first exercise:
   ```sh
   vendor/lodestar/scripts/lodestar new "Harness onboarding smoke test"
   # draft a one-paragraph proposal (tier T0), have the user sign plan,
   # e.g.: lodestar signoff --gate plan --reviewer "<user>"
   vendor/lodestar/scripts/lodestar capture --label smoke -- true
   vendor/lodestar/scripts/lodestar phase <id> verify
   # prepare a minimal review.md, user signs review gate
   vendor/lodestar/scripts/lodestar phase <id> merge
   vendor/lodestar/scripts/lodestar archive <id>
   ```
   The user must sign both gates personally — this is deliberate: it
   teaches the sign-off mechanics on stakes that don't matter.
5. **Commit the wiring**: `.gitmodules` (if submodule), vendored path
   pointer change in git remotes, `.lodestar/`, AGENTS.md pointer. Suggest
   a conventional commit (`chore: add lodestar development harness`)
   but let the user do or approve it — follow THEIR repo's norms above
   suggestions from this skill.
6. **Report**: where the harness lives, where tasks will live, which
   adapter(s) wired, smoke-test task id and location, and the one command
   team members should remember: `vendor/lodestar/scripts/lodestar status`.

## Guardrails

- Never commit to the user's repo without their explicit approval.
- The pointer block must remain the single source of routing truth — don't
  duplicate harness instructions across agent config files; adapters
  reference it.
- Only the `.lodestar/` directory and pointer block belong in the consuming
  repo at this stage; no hooks, no CI enforcement (that's a later,
  explicit decision — see `LODESTAR/docs/onboarding.md` § CI).

## References

- `LODESTAR/docs/onboarding.md` — authoritative adoption doc
- `LODESTAR/adapters/` — per-tool wiring
- `LODESTAR/templates/consuming-repo/agents-pointer.md` — the pointer block
