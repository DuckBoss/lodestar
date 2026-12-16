# Onboarding

How a consuming repo adopts lodestar: install the standalone CLI, then run
`init` once from the repo root.

## Standalone install (default)

1. Install the CLI (the script only downloads a tarball and writes a
   shim — read it first if you like, it is deliberately short):

   ```sh
   curl -fsSL https://github.com/DuckBoss/lodestar/raw/main/install.sh | sh
   ```

   Env overrides: `LODESTAR_VERSION` (release to install, default `0.1.0`),
   `LODESTAR_REPO` (GitHub slug), `LODESTAR_HOME` (default
   `~/.local/share/lodestar`), `LODESTAR_BIN_DIR` (default
   `~/.local/bin`), `LODESTAR_TARBALL` (install a local tarball instead
   of downloading — used by the selftests). No shell-rc edits, no
   telemetry, no auto-updates.

2. From the consuming repo root:

   ```sh
   lodestar init .
   ```

This:

1. Creates `.lodestar/state/counter` (starting at 0), `.lodestar/work/`
   and `.lodestar/archive/`.
2. Stamps `.lodestar/state/harness_version` with the running CLI's
   version.
3. Copies the contract markdown (`AGENTS.md`, `docs/`, `skills/`,
   `adapters/`) into `.lodestar/contract/` — versioned with your repo and
   readable without the harness installed. (The harness's own repo is the
   one exception: there `init` points at the live docs instead of copying.)
4. Creates or refreshes the pointer block (see below) in `AGENTS.md` —
   and in `CLAUDE.md` if one exists (Claude Code reads that name).
5. Leaves git alone (`git add`/commit is yours to do).

The pointer targets `.lodestar/contract/` and the `lodestar` command on
PATH, so the repo is self-describing for agents on any machine with the
CLI installed.

Idempotent: re-running refreshes the pointer block, the contract copy and
the version stamp in place.

### Version enforcement

`lodestar check` compares the stamped version against the running CLI and
emits an `FND:` finding on mismatch (newer install, older repo — or the
reverse). Re-run `lodestar init .` to refresh the stamp. Repos initialized
before stamps existed check as before; a missing stamp is never a finding.

### The pointer block

```markdown
## Development harness: lodestar

This repository uses the lodestar development harness
(`.lodestar/contract`). Before starting any non-trivial task (feature,
fix, refactor, investigation), read and follow its contract:

1. Create a task: `lodestar new "<title>"`
2. Read `.lodestar/contract/AGENTS.md` and the docs it references
   (`docs/lifecycle.md`, `docs/evidence.md`, `docs/conventions.md`).
3. Follow the lifecycle: propose → plan (human gate) → implement → verify
   → review (human gate) → merge. Never claim completion without captured
   evidence under the task's `evidence/` directory.
4. Tier guidelines and gate rules: `.lodestar/contract/docs/lifecycle.md`.

Non-trivial means: anything beyond a mechanical change (see T0/T1/T2 in
the lifecycle doc). When in doubt, create a task — the plan gate is cheap.
```

The authoritative template is `templates/consuming-repo/agents-pointer.md`;
`init` fills the `@CLI@` and `@DOCS@` placeholders.

## Vendored harness copies

The CLI doesn't care where it runs from: a repo that carries the harness
in-tree (submodule, subtree or plain copy) can run
`vendor/lodestar/scripts/lodestar init .` and gets the same result — the
contract is still vendored into `.lodestar/contract/` and the pointer still
names the `lodestar` command, so put the vendored CLI on PATH (a shim or
alias) for the pointer's commands to work verbatim. Fresh clones of a
submodule-wired repo need `--recurse-submodules` or `vendor/lodestar/`
arrives empty — one reason standalone install is the recommended path.

## Agent tooling wiring

lodestar's contract is markdown; every serious agent reads `AGENTS.md`
when it starts. The pointer block injected by `init` is sufficient for
most agents. For richer integration (native skill invocation), see
[adapters/](../adapters/) — opencode and Claude Code get exact snippets;
anything else gets the generic pattern.

## First task (smoke test)

Immediately after init, run the lifecycle once on something small:

```sh
lodestar new "Smoke test the harness onboarding"
# fill proposal.md, sign the plan gate, make the trivial change,
lodestar capture --label smoke -- true
lodestar check
lodestar signoff --gate review --reviewer "<you>"
lodestar archive
```

If every command behaved, the harness is wired correctly. Delete the task
if it was pure smoke — or keep it as the repo's worked example.

## CI

There is nothing lodestar-specific required in CI. Recommended once a repo
has several concurrent tasks:

```sh
lodestar check   # non-zero if any task is inconsistent
```

Parseable findings (`FND` lines) make it easy to gate PRs that touch files
under `.lodestar/work/` while leaving the gate decision itself to humans.
In CI the version-stamp finding means the runner's installed CLI and the
repo disagree — pin both.

## Publishing a release (harness maintainers)

`install.sh` downloads from GitHub Releases and verifies the tarball
against its checksum before extracting; a release needs **two assets**,
tagged `X.Y.Z` (no `v` prefix): the tarball and its `.sha256sum` sidecar.
The tarball has a top-level `lodestar/` directory containing `scripts/`,
`templates/`, `docs/`, `skills/`, `adapters/`, `AGENTS.md`, `VERSION` and
`LICENSE`:

```sh
make dist    # → dist/lodestar-<version>.tar.gz + .sha256sum sidecar
# tag <version> (bare X.Y.Z) and attach BOTH files to the GitHub release:
#   lodestar-<version>.tar.gz
#   lodestar-<version>.tar.gz.sha256sum
```

`make clean` removes `dist/` (gitignored). The selftests exercise
`install.sh` against a locally built tarball and checksum — including a
tampered-checksum rejection — so a broken layout or checksum fails
`scripts/selftest.sh` before it fails users.

## Removing lodestar

Standalone: `rm -rf ~/.local/share/lodestar ~/.local/bin/lodestar`.
Vendored: delete the vendored path. Either way, delete the `.lodestar/`
tree (or keep the archive — it is plain readable markdown) and the
pointer block. There are no hooks, no daemons, no external state.
