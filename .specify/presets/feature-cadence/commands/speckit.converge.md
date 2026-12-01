## Feature cadence

The feature-cadence preset adds this section. It overrides anything above
that it contradicts; where the project's constitution says otherwise, the
constitution wins.

It runs once per feature, at the feature's close, in a fresh context started
by `/speckit-implement`; being started from that close meets the requirement
above that implement has run. Leave the close tasks — each story's, the
foundational phase's and `Close the feature` — out of the intent inventory,
checked or not: what they run, checks and reviews, leaves nothing in the code
to assess.

Its handoff goes back to that close, which sorts what was appended, builds
what closes a gap, and moves on to the whole-diff review. Do not recommend a
follow-up converge run: the cadence has none. A run the owner asks for later
is the owner's call.
