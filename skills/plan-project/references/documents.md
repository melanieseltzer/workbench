# The four documents

Each doc has one job. When something doesn't fit a doc's job, it goes in
another doc, or in the issue tracker.

| Put it in | When it is |
| --- | --- |
| Data contract | A data point the UI shows, and where it comes from |
| Proposal | A decision, or something frontend needs from backend |
| Implementation plan | How we build it: file paths, mechanics, rollout steps |
| Open questions tracker | Anything not settled, from any source |
| Issue tracker | Status, phases, milestones, ownership, dates |

Link to the issue tracker for status, phases and delivery dates so they have
one source.

## Data contract

**Job:** say what the API will serve the UI for the first cut, so frontend and
backend can agree on it. The prototype designs the whole experience. This doc
cuts it down to what will ship.

Layout:

- One short intro: what the doc covers, and how to read the columns.
- A section per page (list, then detail), and on the detail page a section
  per tab.
- One table per section, one row per data point the design shows:

| Data point | First cut | Source | Notes |
| --- | --- | --- | --- |
| What the UI shows, in the UI's words | Yes, or Later | The API that serves it, or Open | What it means, plus a link to its tracker row if it's open |

Rules:

- List every data point, including ones that come later. Mark later ones in
  the First cut column. Don't use a status that reads two ways ("Not planned"
  could mean "never").
- Source names the API only, like "the REST API" or "the GraphQL API". Leave out
  the backend's internals (which store, which service). "Open" means it's in
  the first cut and the backend hasn't said which API serves it yet.
- Write in plan tense: this is what will happen.
- Give enough detail that a row makes sense at a glance. No invented
  shorthand.
- When the doc goes to the backend, take out frontend-only decisions such as
  query shapes and polling.
- Every open row links to its tracker row.

## Proposal

**Job:** the decisions, and the seam with the backend. It's the review target,
so it stays at the decision level.

Outline:

1. One-sentence summary of the eventual state, plain enough to quote. For
   example: "The schema in the package defines what's available. Each frontend
   query picks the fields it needs, and codegen gives each query a type with
   exactly those fields."
2. One diagram of the new pieces and how a request flows through them.
3. What frontend builds: a short table, one row per piece.
4. Decisions: one line each, with the reason. Record a rejected alternative
   only when a reader would otherwise raise it, and introduce it as if they've
   never heard of it.
5. Where frontend meets backend: a table of what frontend relies on from the
   backend.
6. A link to the data contract and the open questions tracker.

Leave out: file paths, PR counts, phases, the order of work, and anything
"to be decided" (that's a tracker row).

## Implementation plan

**Job:** everything a session needs to build the tickets. Decisions moved out
of the proposal stay here with their detail, so nothing is lost.

Outline (use what applies):

- Big picture: diagrams of the request path and the build pipeline.
- Developer experience: what a developer does to add a field or a page, and
  what runs automatically.
- Code layout, with the repo precedent each part follows.
- Errors and partial data: what fails together and what fails alone.
- Mocks: how the UI runs without the backend, and how to see each failure
  state.
- Rollout: the project's preview and access controls, and how existing
  behavior is preserved until cutover.
- What we need from the backend, as a list of asks.

Leave out: open items (they go to the tracker), phases and milestone numbers
(they're in the issue tracker), and a log of reviews.

## Open questions tracker

**Job:** the one home for everything not settled. Other docs link to it
instead of listing questions.

Layout:

- An Open table for backend questions, and a separate one for design and
  product questions, so each person can work through just their own table.
- A Resolved table under them.
- Detail stays inside each row, so the reader doesn't jump around the doc.
- Few columns, so the table fits the page without a horizontal scroll.

| Question | What we're going with for now | What this means | Needed by | Answer |
| --- | --- | --- | --- | --- |

Rules:

- "What this means" says in plain words what the answer changes for the
  frontend: extra loading states, a page that waits, a ticket that moves.
- "Needed by" names the ticket the answer blocks, never a date. Dates live in
  the issue tracker.
- Write questions as asks to a team, never "questions for <person>".
- When an answer changes another doc, make that edit, then move the row to
  Resolved with the answer.
- Document a stated intent as intent ("the backend intends to serve both API
  versions") until it's confirmed.
