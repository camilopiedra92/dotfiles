## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins.

The owner approves the spec before `/speckit-plan` runs. A mistake here costs
more than one found in the diff, so this is where a person looks.

End the completion report with a summary of ten lines or fewer: what will be
built, the decisions taken, and what was left out. Then ask the owner to
approve the spec, and stop. Do not run `/speckit-clarify` or `/speckit-plan`
in the same turn: an instruction given before the summary existed is not an
approval of it.
