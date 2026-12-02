# 0002 — Tests one case at a time, as in Canon TDD

- Status: accepted
- Date: 2026-12-01
- Decided by: the owner

## Context

The global rule (`claude/CLAUDE.md`, "Code") wrote a story's tests together
and ran them red once before any code: one red run per story or direct change.
The feature-cadence preset carried the same shape: a story's test tasks before
its implementation tasks.

Kent Beck's Canon TDD (newsletter.kentbeck.com/p/canon-tdd, read 2026-12-01)
names that a mistake: "convert all the items on the Test List into concrete
tests, then make them pass one at a time. What happens when making the first
test pass causes you to reconsider a decision that affects all those
speculative tests? Rework." His cycle is a test list, then one test written,
seen failing, made to pass, optionally refactored — refactoring never mixed
into making it pass — and the next.

A cost was measured once, and it is a different one: an archived test-first
preset ran the suite per case and used 3 to 8.5 times the tokens with no gain
(`.specify/presets/feature-cadence/README.md`, "Sources"). That cost belongs
to the suite runs, not to the cycle.

## Options considered

1. **Keep the per-story batch, with its reason beside it.** One red run per
   story. Departs from the canonical method on a cost argument nobody measured,
   and carries the rework Beck describes whenever the first test reshapes the
   interface.
2. **One case at a time, running only the tests the change touches.** Chosen.
3. **One case at a time, running every earlier test after each.** Closest to
   Canon TDD's "make the test (& all previous tests) pass", and the shape the
   measurement above found 3 to 8.5 times costlier with no gain.

## Outcome

Option 2. The cases — the spec's acceptance scenarios, else the conversation —
are the test list; one found while building joins it. Each is written, seen
red for the reason its case predicts, and made to pass by the simplest code;
refactoring follows on green. Inside the cycle only the tests the change
touches run; the wider suites run where the preset's tiers put them (a story's
close, the feature's close), and they catch what the selection of touched
tests missed.

## Consequences

- The rule and the feature-cadence preset change together: `claude/CLAUDE.md`
  lands with the dotfiles bump to the preset version whose `speckit-tasks` and
  `speckit-implement` follow this cycle, so no release of either contradicts
  the other.
- More red runs than the batch: one per case, each over the tests it touches.
- **Reopen when** a measured feature run shows one case at a time costs more
  than the batch with no gain in the faults its tests catch. (Until 0003 this
  named an eval of the preset, which feature-cadence 2.0.0 removed.)
