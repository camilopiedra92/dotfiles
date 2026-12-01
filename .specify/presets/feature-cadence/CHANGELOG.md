# Changelog

All notable changes to this preset are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

## [Unreleased]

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
