# Breaking down the work

Draft one checkable outcome per work item. Put the work in the project’s
existing tracker when asked, or use an ordered checklist in the plan. Reuse an
existing item when it covers the same outcome. When following a precedent,
check which parts are needed and account for them in the plan.

Order by actual prerequisites. A rollout gate comes before work that needs it.
A UI task with no dependency on a service change can start while that change
is underway. Cover everything within the team’s ownership. For work outside
it, link an existing dependency or record the ask, who can answer it, and what
it blocks. Follow the project’s conventions for work that is waiting on a
decision. A planning ticket fits when the project needs to track planning as
an outcome and has something to link to, such as an agreed first release or
a build plan.

## Proof of concept

Use a time-boxed experiment when the answer could change the approach, size,
or feasibility of the first release and the existing code or a small build
slice cannot answer it cheaply. Name the question, the evidence that would
settle it, and the decision that follows. Test the smallest useful part. An
end-to-end experiment fits when the risk lies in how the pieces work together.

Follow the repo’s way of isolating temporary work and preserving existing
behavior. A disposable branch can serve as a reference when the experiment
will be rebuilt for production. Carry the result and any outstanding fixes
into the build plan. A reference branch needs upkeep only while decisions or
follow-on work still rely on it.

## Milestones

Use milestones when they help people coordinate or review distinct stages.
Foundation, Mocked, and Live are useful when they correspond to actual
prerequisites and review points.

- **Foundation** covers shared prerequisites that gate downstream work.
- **Mocked** covers useful build or review work that can happen against a draft
  interface. Use the project’s preview and access controls if applicable.
  Keep mocks replaceable and record the assumptions that would cause rework if
  they change.
- **Live** covers real integration, verification, rollout, and any cleanup of
  temporary work. Record the exact API behavior or availability needed, who
  owns it, and the release checks. Get authorization before changing production
  rollout or access.

Include only stages the project needs. Within them, let independent work start
as soon as its own dependencies are ready. When one tracker holds milestones
from several teams, name the owner where that helps readers.

### Example

**Input.** Staff need to search for an order by reference. The API team has
shared a draft that covers a match and an empty result. The test endpoint is
still pending.

**Plan.** Build and preview the lookup with fixtures. Staff can enter a known
reference to see its order and an unknown reference to see the empty state.
In parallel, the API team confirms the response format and makes the test
endpoint available. Repeat both checks against that endpoint before enabling
live lookup for staff.

## Build items

Use the project’s template when it has one. Give each item a clear title,
the outcome, checkable acceptance criteria, and any real blocker. Link the
relevant plan section, design, or contract where it already defines a detail.
When a decision moves work between items, update the affected scope, blocking
links, and plan together. Give moved work a home so it stays visible.
