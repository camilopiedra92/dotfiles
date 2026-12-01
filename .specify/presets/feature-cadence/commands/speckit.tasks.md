## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins.

- **Tests first.** This replaces "Tests are OPTIONAL" above. A story with
  logic of its own — a branch, a computation, a parse, a state change — gets
  test tasks written from its acceptance scenarios, placed before its
  implementation tasks. A story that is only wiring gets none, and neither do
  getters, wrappers or one-line delegations.
- **A close task per story.** Each story's phase ends with a close task,
  marked `with review` when later stories build on it — a story that defines
  an interface, a schema or a contract another story consumes — and
  `without review` otherwise. The Foundational phase ends with one too, and
  always `with review`: every story builds on it. For example:
  `- [ ] T020 [US2] Close US2 without review`, or, with no story label,
  `- [ ] T009 Close the foundational phase with review`.
- **A close task for the feature.** After the final phase comes
  `- [ ] T0nn Close the feature`, with no story label. The tasks converge
  appends at that close land below it, and belong to it.
- A close task names no file: it is the one exception to the file path the
  checklist format above asks of every task.

What a close runs belongs to `/speckit-implement`: the tasks name the close
and do not restate its steps.
