# Contributing to lodestar

Thanks for helping build the harness. lodestar is deliberately small:
one POSIX sh CLI, optional python3 helpers, and a markdown contract.

## Prerequisites

- A POSIX shell (`sh`, dash is fine) and `make`
- `git`
- `python3` 3.8+ — **optional**. Without it the CLI runs in pure-sh mode
  (`LODESTAR_SKIP_PYTHON=1`); every command works, checks are leaner.

No build step, no dependencies to install.

## Build and test locally

There is nothing to compile — run the CLI straight from the checkout:

```sh
git clone https://github.com/DuckBoss/lodestar.git
cd lodestar
sh scripts/lodestar status
```

Verify your tree before changing anything:

```sh
sh scripts/selftest.sh        # 66 checks; runs python3 and pure-sh modes
```

Both modes must pass. The selftest covers the full task lifecycle, gate
enforcement, `init`, version-stamp enforcement, and `install.sh` against a
locally built tarball.

## Making release tarballs

```sh
make dist    # → dist/lodestar-<version>.tar.gz + .sha256sum sidecar
make clean   # remove dist/
```

The version is read from the [`VERSION`](VERSION) file at the repo root —
bump it there first. It must look like `X.Y.Z` (e.g. `0.1.0`): `make dist`
validates this and refuses to run otherwise, so a malformed version never
reaches a shell command. The tarball layout is a contract: a top-level
`lodestar/` directory containing `scripts/`, `templates/`, `docs/`,
`skills/`, `adapters/`, `AGENTS.md`, `VERSION`, `LICENSE`, `README.md`.
`install.sh` itself is fetched from the repository (`raw/main`), never
packaged in the tarball.

Test a tarball the way the selftest does — install it into a throwaway
`HOME` (the sibling `.sha256sum` is picked up and verified automatically):

```sh
make dist
tmp=$(mktemp -d)
env HOME="$tmp" LODESTAR_TARBALL="$PWD/dist/lodestar-$(head -n1 VERSION).tar.gz" \
    sh install.sh
"$tmp/.local/bin/lodestar" --help
```

When publishing a release: tag `<version>` (bare `X.Y.Z`, no `v` prefix),
attach **both** `lodestar-<version>.tar.gz` and its `.sha256sum` to the
GitHub release, and make sure `install.sh`'s `LODESTAR_VERSION` default
matches the tag (see [docs/onboarding.md](docs/onboarding.md),
"Publishing a release"). The installer downloads both assets and runs
`sha256sum -c` before extracting anything.

## The contribution contract

Changes to lodestar itself follow the lodestar lifecycle — this repo
dogfoods its own harness. Read [AGENTS.md](AGENTS.md) first; in short:

1. Non-trivial change? Create a task: `sh scripts/lodestar new "<title>"`,
   write the proposal, get plan-gate sign-off before implementing.
   Mechanical changes (T0) skip the gates.
2. Capture evidence for every claim (`lodestar capture`), journal as you
   go, and cite evidence runs in the review.
3. Propose a risk tier honestly (T0/T1/T2 per
   [docs/lifecycle.md](docs/lifecycle.md)).

## Code conventions

- Shell code must be POSIX sh — `sh scripts/lodestar` runs on dash.
- Python helpers must run on 3.8+ and stay optional: the CLI degrades
  gracefully when `python3` is absent.
- Documentation over configuration: prefer one clear markdown contract
  over knobs.
- No tool-specific lock-in in `docs/`, `skills/`, or `templates/`; agent
  wiring belongs in `adapters/`.
