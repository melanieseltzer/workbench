# Project documents

Keep decisions and open questions in the project’s existing home when it serves
the people who need them. A README or spec can hold the first release, work
order, and decisions together. Link from other places that need the information.
If the project has an issue tracker for status, owners, and dates, link to those
issues. Give a document a narrower job when its audience or upkeep calls for it.

## Data contract

Use a contract when two pieces of work depend on interface behavior that is
unclear or still changing. This can happen within one team or across teams.
Link the existing schema, spec, or examples when they already say what each
side needs to know.

Record the data and behavior needed for the first release. Include the source,
meaning, and any guarantees that affect the build, such as availability,
permissions, empty or partial results, or failures. Include later features
when their exclusion needs to be agreed. Label draft assumptions and confirmed
behavior, with links to any unresolved decisions. Leave each side’s internal
implementation in its own plan.

For a UI that consumes an API, this can be a short table.

| In the first release | Source or agreement | Behavior that matters |
| --- | --- | --- |
| Item list | Existing list endpoint | An empty list is a valid result. |
| Owner name | Draft response schema | Confirm whether it can be absent. Link the decision that blocks the detail view. |

Organize a larger contract by how readers use it, such as by user flow or
screen. Use terms the readers already know.

## Proposal

A separate proposal earns its place when people need to agree on an outcome,
a design, or ownership while the implementation details are still evolving.
Summarize the first release, relevant choices and reasons, and what each owner
relies on. Link any open decisions and use a diagram if it clarifies how pieces
interact. Put build mechanics in the plan people will build from.

## Implementation plan

Use a separate plan when the work needs enough detail for multiple work items,
builders, or sessions. For smaller work, the existing spec or work item can
hold the relevant detail. Cover the build order, where the code fits, and repo
precedent. Include error behavior, temporary mocks, rollout, and verification
where those affect delivery. Link the agreed scope and decisions so readers can
trace them. Call out the first use of a pattern when the repo has no precedent.

## Open questions

Start with a section in the plan or with issues in the tracker already in use.
Use a separate tracker when questions span enough people or conversations that
answers are being missed or reopened. A row should make sense without the
reader having followed the original conversation.

| Question and who can answer it | Current assumption | What the answer changes or blocks |
| --- | --- | --- |
| Can an item have no owner? Ask the API owner. | The draft response allows it. | Determines whether the detail view needs a missing-owner state. |

Link to the work that needs the answer. When an answer lands, record it and
update the affected scope, contract, or work items. Keep reliable links to
settled decisions so a later session can pick up the work.
