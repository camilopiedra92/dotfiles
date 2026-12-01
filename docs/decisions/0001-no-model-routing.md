# 0001 — No model routing for Spec Kit: the 003 harness and story-workers are dropped

- Status: accepted
- Date: 2026-12-01
- Decided by: the owner, delegating the recommended option

## Context

Two pieces of work tried to make Spec Kit cheaper by running some of its work
on a model other than the main session's:

- **The 003 harness** (`specs/003-sdd-model-routing/` on the archived branch).
  Each phase ran on its own model, and implementation ran on DeepSeek through
  pi, in a container with a deny-by-default egress proxy. The goal was to move
  from Claude Max 5x to Pro. By 2026-10-23 it was 124 commits and about 16,100
  added lines over `main` at `4f3bb6d`. 008's "Why now" table, measured at
  `42f05e1`, splits it into about 6,600 lines of harness (`sdd-run`,
  `sdd-step`, `sdd-pass`, the proxy, the worker image, 10 JSON schemas, a
  four-layer routing table) and about 5,600 of checks. Those checks took the
  local suite from 12–17 s to 105–201 s and CI per push from 36–51 s to
  355–567 s.
  Feature 008 planned to move it into a repository of its own. Its success
  criterion, SC-001 (40% less Claude usage), was never measured. Neither branch
  had a commit after 2026-10-23.
- **The story-workers preset** (`camilopiedra92/spec-kit-preset-story-workers`,
  v0.2.0). `/speckit-implement` handed each phase to a Sonnet worker. Its only
  usage measurement, Eval 001 (2026-10-14, one fixture with small phases),
  found 65% more usage than core.
  Eval 002 could not measure a difference in quality. The owner released it
  without evidence of the claimed effect, and its README says not to use it
  "when usage is what you are optimising".

## Options considered

1. **Finish 003, then extract it (008).** Ready-built, but the whole cost is
   paid before the one number that would justify it exists, and the upkeep stays
   for good: a container image, a proxy, a threat model and a separate
   repository with its own CI.
2. **Measure first, on one user story, and decide afterwards.** Cheap and
   correct in principle. But a positive result would still mean adopting option 1's
   upkeep to save at most the price gap between two plans. And the only
   measurement of the same idea that exists, story-workers' Eval 001, went the
   wrong way.
3. **Drop both, keep the history, and record the trigger to reopen.** Chosen.

## Outcome

Option 3. It follows Anthropic's guidance in "Building effective agents": use
the simplest solution, and add complexity only when it demonstrably improves
the outcome. It also follows the global rule to build only what today's
callers need.

- Branches `003-sdd-model-routing` and `008-extract-sdd-routing` are kept as
  tags `archive/003-sdd-model-routing` and `archive/008-extract-sdd-routing`.
  Their branches, worktrees and draft PR #155 are closed. The design record,
  including the threat model and research R1–R36, is at
  `archive/003-sdd-model-routing:specs/003-sdd-model-routing/research.md`.
- `sdd-init` installs only constitution-authoring. story-workers is removed,
  each on a branch `drop-story-workers`, from the four repositories that had
  it: `ha` (ha-config), `software-factory`, `supertrader` and `tpm_v2`. Its own
  repository is archived on GitHub once this lands; the tagged archives it was
  installed from keep downloading.
- One session runs on one model. Where isolation is needed, the platform
  provides it: Claude Code's own sandbox and subagents, and Anthropic's
  reference devcontainer. None of it is built here.

## Consequences

- The dotfiles suite and CI keep their pre-003 run times.
- Usage stays on the Max plan. Whether Pro would fit is decided from real
  usage, not from tooling built in advance.
- **Reopen when** a one-story A/B (same fixture, same tests, usage reconciled
  per model) shows that a routed run uses at least 40% less Claude usage with
  no loss in held-out tests. Restart from the archive tag, not from scratch.
  Without that result, do not propose model routing, cheaper workers or
  external implementers again.
