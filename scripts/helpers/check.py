#!/usr/bin/env python3
"""lodestar check — validate a task directory against its phase and tier.

Usage: check.py <task_dir>
Prints `FND: ...` lines for findings; exits 1 when there are findings,
0 when clean (no output). Implements the core checks from
scripts/lodestar (check_task_sh) plus richer python-only checks:
meta.txt completeness, INDEX freshness, review claims citing real
evidence, hypothesis verdict completeness.
"""
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from index import build_index, evidence_runs  # noqa: E402

PHASES = {"propose": 1, "plan": 2, "implement": 3, "verify": 4, "review": 5, "merge": 6}
TYPES = {"task", "bug", "investigation"}

GATE_FILTER = re.compile(r"<[A-Za-z]")  # raw placeholder marker, e.g. "<claim>"


def parse_kv(path):
    out = {}
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                m = re.match(r"^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$", line.rstrip("\n"))
                if m:
                    out[m.group(1)] = m.group(2).strip()
    except OSError:
        return None
    return out


def read_text(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError:
        return None


def gate_status_in(text, gate):
    if text is None:
        return None
    m = re.search(
        r"<!-- lodestar:gate:%s -->\n(.*?)<!-- /lodestar:gate:%s -->" % (gate, gate),
        text,
        re.S,
    )
    if not m:
        return None
    for line in m.group(1).splitlines():
        if line.startswith("status:"):
            return line.split(":", 1)[1].strip()
    return None


def check_task(td):
    findings = []
    fail = findings.append

    state = parse_kv(os.path.join(td, "state.yaml"))
    if state is None:
        return ["missing state.yaml"]

    phase = state.get("phase", "")
    tier_s = state.get("tier", "")
    typ = state.get("type", "")
    pn = PHASES.get(phase, 0)
    try:
        tier = int(tier_s)
    except ValueError:
        tier = -1

    if not state.get("id"):
        fail("state.yaml: id missing")
    if tier not in (0, 1, 2):
        fail("state.yaml: tier '%s' invalid" % tier_s)
    if typ not in TYPES:
        fail("state.yaml: type '%s' invalid" % typ)
    if not pn:
        fail("state.yaml: phase '%s' invalid" % phase)

    def exists(name):
        return os.path.exists(os.path.join(td, name))

    proposal = read_text(os.path.join(td, "proposal.md"))

    if pn >= 2 and proposal is None:
        fail("phase '%s' requires proposal.md" % phase)

    if pn >= 3 and tier >= 1:
        gp = state.get("gate_plan")
        if gp != "approved":
            fail(
                "tier %s at phase '%s' requires approved plan gate (gate_plan: %s)"
                % (tier_s, phase, gp)
            )
        bs = gate_status_in(proposal, "plan")
        if proposal is not None and bs != "approved":
            fail(
                "proposal.md plan-gate block is '%s' but state gate_plan is '%s'"
                % (bs, gp)
            )

    if pn >= 4 and tier == 2:
        gi = state.get("gate_implement")
        if gi != "approved":
            fail(
                "tier 2 at phase '%s' requires signed implement checkpoint (gate_implement: %s)"
                % (phase, gi)
            )
        checkpoints = read_text(os.path.join(td, "checkpoints.md"))
        if checkpoints is None:
            fail("tier 2 task missing checkpoints.md")
        else:
            cs = gate_status_in(checkpoints, "implement")
            if cs != "approved":
                fail(
                    "checkpoints.md implement-gate block is '%s' but state gate_implement is '%s'"
                    % (cs, gi)
                )

    runs = evidence_runs(td)
    if pn >= 4 and tier >= 1:
        if len(runs) < 1:
            fail("phase '%s' requires captured evidence (tier %s)" % (phase, tier_s))
        if not exists(os.path.join("evidence", "INDEX.md")):
            fail("phase '%s' requires evidence/INDEX.md (run 'lodestar index')" % phase)

    review = read_text(os.path.join(td, "review.md"))
    if pn >= 5 and review is None:
        fail("phase '%s' requires review.md" % phase)

    if phase == "merge" and tier >= 1:
        gr = state.get("gate_review")
        if gr != "approved":
            fail("merge requires approved review gate (gate_review: %s)" % gr)
        bs = gate_status_in(review, "review")
        if review is not None and bs != "approved":
            fail(
                "review.md review-gate block is '%s' but state gate_review is '%s'"
                % (bs, gr)
            )

    if typ in ("bug", "investigation") and pn >= 4 and not exists("hypothesis.md"):
        fail("type '%s' at phase '%s' should have hypothesis.md" % (typ, phase))

    if tier == 2 and pn >= 5:
        if not glob.glob(os.path.join(td, "adr-*.md")):
            fail("tier 2 at review requires at least one adr-NN.md")

    if pn >= 3 and not exists("journal.md"):
        fail("phase '%s' expects journal.md" % phase)

    # ---- richer, python-only checks ----------------------------------------

    for num, name, full in runs:
        meta = parse_kv(os.path.join(full, "meta.txt"))
        if meta is None:
            fail("evidence/%s: missing meta.txt" % name)
            continue
        for key in ("command", "exit_code"):
            if not meta.get(key):
                fail("evidence/%s: meta.txt missing '%s'" % (name, key))
        if not os.path.isfile(os.path.join(full, "output.txt")):
            fail("evidence/%s: missing output.txt" % name)

    if runs:
        idx_path = os.path.join(td, "evidence", "INDEX.md")
        current = read_text(idx_path)
        if current is not None and current != build_index(td):
            fail("evidence/INDEX.md is stale (run `lodestar index`)")

    if review is not None:
        for line in review.splitlines():
            if not line.startswith("|"):
                continue
            cells = [c.strip() for c in line.strip("|").split("|")]
            if len(cells) < 2:
                continue
            middle = cells[1]
            if "---" in middle or GATE_FILTER.search(middle):
                continue  # separator row or template placeholder
            for tok in re.findall(r"evidence/[A-Za-z0-9._/\-]+", middle):
                target = os.path.normpath(os.path.join(td, tok.rstrip("/")))
                if not (os.path.isdir(target) or os.path.isfile(target)):
                    fail("review.md cites missing evidence path: %s" % tok)

    if typ in ("bug", "investigation") and exists("hypothesis.md"):
        hyp = read_text(os.path.join(td, "hypothesis.md"))
        blocks = re.split(r"^## H\d+ ", hyp, flags=re.M)[1:]
        for i, block in enumerate(blocks, start=1):
            verdict = re.search(r"^- Verdict:[ ]*(.*)$", block, re.M)
            value = verdict.group(1).strip() if verdict else ""
            if not value or GATE_FILTER.search(value):
                fail("hypothesis.md: H%d has no concrete Verdict" % i)

    return findings


def main(argv):
    if len(argv) != 2:
        print("usage: check.py <task_dir>", file=sys.stderr)
        return 2
    td = argv[1]
    if not os.path.isdir(td):
        print("check.py: not a directory: %s" % td, file=sys.stderr)
        return 2
    findings = check_task(td)
    for f in findings:
        print("FND: %s" % f)
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
