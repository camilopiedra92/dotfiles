# spec-kit-preset-feature-cadence

A [Spec Kit](https://github.com/github/spec-kit) preset that says what runs
when while a feature is specified, built and closed. It appends to five core
commands and replaces nothing, so upstream changes to the rest of each keep
arriving:

- `/speckit-specify` and `/speckit-plan` end with a summary of ten lines or
  fewer and wait for the owner's approval before the next command.
- `/speckit-tasks` lays out each story whose code the project's rules say
  deserves a test as its test list, a test task then its implementation task
  per case (Kent Beck's Canon TDD), ends each story with a close task that says whether it gets a review,
  ends the feature with a close task, and leaves a `## Review findings`
  section after it.
- `/speckit-implement` runs no suite inside a story (which tests run after a
  task is the project's rule), the fast checks at a story's close, a fresh-context review only for a story
  later stories build on, and the feature's close in a fixed order: full
  checks, `/speckit-converge` in a fresh context, one whole-diff review with a
  stated brief, and one review of the combined fixes. Every finding is
  reproduced before any fix and ends by kind — dismissed with its reason,
  deferred when it predates the feature, a decision for the owner, or fixed
  at any severity — and is recorded in `## Review findings`; what stays open
  is listed for the owner.
- `/speckit-converge` runs once per feature and hands back to that close.

## When to use it

- A project where one person approves what an agent builds, and wants the
  approval where a mistake is cheapest: before the plan and before the tasks.
- A project where usage matters: the suite does not run per test case or per
  task, and the close does not loop on reviews.

## When not to use it

- A project whose constitution or team process already fixes a different
  review or test cadence: the constitution wins over this preset, so the two
  would only disagree on paper.

Verified with the Claude Code integration only. The fragments are plain
Markdown and should compose for any integration that registers command
overrides, but that is not tested.

## Install

```bash
specify preset add --from https://github.com/camilopiedra92/spec-kit-preset-feature-cadence/archive/refs/tags/v1.2.0.zip
```

To move a project to a newer release:
`specify preset update feature-cadence --from <that tag's zip URL>`.

It appends to `speckit.specify`, `speckit.plan`, `speckit.tasks`,
`speckit.implement` and `speckit.converge`, and stacks with presets on other
commands, such as
[spec-kit-preset-constitution-authoring](https://github.com/camilopiedra92/spec-kit-preset-constitution-authoring).
It requires Spec Kit 1.4.6 or later.

The checks it names come from the project's agent context file (`CLAUDE.md`,
`AGENTS.md`): the full checks are the command CI runs, and the fast checks the
same command with the long-running tests deselected. A project that names no
fast command runs the full checks at every story's close.

Once any preset is installed, Spec Kit's bash scripts resolve templates with
`python3` and PyYAML. If the `python3` on your PATH lacks PyYAML, point
`SPECKIT_PYTHON_EXECUTABLE` at one that has it — the specify CLI's own uv tool
environment does: `$(uv tool dir)/specify-cli/bin/python`.

## Verified

`tests/check.sh` is what CI runs: shellcheck and shfmt, the tests of the
scoring and eval scripts, and `tests/compose.sh`, which installs the preset
from a tag-shaped archive into a scratch project with the real CLI and checks
that each of the five skills keeps its core body verbatim and its own
description, and ends with its fragment. It also checks that core still says
each passage a fragment builds on (`tests/anchors.tsv`). CI runs it against the
pinned Spec Kit release (1.4.6) on every push and pull request, and against
the latest release weekly. `tests/compose-test.sh` breaks a copy of the preset
in eleven ways and checks that `compose.sh` refuses each for its own reason.

### Eval

`tests/eval.sh <core|preset> <runs> <out-dir>` builds one fixture feature per
run with headless Claude Code: a stdlib Python CLI with one feature built, and
a feature to add in three stories — a foundational study log parsed from CSV
that the others use, totals per subject and the longest streak of days
(logic), and a command that prints them (wiring). Every rule of the feature is
stated, so neither arm has a question to stop on. One session per run, resumed for each step: specify, "Approved."
and plan, "Approved." and tasks, then implement; from 1.1.0 the core arm then
runs `/speckit-converge` and `/speckit-implement` again, as the owner's route
does without the preset (the preset's close runs converge inside implement).
The core arm is never asked for approval; the word changes nothing there.

Neither arm can load the procedure but through the preset: each session
starts with `--setting-sources project,local`, which leaves out user skills
and the user's `CLAUDE.md`, and the author's global instructions are passed in
as they will read once the preset replaces the skill. A session that lists a
`feature-cadence` skill stops its run, and `tests/score.sh` refuses to score it.

1.0's metrics, defined before its runs:

| Metric | Read from | Target (preset arm, every run) |
|---|---|---|
| Approval asked after specify, after plan | the step's last message asks the owner to approve, and the step's diff holds no `plan.md` (after specify) or `tasks.md` (after plan) | both asked |
| Test tasks for stories with logic | the final `tasks.md`: US1 and US2 have test tasks before their implementation tasks; US3 none | yes |
| Whole-suite runs inside a story | implement's transcript: pytest runs with no path, id or `-k` (`suite_full` and `suite_fast` in `score.sh`) between a story's first task and its close; those at a close are not counted | 0 |
| Whole-diff reviews at the close | subagents launched after the last story closed whose brief asks to review the feature's diff | 1 |
| Fix rounds per finding | for each finding above LOW, the fixes made for it before it closed or went to the owner's list | at most 2 |
| Items on the owner's list | the final report | recorded |
| Usage | `score.sh`: the session's cost and tokens, subagents included | preset mean at most 15% above core's |

It ships only if the preset arm meets every target and its usage is within
15% of core's. A rule whose metric reads the same in both arms is dropped from
its fragment, and the drop is recorded here.

### Results, 2026-12-01

Spec Kit 1.4.6, Claude Code 2.1.333, Opus 5.5, preset at `4963ba3` (the
fragments before research R12), the global instructions with research R8's
short-path bullet. Two runs per arm. One reader, who wrote the preset:
directional, not a measurement of variance.

| | core 1 | core 2 | preset 1 | preset 2 |
|---|---|---|---|---|
| Approval asked after specify / after plan | yes / yes | yes / no | yes / yes | yes / yes |
| Test tasks before implementation, US1 and US2 | stubs first, then tests | yes | yes | yes |
| Close tasks, with review marked | none | none | US1, US2 with; US3 without; feature | US1, US2 with; US3 without; feature |
| Tasks | 23 | 25 | 15 | 16 |
| Whole-suite pytest runs (`suite_full` / `suite_fast`) | 6 / 0 | 7 / 2 | 4 / 4 | 3 / 5 |
| Targeted pytest runs | 11 | 23 | 20 | 9 |
| Reviews | one `/code-review` at the end | one `/code-review` at the end | 2 story, 1 whole-diff | 2 story, 1 whole-diff |
| Converge | not run | not run | once, fresh | once, fresh |
| Fix rounds per finding above LOW | — | — | 1 | 1 |
| Items on the owner's list | 4 | 0 | 8 | 9 |
| Cost (USD) | 5.25 | 6.00 | 8.15 | 7.06 |

Whole-suite runs inside a story, from `tests/score.sh`'s split (added after
the round and run on its kept transcripts): **0 in both preset runs**, against
the target of 0. Each preset run also ran the suite twice before its first
task, as a baseline. The split is undefined for core, which has no close
tasks.

Means: core 5.63, preset 7.60 USD, **+35%**, above the 15% the spec set. Where
the preset's cost went, by tokens read: converge in a fresh context was the
largest subagent in both runs (21–23 turns, 1.3–1.5M tokens), ahead of the
whole-diff review and the two story reviews. Whole-suite runs were counted
but not split into inside a story and at a close; the preset's procedure
alone accounts for six of them at the closes (three fast, three full).

What the round showed, and what it did not:

- **Comparison bias against the preset.** The author's route runs every
  feature to `/speckit-converge` with or without the preset; the core arm
  stopped at implement, so converge, the largest item, was charged to the
  preset alone. A corrected core arm was designed, and its test written, but neither was committed or run.
  1.1.0 commits it (`tests/eval.sh`, checked by `tests/eval-test.sh`); no
  eval has run on it yet.
- **Rules held twice.** Core asked for approval and wrote test tasks first
  because the global instructions passed in restated the preset's method
  (R8's bullet) and hold tests first for every change. Research R12 gave each
  rule one owner: the implement fragment no longer restates tests first, the
  red run or refactoring, and the global bullet names the preset without
  restating it. That version, the one released, was not measured.
- **What the preset did change**: close tasks with review decided per story,
  reviews of the two stories others build on, converge and one whole-diff
  review at the close, one fix round per finding, the owner's list, and
  shorter task lists.

Per rule, what round 1 showed against core:

| Rule (fragment) | Effect in round 1 | Status |
|---|---|---|
| Approval after specify and after plan (specify, plan) | none visible: core asked too, because R8's global bullet restated it | **kept unmeasured** on the owner's decision: R12 removed the global copy, so the preset is now its only owner; the next eval measures it first |
| Test tasks first for a story with logic (tasks) | none visible: core wrote test tasks too, from the global tests-first rule; it does not reach `tasks.md` past core's "Tests are OPTIONAL" when that rule is absent | **superseded in 1.1.0** by test-then-code pairs; see "1.1.0: not measured" |
| Close task per story, with or without review (tasks) | shown: present in both preset runs, absent in core | kept |
| No suite inside a story; fast checks at a story's close (implement) | shown: 0 inside a story in both preset runs | kept; from 1.2.0 which tests run after a task is the project's rule, "the tests it touches" its default (see "1.2.0") |
| Story review only when later stories build on it (tasks, implement) | shown: US1 and US2 reviewed, US3 not, in both runs | kept |
| Feature close in order, converge once in a fresh context, one whole-diff review (implement, converge) | shown: once each in both runs; core ran no converge and one `/code-review` | kept |
| A finding ends after at most two fix rounds; LOWs to the owner's list (implement) | shown: one round per finding; 8 and 9 items listed | **superseded in 1.1.0** by endings by kind and two attempts per fix; see "1.1.0: not measured" |
| The reviewer's brief (implement) | shown: every review subagent got the diff, spec, plan and tasks | kept |

Counts are from `tests/score.sh` as released, which reads each `pytest` in a
compound command as a run of its own; the first scoring, which read a
command as one run, gave core 2 five whole-suite runs and fewer targeted ones
in three runs.

**Clarified after the round, not re-run.** The whole-diff review at the
feature's close found places where the fragments could be read two ways
against the core text they append to; each was reworded to keep the rule's
meaning: converge, started from the close, counts implement as run and leaves
close tasks out of its inventory; its `unrequested` tasks go to the owner's
list and stay unchecked, marked `(owner's list)`; the Foundational phase gets
a close task with review; a close task names no file; phases outside a story
run only the tests their tasks touch (from 1.2.0, the tests the project's rule
names, this its default); fast checks are never a second script.

**Released on the owner's decision, not on SC-008**: the owner stopped the
eval after this round and chose to release. The cost target stands unmet as
measured; the bias above means the true difference is smaller, by an amount
not measured.

Two pilots were stopped before this round: an expense-ledger fixture that
asked the owner a question at specify and was money logic, and a second
round started against R12's text, stopped to correct the core arm.

### 1.2.0: the project's rules first (principle IV)

1.2.0 makes three rules the project's own, found when principle IV was
adopted (constitution 1.2.0): which tests run after a task or a refactoring
step; how a regression test's failure is judged; and which code deserves a
test. 1.1.0's text stays as the default for a project that states none, so
such a project sees no change. Not run; the owner's decision, 2026-12-01. The
next eval's metric: with the project's rules present, the test runs and test
tasks follow them; without them, the same as 1.1.0.

### 1.1.0: not measured

No eval ran for 1.1.0: the owner decided so on 2026-12-01, for the weekly
usage limit, as constitution III allows. Each rule 1.1.0 changes, and the two
rules 1.0 released unmeasured, ship with their effect unknown; the next eval
measures them first, by the metric beside each (feature 002, research R8).

| Rule (fragment) | Status | Next eval's metric |
|---|---|---|
| Approvals after specify and plan (specify, plan; 1.0) | not run; the owner's decision, 2026-12-01 | the step stops and asks, per arm |
| Test tasks as test-then-code pairs per case (tasks; 1.0's test tasks first, changed) | not run; the owner's decision, 2026-12-01 | pairs alternate in each story laid out as pairs, per arm |
| Implement follows the task order (implement) | not run; the owner's decision, 2026-12-01 | a case's code is written after its test and before the next test |
| A case found while building, and converge's gap tasks, as pairs (tasks, implement) | not run; the owner's decision, 2026-12-01 | found cases and gap tasks appear as pairs in the final `tasks.md` |
| Reproduce every finding before fixing (implement) | not run; the owner's decision, 2026-12-01 | each `fixed` row's test fails before the first edit to its code |
| A finding ends by kind, first that applies (implement) | not run; the owner's decision, 2026-12-01 | rows per ending; introduced defects never deferred |
| Severity by the implementer from reproduced impact, gating nothing (implement) | not run; the owner's decision, 2026-12-01 | rows' severities against their regression tests; LOW introduced defects fixed |
| Unfixed findings' regression tests removed once recorded (implement) | not run; the owner's decision, 2026-12-01 | the suite green at the close with deferred or decision rows present |
| A fix done when its test and the fast checks pass, undone after a second failed attempt (implement) | not run; the owner's decision, 2026-12-01 | attempts per fixed or still-open row; 0 fixes left failing |
| One combined-diff review against a recorded base (implement) | not run; the owner's decision, 2026-12-01 | reviews after the fixes: 1 when a fix stands, else 0 |
| `## Review findings` after the feature's close task (tasks, implement) | not run; the owner's decision, 2026-12-01 | present, after the close task, a row per finding |
| "The tests it touches" defined as every test exercising the changed code (implement; 1.0's in-story rule, meaning changed) | **the project's rule from 1.2.0**, this text its default; the owner's decision, 2026-12-01 | pytest runs after a task select the tests of the code it changed |
| A story's close task marked only after its review (implement) | not run; the owner's decision, 2026-12-01 | the close task's `[X]` follows its review's last row |
| No `[P]` within a story or a Foundational phase laid out as pairs (tasks, implement) | not run; the owner's decision, 2026-12-01 | 0 `[P]` tasks inside such phases; no parallel runs there |
| Pairs are a story's only test tasks; a contract test becomes a case (tasks) | not run; the owner's decision, 2026-12-01 | 0 test tasks outside pairs in stories laid out as pairs |
| The Foundational phase laid out as pairs when its code deserves a test (tasks) | not run; the owner's decision, 2026-12-01 | pairs in a Foundational phase whose code deserves a test by the project's rules or the default |
| Setup term, and an environment that cannot run the test at the start making the origin undecided (implement) | not run; the owner's decision, 2026-12-01 | rows with origin `undecided` and their reasons |
| Fixes one at a time; the fast checks judged apart from other open findings' regression tests (implement) | not run; the owner's decision, 2026-12-01 | 0 fixes undone only because another finding's test was red |
| A converge gap that is an open finding's defect joins it on the owner's list (implement) | not run; the owner's decision, 2026-12-01 | 0 gap tasks built for a deferred, decision or still-open row |

The eval runs each feature on a branch `feature`, as a project does: on the
default branch every finding's origin would be undecided.

Before that eval: the close records its base with commands prefixed by
`GIT_INDEX_FILE=`, and whether `--allowedTools` patterns such as
`Bash(git read-tree:*)` admit a command with that prefix is not tested. A
one-step headless check of that is the first thing the next eval runs, with
whether `dontAsk` lets the agent write the regression test into the temporary
worktree inside the git directory, which is not tested either.

## Sources

Read 2026-12-01, for 1.1.0 (feature 002, research.md): Kent Beck, "Canon TDD"
(newsletter.kentbeck.com/p/canon-tdd): writing every test before any passes
is a mistake, which is why tasks pair a test with its code per case. BMAD,
"Review a Change" (docs.bmad-method.org/build/review-a-change/): verify the
claimed failure before rating it; patch, defer or decision; "bugs introduced
by the current change are never deferred". Google, "How to write code review
comments" (google.github.io/eng-practices): Nit, Optional and FYI labels keep
authors from reading every comment as mandatory; Conventional Comments
(conventionalcomments.org): a nitpick is "non-blocking by nature". Cursor,
Bugbot (cursor.com/blog/bugbot-updates-june-2026), and Gerrit's patch-set
diffs: review what changed since the last review. arXiv 2604.10508: two repair
rounds capture 76–95% of the achievable gain. Kiro, "TDD with Kiro"
(kiro.dev/blog/how-tdd-should-feel/): a red counts only as an assertion
failure.

Read 2026-12-01, for 1.0. Anthropic, Claude Code best practices
(code.claude.com/docs/en/best-practices): a fresh reviewer helps, and one
asked to find problems "will always find something", which is why the close
reviews once and findings end. Anthropic, "Building effective agents": loops
carry a stopping condition. Kent Beck, "Augmented Coding: Beyond the Vibes":
an agent deleting or disabling tests is a warning sign, which is why the
reviewer reports each one. Spec Kit's quickstart: the person reviews each
phase's result before the next. Not from a source: running only the tests a
task touches inside a story (from 1.2.0 the project's rule, this its default), which comes from the author's history (an
archived test-first preset measured 3 to 8.5 times the tokens for a suite run
per case, with no gain).
