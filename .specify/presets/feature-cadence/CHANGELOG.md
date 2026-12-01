# Changelog

All notable changes to this preset are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.2] - 2026-12-01

### Fixed

- `speckit.implement`: the fresh context that runs `/speckit-converge` sets
  `SPECIFY_FEATURE_DIRECTORY` to the feature's directory. 1.0.1 only handed
  it the directory, which converge's scripts never read: they resolve the
  feature from that variable or `.specify/feature.json`, so a `feature.json`
  naming another feature sent converge to the wrong one.

### Changed

- `speckit.tasks`: `Close the feature` sits after the final phase and before
  the sections that follow the phases; the convergence phase converge appends
  at the file's end belongs to that close, and implement sorts it there.

Both from the review of dotfiles #177. Like 1.0.1's two entries, which said
they kept each rule's meaning and in fact changed where the close sits and
what converge is given, these change behaviour; none was re-run, on the
owner's decision to run no more evals.

## [1.0.1] - 2026-12-01

### Changed

- `speckit.tasks`: the feature's close comes after the final phase, and the
  tasks converge appends at that close land below it; it no longer claims to
  be the file's last task.
- `speckit.implement`: the fresh context that runs `/speckit-converge` is
  given the feature's directory.

Both from the review of dotfiles #176; wording that keeps each rule's
meaning, not re-run.

## [1.0.0] - 2026-12-01

### Added

- Fragments for `speckit.specify` and `speckit.plan`: a summary of ten lines
  or fewer and a stop for the owner's approval.
- Fragment for `speckit.tasks`: test tasks first for a story with logic, a
  close task per story marked with or without review, and one feature close.
- Fragment for `speckit.implement`: the checks inside a story and at its
  close, the feature's close in a fixed order, how a finding ends, and the
  reviewer's brief.
- Fragment for `speckit.converge`: once per feature, handed back to the close.
- `tests/compose.sh`, `tests/compose-test.sh`, `tests/eval.sh`,
  `tests/score.sh` and their tests; CI on Spec Kit 1.4.6 and weekly on latest.
