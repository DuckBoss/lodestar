#!/bin/sh
# lodestar selftest — exercises the CLI end to end, including negative
# (gate-enforcement) cases, in python and pure-sh modes.
#
# Usage: scripts/selftest.sh   (from anywhere; uses mktemp scratch dirs)

set -u

SELF_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
HARNESS_DIR=$(CDPATH= cd -- "$SELF_DIR/.." && pwd -P)
LS="$SELF_DIR/lodestar"

pass=0
fail=0

ok()   { pass=$((pass + 1)); printf '  ok    %s\n' "$*"; }
bad()  { fail=$((fail + 1)); printf '  FAIL  %s\n' "$*"; }

expect_ok() {  # expect_ok <label> -- cmd...
    lbl=$1; shift; [ "${1:-}" = "--" ] && shift
    if "$@" >"$ST_OUT" 2>&1; then ok "$lbl"; else bad "$lbl"; sed 's/^/        /' "$ST_OUT"; fi
}
expect_fail() { # expect_fail <label> -- cmd...
    lbl=$1; shift; [ "${1:-}" = "--" ] && shift
    if "$@" >"$ST_OUT" 2>&1; then bad "$lbl (expected failure)"; sed 's/^/        /' "$ST_OUT"; else ok "$lbl"; fi
}

ST_WORK=$(mktemp -d) || { echo "mktemp failed" >&2; exit 1; }
ST_OUT="$ST_WORK/out.txt"
trap 'rm -rf "$ST_WORK"' EXIT
scratch="$ST_WORK/repo"
mkdir -p "$scratch"
cd "$scratch" || exit 1

printf '== onboard ==\n'
expect_ok "onboard ." -- sh "$LS" onboard .
[ -d ".lodestar/work" ] && ok ".lodestar/work created" || bad ".lodestar/work created"
[ -d ".lodestar/archive" ] && ok ".lodestar/archive created" || bad ".lodestar/archive created"
grep -q "lodestar pointer block" AGENTS.md && ok "AGENTS.md pointer injected" || bad "AGENTS.md pointer injected"
if sh "$LS" onboard . >/dev/null 2>&1; then
    [ "$(grep -c '^<!-- lodestar pointer block' AGENTS.md)" = "1" ] \
        && ok "re-onboard idempotent" || bad "re-onboard duplicates pointer"
fi

printf '== task lifecycle (tier 1, default helpers) ==\n'
tdir=$(sh "$LS" new "Selftest demo task" --type task --tier 1 | tail -n1)
[ -d "$tdir" ] && ok "task dir created: $(basename "$tdir")" || bad "task dir created"

expect_ok "propose → plan" -- sh "$LS" phase 0001 plan
expect_fail "plan → implement blocked before signoff" -- sh "$LS" phase 0001 implement
expect_fail "signoff without reviewer rejected" -- sh "$LS" signoff --gate plan
expect_ok "plan gate signed" -- sh "$LS" signoff --gate plan --reviewer "Test Human" --notes "selftest"
expect_ok "plan → implement after signoff" -- sh "$LS" phase 0001 implement

expect_fail "implement → verify blocked without evidence" -- sh "$LS" phase 0001 verify
expect_ok "capture passing run" -- sh "$LS" capture --label demo-run -- true
if sh "$LS" capture --label failing-run -- sh -c 'exit 3' >"$ST_OUT" 2>&1; then
    bad "capture propagates failure exit"
else
    ok "capture propagates failure exit"
fi
[ -f "$tdir/evidence/02-failing-run/meta.txt" ] && ok "failing run recorded" || bad "failing run recorded"
grep -q 'exit_code: 3' "$tdir/evidence/02-failing-run/meta.txt" && ok "exit code recorded in meta" || bad "exit code recorded in meta"

expect_ok "implement → verify with evidence" -- sh "$LS" phase 0001 verify
expect_ok "verify → review scaffolds review.md" -- sh "$LS" phase 0001 review
[ -f "$tdir/review.md" ] && ok "review.md scaffolded" || bad "review.md scaffolded"
expect_fail "review → merge blocked before signoff" -- sh "$LS" phase 0001 merge
expect_ok "review gate signed" -- sh "$LS" signoff --gate review --reviewer "Test Human"
expect_ok "review → merge" -- sh "$LS" phase 0001 merge
expect_ok "check (merged tier1 task)" -- sh "$LS" check 0001
expect_ok "archive" -- sh "$LS" archive 0001
year=$(date +%Y)
[ -d ".lodestar/archive/$year/0001-selftest-demo-task" ] && ok "archived under year" || bad "archived under year"

printf '== tier 2 + negative enforcement ==\n'
tdir2=$(sh "$LS" new "Selftest t2 task" --tier 2 | tail -n1)
[ -f "$tdir2/checkpoints.md" ] && ok "tier 2 scaffolds checkpoints.md" || bad "tier 2 scaffolds checkpoints.md"
grep -q "^gate_implement: pending" "$tdir2/state.yaml" && ok "gate_implement in state" || bad "gate_implement in state"
sh "$LS" phase 0002 plan >/dev/null 2>&1
sh "$LS" signoff --gate plan --reviewer "Test Human" >/dev/null 2>&1
sh "$LS" phase 0002 implement >/dev/null 2>&1
sh "$LS" capture --label run -- true >/dev/null 2>&1
expect_fail "T2 verify blocked without implement checkpoint" -- sh "$LS" phase 0002 verify
expect_ok "signoff implement checkpoint" -- sh "$LS" signoff --gate implement --reviewer "Test Human"
expect_ok "T2 implement → verify" -- sh "$LS" phase 0002 verify
expect_ok "T2 verify → review (check finding expected)" -- sh "$LS" phase 0002 review
expect_fail "check: tier2 review without ADR is a finding" -- sh "$LS" check 0002
printf '%s\n' "# ADR 01: selftest placeholder" > "$tdir2/adr-01.md"
sh "$LS" signoff --gate review --reviewer "Test Human" >/dev/null 2>&1
sh "$LS" phase 0002 merge >/dev/null 2>&1
expect_ok "check passes with ADR present" -- sh "$LS" check 0002
expect_ok "archive 0002 (forced)" -- sh "$LS" archive 0002 --force

tdir3=$(sh "$LS" new "Selftest reject flow" --tier 1 | tail -n1)
sh "$LS" phase 0003 plan >/dev/null 2>&1
expect_ok "plan gate rejection" -- sh "$LS" signoff --gate plan --reviewer "Test Human" --reject --notes "wrong approach"
ph=$(sh "$LS" status 0003 | grep '^phase:' | sed 's/^phase:[[:space:]]*//')
[ "$ph" = "propose" ] && ok "rejection moved task to propose" || bad "rejection moved task to propose (got '$ph')"

printf '== pure-sh mode ==\n'
export LODESTAR_SKIP_PYTHON=1
tdir4=$(sh "$LS" new "Pure sh task" --tier 1 | tail -n1)
sh "$LS" phase 0004 plan >/dev/null 2>&1
sh "$LS" signoff --gate plan --reviewer "Test Human" --task 0004 >/dev/null 2>&1
sh "$LS" phase 0004 implement >/dev/null 2>&1
sh "$LS" capture --label sh-run --task 0004 -- true >/dev/null 2>&1
expect_ok "sh-mode: verify with evidence" -- sh "$LS" phase 0004 verify
sh "$LS" phase 0004 review >/dev/null 2>&1
sh "$LS" signoff --gate review --reviewer "Test Human" --task 0004 >/dev/null 2>&1
sh "$LS" phase 0004 merge >/dev/null 2>&1
expect_ok "sh-mode check (merged)" -- sh "$LS" check 0004
unset LODESTAR_SKIP_PYTHON

printf '== example repo fixture ==\n'
demo="$HARNESS_DIR/examples/demo-repo"
if [ -d "$demo/.lodestar" ]; then
    if LODESTAR_ROOT="$demo" sh "$LS" check >"$ST_OUT" 2>&1; then
        ok "demo-repo prebuilt task passes check"
    else
        bad "demo-repo prebuilt task passes check"; sed 's/^/        /' "$ST_OUT"
    fi
else
    ok "(demo-repo fixture not present — skipped)"
fi

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
