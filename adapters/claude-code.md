# Adapter: Claude Code

Claude Code reads `CLAUDE.md` (and `AGENTS.md` in recent versions) and
supports project skills/slash commands.

## Mode 1 — reference (default; zero wiring)

`lodestar init` injects the pointer block into `AGENTS.md` and, when
a `CLAUDE.md` already exists, into it as well. If you adopt Claude Code
later, either create a `CLAUDE.md` that includes the pointer block (copy
from `AGENTS.md`; re-running `lodestar init .` does it for you) or rely
on the `AGENTS.md` your version already reads.

## Mode 2 — project skills

```sh
# from the consuming repo root (harness at <harness-path>:
# .lodestar/contract/ after init — adjust to your wiring)
mkdir -p .claude/skills
for s in plan-task implement-task investigate-bug prepare-review onboard-repo; do
  mkdir -p .claude/skills/lodestar-$s
  sed "s|LODESTAR|<harness-path>|g" \
    <harness-path>/skills/$s/SKILL.md \
    > .claude/skills/lodestar-$s/SKILL.md
done
```

## Mode 3 — slash commands (older Claude Code)

If your version lacks project skills, wrap reads instead of copying
bodies — the skill file stays the single source:

```sh
mkdir -p .claude/commands
cat > .claude/commands/lodestar-plan.md <<'EOF'
Read vendor/lodestar/skills/plan-task/SKILL.md and follow it for the
work described in my next message. Ask the goal-level questions the
skill requires; stop at the plan gate for my sign-off.
EOF
# repeat for implement / investigate / review as needed
```

## Notes

- The `lodestar-` prefix avoids collisions with a project's own skills
  and commands.
- Skill copies are rendered views of the harness's `skills/` — regenerate
  on harness updates, never fork them.
- The pointer block remains the routing truth in all modes.
