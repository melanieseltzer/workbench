# Cutting tickets

Ticket formats (the planning ticket, build tickets, their sections) are in my
writing preferences. This file covers what tickets to cut and how to order
them.

## The planning ticket

Planning is real work, so it gets a ticket. It accounts for the planning time
as outcomes, not as a log of what I did. Cutting the build tickets counts as
part of planning. Its outcomes are the docs it delivered, each linked, with a
line on what each one settles.

## The proof of concept

Before cutting build tickets for a new technical path, cut one spike ticket
that proves the whole path end to end under a mock.

- The branch is reference only and is never merged. Say so in its PR title
  and description.
- Review it, and give each finding a key (F1, F2, …). Fix the clear-cut ones
  on the branch so they carry over cleanly.
- Then carve the branch into build tickets. Each ticket lists the finding
  keys it carries over, and the branch link.
- Keep the branch up to date when a decision changes, so it stays the source
  of truth until the build tickets land.

## Milestones by stage

Group build tickets into a few milestones by stage, in the order the work can
happen. Name each one after what's true of the tickets inside, not a number.
Linear holds the order.

These three usually fit:

- **Foundation:** what has to exist before any page can be built, such as a
  new way to fetch data, mocks, and the rollout flag and gated route.
- **Mocked:** pages built on mock data that follows the data contract, so they
  can be seen behind the flag before the backend lands.
- **Live:** hooking up the real data, then cutover and cleanup of temporary
  routes. Blocked by the backend work.

Leave out a milestone the project doesn't need. A feature that uses data the
app can already fetch may have no Foundation work.

Order inside each milestone by what has to be true first. The gate lands
before any page that needs gating. Mocked tickets that don't need the
foundation can start early.

When the Linear project also holds another team's milestones on a different
cadence, prefix mine with my side's name, like "FE: Mocked", so it's clear
which are mine.

## Build tickets

- One outcome per ticket. Link the implementation plan section and, for UI
  work, the data contract. Keep mechanics in the plan, not the ticket.
- Acceptance criteria are outcomes a reviewer can check, not a restatement of
  the plan.
- A Mocked ticket says it follows the data contract, with mocked data until
  the hook-up ticket lands.
- The hook-up ticket is blocked by the backend tickets it needs. Backend gates
  that have no ticket go in the tracker as a question ("Is this part of
  <ticket>, or does it need its own?"), and the hook-up ticket links those
  rows.
- Don't file tickets that wait on an open answer. Note them in the tracker
  row instead.
- When the plan says a piece is modeled on something that exists, list that
  precedent's parts, like its sync job, and check each one has a ticket or is
  left out on purpose.

## Someone else's tickets

The PM or another team may have filed tickets in the project. They're not a
structure I have to follow.

- Reuse one when it matches a screen or outcome I'm building. Move it into my
  milestone, assign it to me, and add my criteria under a clear divider such
  as "Added by Melanie", so the author isn't surprised.
- Leave their text above the divider alone.
- Don't create tickets for another team's work. Ask them in the tracker.

## When the plan changes

When a decision moves work between tickets:

- Rewrite each affected ticket in full, not as a diff.
- Set the blocking relations to match the new order.
- File a short stub for work that moved out of a ticket before it has a home,
  so the criteria aren't lost.
- List the plan sections that now disagree, and fix them in the same pass.
