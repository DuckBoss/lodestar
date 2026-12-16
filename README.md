# lodestar

A star used to guide a ship's course. *lodestar* is an experimental language-agnostic
development harness that keeps autonomous agent runs aligned to human intent:
every unit of agentic work flows through an evidence-producing lifecycle and
human approval gates, and every claim an agent makes is backed by captured,
inspectable evidence.

## What it is

Software agents can produce vast amounts of change very quickly — and very
convincing claims about that change ("tests pass", "it works", "no impact on
callers"). Convincing claims are not evidence. lodestar closes the trust gap
with three tightly-coupled mechanisms:

1. **A lifecycle.** Non-trivial work is a *task* that flows through fixed
   phases: `propose → plan → implement → verify → review → merge`. Agents do
   not skip phases.
2. **Evidence.** Each phase produces durable artifacts on disk: proposals,
   decision records, hypothesis records, journals, and captured command
   output (tests, linters, builds — including failures). Claims in review
   must cite evidence files.
3. **Human gates.** Risk scales the human's position in the loop. Plans are
   approved before implementation; completed work is reviewed against its
   evidence before merge. Approvals are recorded as sign-off blocks that live
   in git history.

The harness is **tool-agnostic and language-agnostic**: the entire contract is
plain markdown an agent reads, plus a small POSIX sh CLI (`lodestar`) that
scaffolds tasks, captures evidence, checks completeness, and records
sign-offs. Any agent — opencode, Claude Code, Cursor, Aider, a custom bot —
can consume it. Projects in any language consume it, because the artifacts
are prose and captured output, not code in your project's language.

## The loop

```
   propose     agent drafts the proposal: problem, approach,
               blast radius, proposed tier, verification plan;
               human answers questions, confirms or adjusts tier
      │
      ▼
   plan        ── PLAN GATE ── human reads the proposal and
      │         signs off (or rejects with direction)
      ▼
  implement    agent codes in small steps, journals each,
      │         captures evidence for every claiming run
      │
      │         T2 only: ── IMPLEMENT CHECKPOINT ── human signs
      │         off mid-implementation
      ▼
   verify      systematic evidence: tests, lints, builds —
      │         failures captured too; INDEX regenerated
      ▼
   review      ── REVIEW GATE ── human reads the review bundle,
      │         every claim mapped to evidence, and signs off
      ▼
   merge       task directory archived under .lodestar/archive/
```

Everything between the gates is agent territory; the gates are where the
human steers. `lodestar check` refuses a phase transition until the gate
blocking it is signed, and a rejection at any gate sends the task back to
`propose`.

## Risk tiers

How much process a task gets scales with its blast radius. The agent
proposes a tier with justification in the proposal; the human confirms or
adjusts it at the plan gate — the cheapest place to catch a misrating. A
tier can be promoted mid-task if the agent discovers more blast radius,
never quietly demoted.

| Tier | Covers | Demands |
|---|---|---|
| **T0 — mechanical** | docs, formatting, non-semantic renames | a proposal and one run proving the change; gates are implied, no sign-offs |
| **T1 — standard** | routine changes, internal refactors, bug fixes on internal paths | plan-gate and review-gate sign-offs; the declared verification plan captured in full |
| **T2 — consequential** | public API changes, security-sensitive code, user data, dependencies, migrations, build/packaging | adds blast-radius analysis in the plan, a mid-implementation checkpoint sign-off, ADR and hypothesis records, and a reviewer who re-verifies at least one claim against raw evidence |

When in doubt, the agent proposes the higher tier: demoting is cheap at
the plan gate; discovering a passed gate at the wrong tier is expensive.
The full rubric and gate-by-tier table live in
[docs/lifecycle.md](docs/lifecycle.md).

## Quickstart (consuming repo)

```sh
curl -fsSL https://github.com/DuckBoss/lodestar/raw/main/install.sh | sh  # install CLI
lodestar init .                 # from your repo root: seeds .lodestar/ + contract + AGENTS.md pointer
lodestar new "Add retry backoff to API client"
lodestar status
```

(The harness's own repo is the one exception: there `init` points at the
live docs instead of copying them. Vendoring via submodule/subtree still
works — see [docs/onboarding.md](docs/onboarding.md).)

Then point your agent at the pointer paragraph that `init` injects into
`AGENTS.md` / `CLAUDE.md`. From then on the agent is expected to use the
lifecycle; `lodestar check` tells both of you when a task is not ready for
its next gate.

See [docs/onboarding.md](docs/onboarding.md) for the full wiring options and
[examples/demo-repo/](examples/demo-repo/) for a complete worked task.

## What you get

| Guarantee | Mechanism |
|---|---|
| No unevidenced claims | `lodestar capture` wraps every claiming command; failures are recorded too |
| No silent risk escalation | 3-tier risk model; gates and mandatory artifacts scale with tier |
| Rationale survives | ADRs, hypothesis records, and journals outlive the chat session |
| Approvals are auditable | Sign-off blocks (who/when/what they saw) live in git history |
| Any agent, any language | Markdown contract + POSIX sh CLI; no framework lock-in |

## Repository map

| Path | Purpose |
|---|---|
| `AGENTS.md` | Entry point any agent reads first — the operating contract |
| `docs/lifecycle.md` | Phases, gates, and the risk-tier model (authoritative) |
| `docs/evidence.md` | Evidence formats: runs, INDEX, hypotheses, ADRs |
| `docs/conventions.md` | Task directory anatomy, state file, sign-off blocks, journal |
| `docs/onboarding.md` | Adopting lodestar in a repo: install, `init`, wiring, publishing releases |
| `skills/` | Tool-agnostic skill files: plan-task, implement-task, investigate-bug, prepare-review, onboard-repo |
| `templates/` | Skeletons the CLI and skills copy from |
| `scripts/lodestar` | POSIX sh CLI (python3 helpers used when available) |
| `install.sh` | curl-able standalone installer (no rc edits, no telemetry, no auto-updates) |
| `Makefile` | Release tarball builder (`make dist`) |
| `adapters/` | Wiring snippets for opencode, Claude Code, generic agents |
| `examples/demo-repo/` | A mock consuming repo with one fully worked task (0001) |

## Philosophy

- **The markdown is the contract.** No framework owns your project. If
  lodestar disappeared tomorrow, your repo still contains readable proposals,
  decisions, evidence, and approvals.
- **Honest defaults.** Evidence capture records exit codes and failures
  verbatim. Editing raw evidence after the fact is forbidden by convention
  (and conspicuous in git diffs).
- **Risk-scaled humanity.** Humans are expensive; gates exist where risk
  lives, not everywhere. Mechanical changes fly light; consequential changes
  face every gate.
- **Dogfood.** Contributions to lodestar itself are expected to follow the
  lodestar lifecycle.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for building and testing locally,
making release tarballs (`make dist`), and the contribution contract —
pull requests to lodestar itself are expected to follow the lodestar
lifecycle.

## Status

v0.1.1 — experimental. Expect the formats to evolve until the first consuming
repo has completed a full cycle on a real change.
