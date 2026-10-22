# Feature Specification: Bounded review and convergence loops

**Feature Branch**: `005-bounded-review-loops`

**Created**: 2026-10-22

**Status**: Draft

**Input**: User description: "Fix the harness's process layer as found by the
2026-10-22 harness review (`docs/harness-review.md`, untracked): converge must
end once behaviour is right instead of chasing documentation; the severity
behind each converge finding must be on record; documentation findings must
stop going through the implementation pipeline; review rounds inside a story
must be bounded by a verify step that cannot raise new findings; waiting on CI
must not poll. All items at harness level — the per-project test-suite split
in `ha` is out of scope."

Evidence this spec builds on, read on 2026-10-22 from `~/Development/ha`'s
`specs/*/tasks.md` and session transcripts: converge ran 12 times over 6 of 10
features (4 passes in 004, 3 in 007); of the 51 tasks those passes appended in
three features, about 30 name only documentation files (a judgement from the
file each task names, not a measurement); no convergence section records a
severity, only the gap type; in feature 006 review findings became three
successive task batches, the third raised by the re-review of the second.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Converge ends when behaviour is right (Priority: P1)

The owner runs a feature through the short path. Converge passes keep finding
that a document — an assumption, a quickstart line, an ADR, a contract — no
longer matches the latest measurement, and each pass's documentation tasks go
through workers, commits, the whole suite and reviews, so the loop renews
itself. With this story, a documentation-only finding is fixed inside the pass
that found it, and the loop's stopping rule looks only at behaviour.

**Why this priority**: it is where most of the time goes (about 30 of 51
appended tasks, 4 passes in one feature) and the stopping rule today cannot
be met against the documentation class.

**Independent Test**: run a converge pass on a feature whose code meets every
requirement but whose quickstart states an outdated figure; the pass fixes the
document in the same session, appends no task for it, and reports converged.

**Acceptance Scenarios**:

1. **Given** a converge pass whose only findings touch documentation, **When**
   the pass ends, **Then** those documents are corrected in that pass, no task
   is appended for them, no worker is started for them, and the pass counts as
   converged.
2. **Given** a converge pass with one behaviour gap graded MEDIUM and several
   documentation findings, **When** the pass ends, **Then** the behaviour gap
   becomes a task, the documentation is corrected in the pass, and another
   pass follows once the task is implemented.
3. **Given** a converge pass whose only behaviour findings are LOW, **When**
   the pass ends, **Then** they are recorded as tasks with their severity and
   the loop stops without another pass.
4. **Given** three passes in a row each leaving a behaviour gap above LOW,
   **When** the third ends, **Then** the loop stops and the owner is asked,
   with the open findings listed, whether to run another pass.

---

### User Story 2 - The converge verdict is on record (Priority: P1)

Today a convergence section records each task's gap type but not its severity,
so nobody reading the repository can tell whether a further pass was needed.
With this story, every task a converge pass appends carries the severity that
decided whether the loop goes on.

**Why this priority**: without the severity on record the only way to know the
stopping rule was met is to run the audit again — the loop is the price of an
unpersisted verdict. It is also what makes User Story 1's rule checkable after
the fact.

**Independent Test**: run one converge pass that appends tasks; each appended
line shows both its gap type and its severity, and the session's reported
outcome can be recomputed from those lines alone.

**Acceptance Scenarios**:

1. **Given** a converge pass that appends tasks, **When** `tasks.md` is read
   afterwards, **Then** every appended task shows its gap type and one of
   CRITICAL, HIGH, MEDIUM or LOW.
2. **Given** a feature's finished `tasks.md`, **When** the owner asks whether
   the last pass met the stopping rule, **Then** the answer follows from the
   recorded lines without running converge again.

---

### User Story 3 - Review rounds inside a story are bounded (Priority: P2)

Under the story-workers preset, a review finding counts as fixed only when a
fresh full review no longer reports it, and each of those fresh reviews may
raise new findings, so a story can need three or four review contexts and the
real stopping point is "the hand-offs are spent". With this story, a story
gets one full review; each fix batch after it is checked by a verify step that
answers only whether each finding is closed and whether the fix broke
anything, and may not raise new findings.

**Why this priority**: it bounds the most expensive context (a full review on
the session's model) per story, but it changes a released preset, which
carries its own evaluation duty, so it lands after the global rules.

**Independent Test**: on a fixture story whose first review returns findings,
run implement; the story uses exactly one full review, every later check is a
verify scoped to the findings and the fix commits, and no finding first
appears in a verify.

**Acceptance Scenarios**:

1. **Given** a story whose review returns two findings, **When** a worker
   fixes them, **Then** a verify checks those two findings against the fix
   commits and reports each closed or open; it reports no other finding.
2. **Given** a verify that notices a problem outside the findings it was given,
   **When** it reports, **Then** the problem is recorded as a found task with
   its severity in a later phase of `tasks.md`, not as a reason to repeat the
   review.
3. **Given** a fix that breaks something the finding did not name, **When** the
   verify runs, **Then** it reports that finding as not closed, with the
   breakage as its evidence.
4. **Given** a review whose only findings are LOW, **When** the story closes,
   **Then** the findings are recorded as tasks with their severity and the
   story closes without a fix hand-off.
5. **Given** two fix hand-offs spent with a finding still open, **When** the
   second verify reports it, **Then** the main session carries out what is
   left, as the preset's fallback does today.

---

### User Story 4 - Waiting on CI does not poll (Priority: P3)

When a pull request waits for CI, the session today calls the GitHub API again
and again (44 calls, 7.4 minutes in one measured session). With this story it
waits with one blocking command that returns when the checks finish.

**Why this priority**: real but smaller time (minutes per session), and the
merge rule it serves is already in place.

**Independent Test**: open a pull request in a repository with CI and let the
session wait for it; the transcript shows one waiting command per wait, not a
loop of status calls.

**Acceptance Scenarios**:

1. **Given** a pull request whose CI is running, **When** the session needs its
   result, **Then** it issues one command that blocks until the checks finish
   and reports their outcome.
2. **Given** a repository where merges are queued on green, **When** the PR is
   ready, **Then** the session queues the merge and does not wait on CI at all.

---

### User Story 5 - Every project on the new rules (Priority: P3)

The preset change reaches only new projects unless the projects that already
use it are moved, and an in-flight feature (dotfiles 003) defines "blocking"
on its own. With this story, every project using story-workers runs the new
version, new projects get it from `sdd-init`, and the rules have one owner.

**Why this priority**: it carries the change everywhere it applies; it depends
on User Stories 1–3 being released.

**Independent Test**: list each project with Spec Kit under `~/Development`
and the preset version it has; every project with story-workers shows the new
version, and `sdd-init` in a scratch repository installs it.

**Acceptance Scenarios**:

1. **Given** the new story-workers release, **When** `sdd-init` runs in a new
   repository, **Then** it installs that release.
2. **Given** `ha`, `software-factory` and `supertrader`, which have
   story-workers 0.2.0, **When** this feature closes, **Then** each has the new
   release, committed in its own repository.
3. **Given** the global rules after this feature, **When** someone looks for
   what counts as a blocking finding, **Then** it is defined in one place, and
   any other document refers to it instead of restating it.

---

### Edge Cases

- A document states a behaviour the code does not have, and the code is the
  one that is wrong: a behaviour gap, not a documentation finding. The test is
  whether fixing it changes what the system does.
- A finding touches documentation and code together: a behaviour finding; its
  documentation part travels with its task.
- A documentation finding conflicts with a constitution MUST (for example, a
  rule requiring a record that is missing): CRITICAL, and it blocks like any
  constitution violation, even though the fix is prose.
- A verify sees a CRITICAL problem outside its findings: recorded as a found
  task, never dropped; it blocks the feature through converge, which audits
  the whole state.
- The same behaviour gap reappears in the pass after it was implemented: it
  counts toward the three-pass limit like any other.
- A project without story-workers (core implement only): User Stories 1, 2 and
  4 apply; User Story 3 does not.
- A converge pass in a repository whose `tasks.md` predates this feature: older
  convergence sections stay as they are; only new lines carry severity.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: A converge finding MUST be classed as **documentation** when
  closing it changes only text that describes the system (spec assumptions,
  plan, research, quickstart, ADRs, contracts, READMEs, comments) and changes
  no behaviour, test or configuration; every other finding is a **behaviour**
  finding.
- **FR-002**: A documentation finding MUST be closed within the converge pass
  that found it, by the session running converge, without appending a task,
  starting a worker or starting a review round; the correction states what was
  observed, when and how, per the existing rule for claims.
- **FR-003**: A documentation finding that violates a constitution MUST is an
  exception to FR-002: it is CRITICAL and handled as a behaviour finding.
- **FR-004**: The convergence loop MUST stop when a pass leaves no behaviour
  finding above LOW; documentation findings MUST NOT cause another pass.
- **FR-005**: The convergence loop MUST stop after three consecutive passes
  that each leave a behaviour finding above LOW, and ask the owner whether to
  run another, listing the open findings.
- **FR-006**: Every task a converge pass appends MUST record its gap type and
  its severity (CRITICAL, HIGH, MEDIUM or LOW) on its own line.
- **FR-007**: LOW findings, from converge or from a review, MUST be recorded
  as tasks with their severity and MUST NOT block a story's or a feature's
  close.
- **FR-008**: Under story-workers, a story MUST get one full review at its
  close; each fix batch after it MUST be checked by a verify whose inputs are
  the findings being fixed and the fix commits.
- **FR-009**: A verify MUST report, for each finding it was given, closed or
  open with evidence, and MUST NOT raise a finding it was not given; a problem
  it notices outside them MUST be recorded as a found task with its severity
  in a later phase.
- **FR-010**: The preset's limit of two fix hand-offs per phase and its
  fallback to the main session MUST stay; what counts as a finding being
  closed changes from "a fresh full review no longer reports it" to "a verify
  reports it closed".
- **FR-011**: Waiting for a pull request's CI MUST use one blocking command per
  wait that returns with the checks' outcome; repeated status polling MUST NOT
  be used; where a merge can be queued on green, the session queues it instead
  of waiting.
- **FR-012**: The definition of a blocking finding and of the convergence
  stopping rule MUST have one owner; every other place that needs it MUST refer
  to that owner instead of restating it.
- **FR-013**: The story-workers change MUST be released as a new version and
  installed by `sdd-init`; every project under `~/Development` that has
  story-workers MUST be moved to it.
- **FR-014**: Core Spec Kit files (`.claude/skills/speckit-*`, `.specify/`
  outside `memory/`) MUST NOT be edited to deliver any of this (dotfiles
  constitution V; story-workers constitution I).

### Key Entities

- **Finding**: what a converge pass or a review reports — source reference
  (FR, SC, acceptance criterion, constitution principle), gap type (`missing`,
  `partial`, `contradicts`, `unrequested`), class (behaviour or
  documentation), severity, evidence.
- **Converge pass**: one audit of the feature's whole state; outcome converged
  or tasks appended; counted toward the three-pass limit when it leaves a
  behaviour finding above LOW.
- **Review / verify**: a full review raises findings once per story; a verify
  answers closed/open for given findings and raises none.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On the first feature run after this one, no converge task names
  only documentation files (baseline: about 30 of 51 in `ha`).
- **SC-002**: On that feature, converge needs at most 2 passes (baseline: 4 in
  `ha` 004, 3 in 007), or stops at the owner's question with its findings
  listed.
- **SC-003**: 100% of converge task lines written after this feature carry a
  severity (baseline: 0 of 56).
- **SC-004**: Under story-workers, every story uses exactly one full review,
  and no finding first appears in a verify (baseline: up to 4 review contexts
  per story in `ha` 006).
- **SC-005**: Each CI wait in a session is one command (baseline: 44 status
  calls in one session).
- **SC-006**: Every project with story-workers runs the new version when this
  feature closes (today: 3 projects on 0.2.0).

## Assumptions

- The global `CLAUDE.md` in this repository owns the routing and stopping
  rules (FR-012); converge itself is core and stays untouched (FR-014), so
  FR-001 to FR-007 and FR-011 are delivered as rules there, and FR-008 to
  FR-010 in the story-workers preset.
- The story-workers change is a feature of its own in
  `~/Development/spec-kit-preset-story-workers`, under that repository's
  constitution: its principle III requires an eval for a changed rule, sized to
  one story (owner's standing preference), with the owner's acceptance
  recorded if the eval cannot show the effect.
- dotfiles 003 (`003-sdd-model-routing`, in flight) restates "blocking means
  any finding above LOW" and its own pass and fix-round limits. It is amended
  to refer to this feature's rules when it is next resumed, in its own
  worktree; this feature does not edit 003's branch. 004 (`004-fast-checks`)
  does not overlap.
- Success criteria SC-001, SC-002 and SC-004 are observable only on the next
  feature run; they are recorded then, not claimed at this feature's close.
- The per-project suite split in `ha` (its slow integration file), the
  backlog proposed in the review, model choice and session habits are out of
  scope.
- `docs/harness-review.md` stays untracked: it is evidence for this spec, the
  numbers it holds are quoted here, and it is mostly about one project.
