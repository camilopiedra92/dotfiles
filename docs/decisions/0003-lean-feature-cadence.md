# 0003 — A lean feature cadence (feature-cadence 2.0.0)

- Status: accepted
- Date: 2026-12-01
- Decided by: the owner

## Context

Feature-cadence 1.2.0 appended 331 lines to five Spec Kit commands, and its
feature 003 was adding checks on the shape of `tasks.md`: a 607-line spec and
126 tasks for a process that runs other features. At the archive tag the
preset's `specs/` held 3,510 lines for 331 lines of fragments. Thoughtworks'
Technology Radar vol. 35 (November 2026, thoughtworks.com/radar, read
2026-12-01) puts "AI-driven documentation sprawl" on Caution: teams using
"spec-driven development tools such as Spec-kit or BMAD to generate large
volumes of Markdown files and documentation". Anthropic's Claude Code best
practices warn that a reviewer asked to find problems "will always find
something". The cadence before the preset had already looped: 12 converge
passes over 6 features in `ha` under converge-until-clean (#169, `d650a75`,
counted in a review not kept in the tree).

The preset's repository records each fragment rule's source in its README's
Sources, and the 2.0.0 decisions with their alternatives in
`specs/004-lean-cadence/research.md`
(github.com/camilopiedra92/spec-kit-preset-feature-cadence).

## Options considered

1. **Keep 1.2.0 and finish 003.** More checks on the process; the sprawl the
   Radar names.
2. **Drop the preset; core Spec Kit only.** Core's tasks make tests optional,
   lay out all of a story's tests before its code, and its converge
   recommends another converge with no stop of its own.
3. **A lean 2.0.0.** Chosen.

## Outcome

Option 3, released as v2.0.0 (PR #10 in the preset's repository):

- Three fragments, 115 lines: `speckit.tasks`, `speckit.implement`,
  `speckit.converge`. The owner approves the spec and the plan by running the
  next command, so the `specify` and `plan` fragments are gone.
- Tasks as test-first slices: one task per slice of behaviour listing its
  cases, not a test task and an implementation task per case.
- A story closes with one fresh review of its own diff: findings reproduced,
  HIGH and MEDIUM fixed behind a regression test, LOW fixed when the fix
  changes no behaviour and otherwise closed with its reason, only the fixes
  re-checked, at most two rounds. The owner's list holds only decisions.
- The feature closes with converge once and one whole-branch review with one
  fix round.
- The preset's eval harness is gone; each rule names its source instead
  (its constitution 2.0.0, principle III). Feature 003 is archived as the tag
  `archive/003-checkable-cadence`.

## Consequences

- `bin/sdd-init.sh` installs v2.0.0, and this repository runs it.
- The test cycle stays the project's: `claude/CLAUDE.md`, "Code", and 0002
  hold it; the preset names it as the project's and gives a default only for
  a project that states none.
- 0002's reopen condition named an eval of the preset, which no longer
  exists; it now names a measured feature run.
- Not yet run: a feature in a project that installs 2.0.0, as the preset's
  README says under "Verified". The first is planned in `ha`.
- **Reopen when** a feature run under 2.0.0 shows a review loop the two-round
  cap does not end, a story review that misses what the whole-branch review
  then finds as HIGH, or the owner's list lost between sessions.
