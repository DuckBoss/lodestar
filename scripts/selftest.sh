#!/bin/sh
# lodestar selftest — exercises the CLI end to end, including negative
# (gate-enforcement) cases, in python and pure-sh modes.
#
# Usage: scripts/selftest.sh   (from anywhere; uses mktemp scratch dirs)

set -u

SELF_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)
HARNESS_DIR=$(CDPATH='' cd -- "$SELF_DIR/.." && pwd -P)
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

printf '== CLI basics ==\n'
expect_ok "--version" -- sh "$LS" --version
vout=$(head -n1 "$ST_OUT")
[ "$vout" = "$(head -n1 "$HARNESS_DIR/VERSION")" ] \
    && ok "--version matches VERSION file" || bad "--version matches VERSION file (got '$vout')"

printf '== init ==\n'
expect_ok "init ." -- sh "$LS" init .
[ -d ".lodestar/work" ] && ok ".lodestar/work created" || bad ".lodestar/work created"
[ -d ".lodestar/archive" ] && ok ".lodestar/archive created" || bad ".lodestar/archive created"
[ -f ".lodestar/state/harness_version" ] && ok "version stamp written" || bad "version stamp written"
[ -f ".lodestar/contract/AGENTS.md" ] && ok "contract/AGENTS.md vendored" || bad "contract/AGENTS.md vendored"
[ -d ".lodestar/contract/docs" ] && ok "contract/docs vendored" || bad "contract/docs vendored"
[ -d ".lodestar/contract/skills" ] && ok "contract/skills vendored" || bad "contract/skills vendored"
[ -d ".lodestar/contract/adapters" ] && ok "contract/adapters vendored" || bad "contract/adapters vendored"
[ ! -e ".lodestar/contract/scripts" ] && ok "no scripts/ in contract" || bad "no scripts/ in contract"
if grep -q 'lodestar pointer block' .lodestar/contract/AGENTS.md; then
    bad "contract copy carries no pointer block"
else
    ok "contract copy carries no pointer block"
fi
grep -q "lodestar pointer block" AGENTS.md && ok "AGENTS.md pointer injected" || bad "AGENTS.md pointer injected"
grep -q '.lodestar/contract' AGENTS.md && ok "pointer targets .lodestar/contract" || bad "pointer targets .lodestar/contract"
grep -q '1. Create a task: `lodestar new' AGENTS.md && ok "pointer names PATH CLI" || bad "pointer names PATH CLI"
cp AGENTS.md "$ST_WORK/agents.before"
sh "$LS" init . >/dev/null 2>&1
cmp -s AGENTS.md "$ST_WORK/agents.before" && ok "re-init idempotent" || bad "re-init idempotent"
printf '0.0-dirty\n' > .lodestar/state/harness_version
expect_fail "check fails on version mismatch" -- sh "$LS" check
sh "$LS" check >"$ST_OUT" 2>&1 || true
grep -q 'FND: harness version mismatch' "$ST_OUT" && ok "mismatch finding emitted" || bad "mismatch finding emitted"
sh "$LS" init . >/dev/null 2>&1
expect_ok "check clean after re-init" -- sh "$LS" check
if sh "$LS" init --vendor-docs . >/dev/null 2>&1; then
    bad "--vendor-docs rejected (no longer an option)"
else
    ok "--vendor-docs rejected (no longer an option)"
fi
cd "$scratch" || exit 1

printf '== install.sh (local tarball) ==\n'
dist="$ST_WORK/dist"
mkdir -p "$dist/lodestar"
cp -R "$HARNESS_DIR/scripts" "$HARNESS_DIR/templates" "$HARNESS_DIR/docs" \
      "$HARNESS_DIR/skills" "$HARNESS_DIR/adapters" \
      "$HARNESS_DIR/AGENTS.md" "$HARNESS_DIR/VERSION" "$HARNESS_DIR/LICENSE" \
      "$HARNESS_DIR/README.md" "$dist/lodestar/"
rm -rf "$dist/lodestar/scripts/helpers/__pycache__"
tar -C "$dist" -czf "$ST_WORK/lodestar-test.tar.gz" lodestar
(cd "$ST_WORK" && sha256sum lodestar-test.tar.gz > lodestar-test.tar.gz.sha256sum)
shome="$ST_WORK/fake-home"
mkdir -p "$shome"
env HOME="$shome" LODESTAR_TARBALL="$ST_WORK/lodestar-test.tar.gz" \
    sh "$HARNESS_DIR/install.sh" >"$ST_OUT" 2>&1 \
    && ok "install.sh against local tarball" \
    || { bad "install.sh against local tarball"; sed 's/^/        /' "$ST_OUT"; }
grep -q 'install: checksum verified' "$ST_OUT" && ok "install verifies checksum" || bad "install verifies checksum"
[ -f "$shome/.local/share/lodestar/scripts/lodestar" ] && ok "CLI extracted" || bad "CLI extracted"
[ -f "$shome/.local/share/lodestar/VERSION" ] && ok "VERSION extracted" || bad "VERSION extracted"
[ -x "$shome/.local/bin/lodestar" ] && ok "shim installed executable" || bad "shim installed executable"
instrepo="$ST_WORK/installed-repo"
mkdir -p "$instrepo"
cd "$instrepo" || exit 1
env HOME="$shome" "$shome/.local/bin/lodestar" init . >"$ST_OUT" 2>&1 \
    && ok "installed CLI inits a repo" \
    || { bad "installed CLI inits a repo"; sed 's/^/        /' "$ST_OUT"; }
[ -f ".lodestar/state/harness_version" ] && ok "installed CLI stamps version" || bad "installed CLI stamps version"
[ -d ".lodestar/contract/docs" ] && ok "installed CLI vendors contract" || bad "installed CLI vendors contract"

# self-mode: init inside the harness tree itself points at live docs, no copy
instdir="$shome/.local/share/lodestar"
env HOME="$shome" "$shome/.local/bin/lodestar" init "$instdir" >"$ST_OUT" 2>&1 \
    && ok "init on harness tree itself (self mode)" \
    || { bad "init on harness tree itself (self mode)"; sed 's/^/        /' "$ST_OUT"; }
[ ! -e "$instdir/.lodestar/contract" ] && ok "self mode: no contract copy" || bad "self mode: no contract copy"
grep -q '(`.`)' "$instdir/AGENTS.md" && ok "self mode: pointer targets live docs" || bad "self mode: pointer targets live docs"

# tampered checksum must abort the install before anything is extracted
shome2="$ST_WORK/fake-home-bad"
mkdir -p "$shome2"
printf '%s  %s\n' \
    0000000000000000000000000000000000000000000000000000000000000000 \
    lodestar-test.tar.gz > "$ST_WORK/lodestar-test.tar.gz.sha256sum"
if env HOME="$shome2" LODESTAR_TARBALL="$ST_WORK/lodestar-test.tar.gz" \
       sh "$HARNESS_DIR/install.sh" >"$ST_OUT" 2>&1; then
    bad "install.sh rejects tampered checksum"
else
    ok "install.sh rejects tampered checksum"
fi
[ ! -e "$shome2/.local/share/lodestar" ] && ok "tampered: nothing installed" || bad "tampered: nothing installed"
grep -q 'checksum verification failed' "$ST_OUT" && ok "tampered: failure reason printed" || bad "tampered: failure reason printed"
cd "$scratch" || exit 1

printf '== task lifecycle (tier 1, default helpers) ==\n'
tdir=$(sh "$LS" new "Selftest demo task" --type task --tier 1 | tail -n1)
[ -d "$tdir" ] && ok "task dir created: $(basename "$tdir")" || bad "task dir created"

expect_ok "propose → plan" -- sh "$LS" phase 0001 plan
expect_fail "plan → implement blocked before signoff" -- sh "$LS" phase 0001 implement
expect_fail "signoff without reviewer rejected" -- sh "$LS" signoff --gate plan
expect_ok "plan gate signed" -- sh "$LS" signoff --gate plan --reviewer "Test Human" --notes "selftest"
# regression: a proposal.md missing its gate block must fail signoff with a
# clean error, not an unbound-variable crash (g: unbound variable, once)
cp "$tdir/proposal.md" "$ST_WORK/proposal.gateblock"
sed -i '/<!-- lodestar:gate:plan -->/,/\/lodestar:gate:plan -->/d' "$tdir/proposal.md"
expect_fail "signoff fails when gate block missing" -- sh "$LS" signoff --gate plan --reviewer "Test Human"
sh "$LS" signoff --gate plan --reviewer "Test Human" >"$ST_OUT" 2>&1 || true
grep -q "block found in" "$ST_OUT" && ok "missing-block error is clean" || bad "missing-block error is clean"
grep -q "unbound variable" "$ST_OUT" && bad "missing-block error must not crash" || ok "missing-block error must not crash"
mv "$ST_WORK/proposal.gateblock" "$tdir/proposal.md"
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

sh "$LS" new "Selftest reject flow" --tier 1 >/dev/null
sh "$LS" phase 0003 plan >/dev/null 2>&1
expect_ok "plan gate rejection" -- sh "$LS" signoff --gate plan --reviewer "Test Human" --reject --notes "wrong approach"
ph=$(sh "$LS" status 0003 | grep '^phase:' | sed 's/^phase:[[:space:]]*//')
[ "$ph" = "propose" ] && ok "rejection moved task to propose" || bad "rejection moved task to propose (got '$ph')"

printf '== pure-sh mode ==\n'
export LODESTAR_SKIP_PYTHON=1
sh "$LS" new "Pure sh task" --tier 1 >/dev/null
sh "$LS" phase 0004 plan >/dev/null 2>&1
sh "$LS" signoff --gate plan --reviewer "Test Human" --task 0004 >/dev/null 2>&1
sh "$LS" phase 0004 implement >/dev/null 2>&1
sh "$LS" capture --label sh-run --task 0004 -- true >/dev/null 2>&1
expect_ok "sh-mode: verify with evidence" -- sh "$LS" phase 0004 verify
sh "$LS" phase 0004 review >/dev/null 2>&1
sh "$LS" signoff --gate review --reviewer "Test Human" --task 0004 >/dev/null 2>&1
sh "$LS" phase 0004 merge >/dev/null 2>&1
expect_ok "sh-mode check (merged)" -- sh "$LS" check 0004
prepo="$ST_WORK/init-pure-sh"
mkdir -p "$prepo"
cd "$prepo" || exit 1
expect_ok "sh-mode: init ." -- sh "$LS" init .
[ -f ".lodestar/state/harness_version" ] && ok "sh-mode: stamp written" || bad "sh-mode: stamp written"
expect_ok "sh-mode: check clean (no tasks)" -- sh "$LS" check
printf '0.0-dirty\n' > .lodestar/state/harness_version
expect_fail "sh-mode: check flags version mismatch" -- sh "$LS" check
cd "$scratch" || exit 1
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
