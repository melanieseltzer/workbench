---
name: plan-project
description: >-
  Helps individuals and teams plan and ship projects, including work that
  depends on other teams. Use when the user needs to define a first release,
  turn scope into an ordered build plan, identify what can start or is blocked,
  review a plan, draft a handoff for a work item, or reconcile a plan after a
  decision, implementation, or release changes.
---

# Plan a project

Start at the step the user asked for. Use the relevant sources that exist, such
as a rough idea, README, spec, design, code, issues, or discussions. A short
plan in the reply can be the whole deliverable. Flag missing evidence when it
changes a decision.

## From first version to release

1. **Define the first useful version.** Say who it helps, what they can do, and
   how to check that it works. Pull the first cut from agreed scope when there
   is one. For a rough idea, propose a first cut, state the assumptions, and
   show what can wait. Ask only for decisions that materially change what can
   ship or what to start.
2. **Order work by what has to be true first.** Start with the cheapest step
   that unlocks useful work. Show what can start independently, what is
   blocked, and what would unblock it. Plan UI and service work together when
   the team owns both. For an outside dependency, name who owns it, the
   decision or deliverable needed, and what it blocks. Distinguish what can be
   built or previewed now from what can ship to users.
3. **Record decisions where people already look.** Use the README, spec,
   issues, or another established project home. Give each decision or open
   question one home and link to it from affected work. Note the reason for a
   settled decision. For an open question, capture who can answer it, any
   provisional assumption, and the work it affects. Leave scope and status
   where the project already keeps them.
4. **Reconcile when the facts change.** Compare the current plan with the
   decision, code, or release evidence that changed. A merge verifies that
   code landed. Use release or deployment evidence to tell what users can
   actually use, and say when that is unknown. List the decisions, work, and
   dependencies affected, then update the relevant sources when authorized.
   Verify the updates and leave a short account of what is done, what is
   pending, and what can start next.

Start with these outputs for the common cases.

| Project | Starting output |
| --- | --- |
| Solo, with a rough idea or README | A checkable first version, what can wait, and the next useful step. |
| One team, with a spec and tracker | An ordered set of outcomes for both UI and service, with checkable acceptance criteria and real dependencies. |
| Across teams, with a changing dependency | What can ship, what can start or be previewed now, and the outside decisions and availability needed for live integration. |

## Add detail when it changes the work

- Use a **data contract** when ambiguity at an interface could change the
  first release, implementation, or coordination. Use a **separate questions
  tracker** when decisions across owners or conversations are getting lost.
  See [document guidance](references/documents.md) for both and for separate
  proposals or implementation plans when those serve different readers.
- Use a **proof of concept** when a technical unknown could change what you
  build or whether you can ship. Use **mocked and live milestones** when a
  reliable draft interface lets meaningful work or review happen before live
  integration. See [work breakdown guidance](references/tickets.md) for when
  to use these and how to draft and order work.
- For a **review**, check the agreed outcome, written decisions, relevant
  evidence, and repo precedent. Surface only issues that could materially
  affect scope, correctness, or release. Rank them by impact, cite the source,
  and flag where a decision is needed. Give a confidence level and what would
  change it when asked. Keep settled decisions unless new evidence affects them.
- For **one work item**, use the sources that exist and map the plan to the
  item's outcome and checks. When sources conflict, use the agreed work item
  for scope and surface anything that would change its acceptance criteria.
  Use an established place for a saved plan, or draft it in the reply. Check
  the result against the acceptance criteria and relevant repo checks.
- For a **handoff**, use [Hand off a work item](references/prompts.md#hand-off-a-work-item)
  to draft a standalone prompt with the scope, checks, settled decisions, and
  dependencies.

Use the [review and audit prompts](references/prompts.md) when asked for a
fresh-session prompt or when reconciling several shared sources.

## Work within the user's request

Follow the user's and project's formats and conventions. With no ticket
template, draft a short title, the outcome, checkable acceptance criteria, and
any blocking dependency. If a tool or destination is unavailable, use the
sources you can read and provide drafts in the reply.

Reviews and audits report first. Confirm the scope of approved edits and
apply only those edits. Get explicit authorization for tracker changes and
for posting comments or sending messages. Follow the project's ownership and
assignment conventions. For a new document or tracker, propose its home before
creating it when the user has yet to specify one.
