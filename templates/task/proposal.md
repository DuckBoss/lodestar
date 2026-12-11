# Proposal: @TITLE@

One-sentence summary of what this task will achieve.

## Problem

What is broken, missing, or unknown today. Include the evidence of the
problem for bug tasks (where observed, how often, what it costs).

## Context

The parts of the system this touches, and what a reader needs to know
before judging the approach. Empirical facts (callers, config, interfaces)
beat assumptions — name real symbols and paths.

## Approach

The plan of work, in order, at a level a reviewer can follow and critique.
Include the experiments or probes needed, if any.

## Alternatives considered

At least two. For each: what it was, why it lost.

- <Alternative A> — why not: ...
- <Alternative B> — why not: ...

## Blast radius

What could be affected by this change that the change itself does not
touch: callers, consumers, downstream repos, load/timing, security
surface, data written in previous versions.

## Risk tier

Proposed tier: T? — <one-line justification>

(If proposing T2, expand here: why each facet — API, security, data,
dependency, migration — applies. If T0, one line suffices.)

## Verification plan

The commands whose captured output will convince a skeptic the work is
done and safe. One row per claim.

| Claim to settle | Command |
|---|---|
| <claim> | <exact command> |

## Scope

In scope:
Out of scope:

<!-- lodestar:gate:plan -->
status: pending
<!-- /lodestar:gate:plan -->
