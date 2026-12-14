---
name: plan-project
description: >-
  Defines a checkable first release, orders work by dependency, and reviews
  or updates project plans. Use when turning an idea or spec into a build plan,
  deciding what can ship or start now, drafting project tickets or work-item
  handoffs, or checking what changed, what shipped, and what remains in the plan.
---

# Plan a project

Start at the step the user asked for. Use the relevant sources that exist, such
as a rough idea, README, spec, design, code, issues, or discussions. A short
plan in the reply can be the whole deliverable. Flag missing evidence when it
changes a decision.

## Plan the release

1. **Define the first release.** Say who it helps, what they can do, and how
   to check that it works. Use the agreed scope when available. For a rough
   idea, propose a first release, state the assumptions, and show what can
   wait. Ask only for decisions that change what can ship or what to start.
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
   Report what is done, what is pending, and what can start next.

Start with these outputs for the common cases.

| Project | Starting output |
| --- | --- |
| Solo, with a rough idea or README | A checkable first release, what can wait, and the next useful step. |
| One team, with a spec and tracker | An ordered set of outcomes for both UI and service, with checkable acceptance criteria and real dependencies. |
| Across teams, with a changing dependency | What can ship, what can start or be previewed now, and the outside decisions and availability needed for live integration. |

## Add detail when it changes the work

- Use a [data contract](references/documents.md#data-contract) when interface
  ambiguity could change the release, implementation, or coordination. Use a
  [separate questions tracker](references/documents.md#open-questions) when
  decisions across owners or conversations are getting lost. See the guidance
  for [proposals](references/documents.md#proposal) and
  [implementation plans](references/documents.md#implementation-plan) when
  those documents serve different readers.
- For **tickets and milestones**, follow [the work breakdown guidance](references/tickets.md).
  Use a [proof of concept](references/tickets.md#proof-of-concept) when a
  technical unknown could change what you build or whether you can ship. Use
  [mocked and live milestones](references/tickets.md#milestones) when a reliable
  draft interface lets meaningful work or review happen before live integration.
- For a **review**, check the agreed outcome, written decisions, relevant
  evidence, and repo precedent. Surface only issues that could materially
  affect scope, correctness, or release. Rank them by impact, cite the source,
  give a confidence level for each finding, and flag decisions. Keep settled
  decisions unless new evidence affects them.
- For **one work item**, use the sources that exist and map the plan to the
  item's outcome and checks. When sources conflict, use the agreed work item
  for scope and surface anything that would change its acceptance criteria.
  Use an established place for a saved plan, or draft it in the reply.
- For a **handoff**, use [Hand off a work item](references/prompts.md#hand-off-a-work-item)
  to draft a standalone prompt with the scope, checks, settled decisions, and
  dependencies.

When asked to draft a prompt for another session, use the template for
[reviewing a plan](references/prompts.md#review-a-plan-or-work-item) or
[reconciling after a change](references/prompts.md#audit-after-a-change).
When approved changes span several shared sources, follow
[the reconciliation checks](references/prompts.md#applying-an-approved-reconciliation-across-shared-sources).

## Check the result

Compare the draft with the agreed outcome, acceptance criteria, settled
decisions, and relevant repo checks. Verify that each work item has a
checkable outcome and each blocker names the prerequisite and affected work.
Back claims about what users can access with release or deployment evidence.
Correct discrepancies and recheck the affected parts. Surface conflicts that
need a decision. For shared updates, check the proposed changes against the
current sources before writing. Re-read each updated destination to confirm
it reflects the agreed change.

## Work within the user's request

Follow the user's and project's formats and conventions. With no ticket
template, draft a short title, the outcome, checkable acceptance criteria, and
any blocking dependency. Put tickets and prompts drafted for pasting in fenced
`markdown` blocks. If a tool or destination is unavailable, use the sources
you can read and provide drafts in the reply.

For reviews and audits, report the findings and proposed edits first. Apply
edits the user has authorized, including in the original request.
Get explicit authorization for tracker changes, posting comments, or sending
messages. Follow the project's ownership and assignment conventions. For a new
document or tracker, propose its home before creating it when the user has yet
to specify one.
