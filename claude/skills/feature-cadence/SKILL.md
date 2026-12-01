---
name: feature-cadence
description: What runs when while a Spec Kit feature is specified, built and closed - the owner's two approvals before code, which checks after a task, a story and the feature, when a fresh-context review happens, what the reviewer is given, and how its findings end.
when_to_use: For the whole of a Spec Kit feature, from before /speckit-specify until its pull request is ready - before /speckit-plan and /speckit-tasks (the approvals), before /speckit-implement, at each story's close, and at the feature's close. Also when asked how often to run the tests or when to review during a feature. Not for a direct change (the global CLAUDE.md covers it), and not for finding a bug's cause (/diagnose).
---

# Feature cadence

The global CLAUDE.md holds the rules: tests precede the code, the reviewer is
never the writer. This is the procedure that applies them to a Spec Kit
feature, in the order things happen. A project's constitution wins where it
says otherwise.

## Terms

- **Full checks**: the one command the project's CI runs, as its CLAUDE.md
  names it.
- **Fast checks**: the fast command the project's CLAUDE.md names: the full
  one with the long-running tests deselected by a marker or a flag, never a
  second script. A project that names none has none, and "fast checks" below
  means the full checks.
- **Implementer**: the context that writes the code. It never reviews it.
- **Fresh context**: a context that never saw this work. Which one depends
  on the job:
  - the whole-diff review and a story's review: a new session or a subagent
    given the brief in section 6, which is what makes the review hold the
    diff against the spec. `/code-review` takes a diff and no brief, so it
    fits a direct change, where the diff is all there is, at medium or
    above. Observed 2026-12-01: `/code-review low` returned no findings in
    ten seconds, twice, on a diff the medium level then found two problems
    in. An empty result that fast is not a review;
  - `/speckit-converge` and the scoped check of a fix: a subagent or a new
    session given only what the step names. `/code-review` fits neither: it
    cannot run converge, and it reviews a whole diff, which a scoped check
    must not.

## 1. Before any code

The owner approves the spec before `/speckit-plan` runs, and the plan before
`/speckit-tasks` runs, each from a summary of ten lines or fewer: what will
be built, the decisions taken, what was left out. A mistake here costs more
than one found in the diff, so this is where a person looks.

## 2. Inside a story

1. For a story with logic of its own, write its test tasks first. Run those
   tests once, before the code exists. Each must fail for the reason its
   case predicts; one that fails on a missing name proves only collection,
   so stub the name and rerun. A test that passes guards behaviour that
   already exists: keep it only once that code, broken by hand, turns it
   red; otherwise tighten or drop it. A story that is only wiring has no
   test tasks, as the global CLAUDE.md says.
2. Build each task with the simplest code that passes its tests. After a
   task, run the tests it touches.
3. Refactor on green. After each refactoring step, run the tests it touches.

No suite runs inside a story. The fast checks run at the story's close and
the full ones at the feature's.

## 3. A story's close

1. Run the fast checks. If the project has a mutation check, run it on the
   story's code.
2. Mark the story's tasks in `tasks.md`.
3. A fresh-context review happens here only when later stories build on this
   one: a foundational phase, or a story that defines an interface, a schema
   or a contract another story consumes. Its findings are handled as in
   section 5. Every other story closes without a review: the feature's close
   reviews its diff.

## 4. The feature's close

In this order:

1. The implementer runs the full checks.
2. A fresh context runs `/speckit-converge`.
3. The implementer reads what converge appended and sorts it. A task that
   closes a gap between the code and the spec is built, tests first as in
   section 2. A task that would decide behaviour the spec never decided is
   not built: it goes on the owner's list (section 5), because converge may
   not decide what the owner did not. Then the full checks run again.
4. A fresh context reviews the whole diff, once, with the brief in section 6.
5. Findings are handled as in section 5.
6. After the last change to the code, the implementer runs the full checks
   and, if the project has a mutation check, runs it on the feature's code.
   This run is the one the pull request stands on.

Converge and the whole-diff review each run once. Neither is repeated after
the fixes.

## 5. What happens to a finding

- Above LOW: the implementer fixes it. Each fix then gets a scoped check in
  a fresh context, given the finding and the fix's diff, that answers two
  questions only: is this finding closed, and did the fix break what it
  touched.
  - Closed and nothing broken: done.
  - Not closed, or the fix broke something it touched: the implementer
    fixes that, once, and the scoped check runs again. What it still
    reports goes on the owner's list.
  - The scoped check raises nothing else. Something it notices outside the
    finding and the fix is not reported.
- LOW: a list for the owner, with whatever a second scoped check left open
  and the spec gaps from section 4. The owner fixes, defers or dismisses
  each one. A fix the owner picks gets the same scoped check.

There is no further full review. A fresh reviewer asked to find problems
finds some every time, so a loop that waits for a clean pass does not end.

## 6. The reviewer's brief

Give the reviewer the diff and the spec, the plan and `tasks.md`. Not the
conversation that produced them. It:

- judges correctness and whether the diff does what the spec says; style
  belongs to the formatter and the linter;
- reports every test that was deleted, skipped or made weaker, each as a
  finding of its own;
- gives each finding a severity, and the input or state that makes it fail;
- edits nothing.

## Sources

Read 2026-12-01. Anthropic, Claude Code best practices
(code.claude.com/docs/en/best-practices): a fresh reviewer helps, and one
asked to find problems "will always find something". Anthropic, "Building
effective agents": loops carry a stopping condition. Kent Beck, "Augmented
Coding: Beyond the Vibes": an agent deleting or disabling tests is a warning
sign. Spec Kit's quickstart: the person reviews each phase's result before
the next. The two gates before code are also where Kiro puts its approvals.
Not from a source: the tests-it-touches cadence inside a story, which comes
from this machine's history (the archived test-first preset measured 3 to
8.5 times the tokens for a suite run per case, with no gain).
