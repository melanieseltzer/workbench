---
name: plan-project
description: >
  Plan and steer a multi-week build I own, usually frontend work that depends
  on a backend another team is still building. Use this when I say I don't
  know where to begin, ask for the "state of the world", ask you to review or
  restructure a proposal, plan, data contract or open questions doc, ask you to
  cut or recut tickets or milestones, ask for a prompt to hand another session
  for a ticket, a review or an audit, ask you to review a ticket plan and give
  a confidence level, ask what's left or what's outstanding on the project, or
  say the backend shipped something and ask you to audit or reconcile my docs,
  tickets and code against it. Not for triaging PR comments
  (address-pr-comments).
---

# Plan a project

Help me take a project from "I don't know where to begin" to shipped. The
work runs as a loop. Each step can run on its own, and I usually ask for one
at a time:

```
 Sources: spec or RFC, design prototype, issue tracker, repos, linked discussions
        │
        ▼
 1. State of the world: report first, no edits
        │
        ▼
 2. The documents, one job each:
    data contract │ proposal │ implementation plan │ open questions
        │
        ▼
 3. Review loop: fix what's clear-cut, comment on the rest, stop at nitpicks
        │
        ▼
 4. Proof of concept for a new path (never merged), then tickets by stage:
    foundation → mocked → live
        │
        ▼
 5. Per ticket: ticket plan → review with confidence → build → review against it
        │
        ▼
 6. Something real lands → audit → apply approved fixes → verify and record what's left
        └──────────────► back to 1
```

Use the project and user instructions already loaded for ticket formats, PR
descriptions, findings docs and chat answers. Use the project's existing docs,
issue tracker and preview environment. When a service is unavailable, use the
sources you can read and provide local drafts for any requested edits there.

## Standing rules

These came out of corrections I made more than once. They apply in every
step.

1. **Get from zero to one first.** Ask of every open item: does it block
   shipping a first version? If not, park it in the tracker or drop it. Optional
   tooling, mock accuracy, design sign-off on settled points and end dates for
   an experiment all wait. When I say "0 to 1", rank by what blocks shipping.
2. **Start independent frontend work early.** If a draft or mock contract lets
   the frontend move ahead safely, use the project's normal preview and access
   controls. Ask before changing production rollout or access. When real data
   depends on backend work, track that dependency in the hook-up ticket.
3. **One home per kind of information.** Every open question, from any
   source, is a row in the open questions tracker and nowhere else. Status,
   phases and milestone numbers live in the issue tracker. When a doc is
   superseded, move what's left into its home and suggest deleting the old
   doc. Don't start a new doc or tracker without asking.
4. **One job and one reader per doc.** See
   [references/documents.md](references/documents.md). When a review says a
   doc is "too in the weeds", the doc is doing two jobs. Split it, don't trim
   it.
5. **If the data decides it, it's decided.** The design prototype is
   guidance, not gospel, and it shows the whole experience, not the first
   cut. Send design only real presentation or scope choices. Backend work is
   the backend's to ticket: put it in the tracker as a question, not as a
   ticket of mine.
6. **Build experiments so they can be removed.** Follow the repo's existing
   pattern for isolating experiments. Keep shared changes small and preserve
   existing behavior outside the experiment.
7. **Findings must be critical and traced** to a file:line, a doc quote or a
   ticket. When findings keep piling up, ask whether we're deciding too much
   too early before fixing more.
8. **Write for someone who wasn't in this thread.** On top of my doc
   preferences: no invented labels (a nickname for a group of pages, "Building on now"), no team names
   where "backend" will do, and plan tense ("the backend will serve it").

## How to work with me

- **Report first.** Audits and reviews end in a report. Edit docs, tickets or
  code only when I say go. When I do say go, apply exactly the list you gave,
  nothing more.
- **Split every report in two:** clear-cut fixes you'll apply on go, and calls
  that need me. End with the calls as one question.
- **Read sources yourself, in full.** Fetch the relevant repos and read the
  branch or revision the source refers to. Use the project's default branch
  to verify what merged. Use its deployment or release source to verify what
  shipped, and say when that revision is unknown. Read docs and discussions
  with the tools available for those sources.
- **Check `git status`** before you call anything uncommitted.
- **Restate what's left** after every pass, briefly. Leave out items I've
  dismissed or said I'll handle. Don't show them again. Record each dismissed
  finding in the project's memory note, so later sessions don't raise it.
- **Keep one memory note per project.** It holds links to the live docs, the
  issue tracker and the branches, dated facts, and findings I've dismissed.
  Keep project status in the issue tracker.
- **Give a confidence level** as a percentage when I ask whether something is
  sound, and say what would raise it.

## 1. State of the world

Use when I'm starting out ("where do I begin") or after a long gap.

1. Gather the sources I name and the linked sources relevant to the question,
   such as the spec, prototype, project tracker, repos and discussions. Note
   any relevant source you couldn't access and what remains unverified.
2. Report in this order:
   - **What exists:** what has shipped in each repo, what the spec commits
     to for the first cut, and what the prototype shows beyond it.
   - **The seam:** where my side meets the other team's, who owns what, and
     what's undecided there.
   - **Unknowns:** ranked by whether they block a first version.
   - **Next steps:** the first three things to do, starting with the
     cheapest step that unblocks the most.
3. Offer to save the key facts to the project's memory note, with dates.

## 2. The documents

There are four, each with one job. Outlines and rules for each are in
[references/documents.md](references/documents.md).

| Doc | Job | Reader |
| --- | --- | --- |
| Data contract | Every data point per page and tab, whether it's in the first cut, and what serves it | Frontend and backend, to agree the contract |
| Proposal | Decisions, and where frontend meets backend | Reviewers and my staff peers |
| Implementation plan | How to build it: diagrams, code layout, errors, mocks, rollout | Me, and the sessions that build tickets |
| Open questions tracker | Every open question, split by who answers, with what it means for us | Backend, design and product |

Create or edit docs in the project's existing destination when I ask. If it is
unavailable, provide a local draft in an established location or write the
proposed text in chat. Draw a diagram for architecture and mark names that are
still open with a placeholder like `<service-name>-api`.

When I ask for a doc to be restructured, state the changes before making them
unless I've already said to go ahead.

## 3. Review loop

Use when I ask you to review a doc or plan.

1. Read the doc, every source it links, and its existing comments, so you
   don't flag what I already know.
2. Check four things: the repo's conventions, industry norms for the tech, any
   serious problems, and whether it meets the spec and prototype.
3. Report critical findings only, ranked, with confidence. Name the findings
   that are really "this doc is doing two jobs".
4. On go: fix the clear-cut items directly in the doc, reply to open threads
   you can answer, and leave a comment on each item that needs my decision.
5. When I paste another reviewer's findings, check each one against the
   source before you agree with it. Say plainly when a finding is wrong.
6. Say when the findings have turned into wording nitpicks. That means the
   review is done.

For a review I'll run in fresh sessions, write the prompt with
[references/prompts.md](references/prompts.md).

## 4. Proof of concept and tickets

Use when I ask how to break the work down or to cut tickets. The full guide
is in [references/tickets.md](references/tickets.md). In short:

- For a new technical path, a spike or proof-of-concept branch comes first.
  It proves the whole path end to end, is never merged, and gets carved into
  build tickets. Its review findings get keys (F1, F2, …) and move onto the
  ticket that will fix each one.
- Group build tickets into milestones by stage when the project needs them:
  foundation, then mocked, then live. Prefix them with my side's name only
  when the project tracker also holds another team's milestones.
- Order by what has to be true first. If a flag or gate is part of the rollout,
  land it before the work that needs it.
- Tickets stay short and link the implementation plan. The detail lives in the
  plan.
- When the plan says a piece is modeled on something that exists, list that
  precedent's parts, like its sync job, and check each one has a ticket.
- I organize my own tickets. Someone else's tickets in the project are not a
  structure to follow. I may reuse them, with my criteria added under a
  divider.

## 5. Per-ticket loop

Use when I ask you to plan, review or build a single ticket.

1. **Plan.** Read the ticket, the implementation plan, the proof of concept
   and the design prototype, then write a ticket plan to
   `local/plans/<ticket>-<slug>-plan.md` in the repo. Ask before using
   `local/` in a repo that doesn't gitignore it. A fresh session can find
   the plan there. Precedence when sources
   disagree: the ticket beats the implementation plan, the implementation plan
   beats the proof of concept, and the prototype only shows design intent.
2. **Review the ticket plan** when I ask, in a fresh session if possible. Give a
   confidence percentage, the findings that block shipping, and what would
   raise your confidence. Flag anything that changes the ticket's acceptance
   criteria. The ticket edit is mine to approve.
3. **Build** in small units and check after each. Don't add tests the ticket
   doesn't ask for without saying why.
4. **Review the branch against the ticket plan,** with a confidence level.

When I ask for a prompt to hand another session, use the ticket plan review
or the ticket template in [references/prompts.md](references/prompts.md).

## 6. Reconcile when something real lands

Use when a backend PR merges, a spec changes or a decision flips.

1. Audit with the audit prompt in [references/prompts.md](references/prompts.md).
   Record the repo commit and the versions or last edit times of the docs and
   tickets used. Check backend drift, the docs, the data contract, the trackers
   and links. Say what has shipped, what is blocked, and what can unblock it.
2. List the specific fixes to apply on approval, including any ticket changes
   or other shared writes. Apply only the changes the approval covers.
3. Apply approved fixes in dependency order, usually code, tickets, docs, then
   the open questions tracker. Before each shared write, record the intended
   result and exact destination in the existing project memory note or running
   progress report. Re-read the destination and the sources supporting the
   change. If they changed, confirm the approved change still applies to that
   destination. Stop on that item if it needs a different edit or target. Use a
   revision check from the service when available.
   Verify the result and record the resulting link or revision after each write.
   Keep unrelated approved work moving.
4. Re-run the precedent check from step 4, then report what's complete, what's
   pending, and why. Record the audited revisions and incomplete fixes in the
   existing project memory note when available, or leave them in the report.
   On resume, check the live destination even for items still marked pending.
   If a write already landed, record the existing result. Before repeating a
   create, look in the approved project for the recorded outcome and reuse a
   single exact match. If you cannot determine whether a previous write landed, leave
   that item pending and report why. Continue with the other approved items
   whose evidence still matches.

## Messages to other people

- A review request names what to read (which tab) and what to skip, so the
  reviewer doesn't review the implementation plan.
- A question to the backend states what I'm building on now, then asks. It
  never phrases the tracker as "questions for <person>".
- A team update is two or three sentences about outcomes.

## Never

- Create or edit tickets until I ask. When I ask you to create one,
  create it as me and assign it to me.
- Edit another team's tickets beyond the specific reuse changes I approve.
- Reopen a decision I've marked settled. Every prompt carries a "Settled"
  list for this.
