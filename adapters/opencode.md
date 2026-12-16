# Adapter: opencode

[opencode](https://opencode.ai) reads `AGENTS.md` at session start and
supports project skills. Two integration modes, in increasing effort:

## Mode 1 — reference (default; zero wiring)

`lodestar init` injects the pointer block into `AGENTS.md`. opencode
agents read it on arrival and follow it for non-trivial work. This is
sufficient for v1 adoption; agents locate the CLI at the path named in
the pointer block and read skills on demand.

## Mode 2 — native skills (opt-in)

Make each lodestar skill a first-class opencode skill so the tool triggers
them on intent matches, project-side:

```sh
# from the consuming repo root (harness at <harness-path>:
# .lodestar/contract/ after init — adjust to your wiring)
mkdir -p .opencode/skill
for s in plan-task implement-task investigate-bug prepare-review onboard-repo; do
  mkdir -p .opencode/skill/lodestar-$s
  sed "s|LODESTAR|<harness-path>|g" \
    <harness-path>/skills/$s/SKILL.md \
    > .opencode/skill/lodestar-$s/SKILL.md
done
```

Notes:

- The `lodestar-` prefix avoids collisions with a project's own skills.
- opencode skill front-matter: if your version requires a YAML header,
  prepend a short one (name, description) — lodestar SKILL.md files are
  plain markdown so they stay tool-agnostic.
- Re-run the copy when updating lodestar (after `lodestar init .`
  refreshes the contract, or a submodule bump); keep the sed path
  substitution in a small `make harness-sync` target if you like.
- Skill copies must never diverge from the harness — they are rendered
  views of its `skills/`, not forks.

## Rules that bind in both modes

The `AGENTS.md` pointer block remains the routing truth: even with native
skills installed, skills are operational procedures; the contract lives
in the docs the pointer names.
