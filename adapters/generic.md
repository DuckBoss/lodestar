# Adapter: generic agent

For any other agent (Cursor, Aider, custom bots, CI agents) the
integration is a prompt paragraph and nothing else. lodestar's contract is
plain markdown: the agent needs read access to the repository and the
ability to run shell commands.

## Pointer paragraph (system prompt / rules file / custom instructions)

Substitute `<repo-root>` and `<harness-path>` (typically
`.lodestar/contract` after `lodestar init`):

```
This repository uses the lodestar development harness at
<repo-root>/<harness-path>. Work in this repo follows its contract:

1. Read <harness-path>/AGENTS.md now.
2. For any non-trivial change (feature, fix, refactor, investigation),
   create a task instead of editing code directly:
   `lodestar new "<title>"` (standalone install; in vendored wiring,
   `<harness-path>/scripts/lodestar new "<title>"`).
3. Draft the task proposal per <harness-path>/skills/plan-task/SKILL.md;
   stop at the plan gate and ask the user to sign it
   (`lodestar signoff --gate plan --reviewer "<name>"`). For tier 1+, do
   not implement before the gate is signed.
4. Implement per skills/implement-task/SKILL.md: journal in
   journal.md, wrap every claiming command in
   `lodestar capture --label <name> -- <command>`, never edit raw
   evidence after the fact.
5. Prepare the review bundle per skills/prepare-review/SKILL.md and stop
   at the review gate for a human sign-off. Only then consider the work
   done; merge and archive the task directory.
```

## Minimum viable agent capabilities

- Read files (skills, docs, templates) on demand.
- Run shell commands (the `lodestar` CLI + the project's own toolchain).
- Stop and ask the user at gates instead of self-signing.

Agents that cannot honor gate stops cannot safely use tier 1+ work —
restrict them to read-only investigation tasks.

## Enforcement surface for custom pipelines

`lodestar check` (see docs/onboarding.md § CI) emits `FND:` findings and
exits non-zero structurally — route it into any pipeline that can run
shell, from pre-push hooks to chat-bot preflight checks.
