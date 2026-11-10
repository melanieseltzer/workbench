# plan-project

Plan and steer a multi-week build that depends on another team's work, from "where do I begin" to shipped. Claude gathers the state of the world, keeps four documents with one job each, runs reviews, cuts tickets by area, and reconciles everything when the backend ships something real.

It reports first and edits only when you say go. It never commits, pushes, or touches GitHub. It writes to Linear only when you ask.

## Use it

Ask in plain words, or type `/plan-project`.

| You want | Ask |
| --- | --- |
| A starting point | "I've been asked to build X. Here's the RFC, prototype and Linear project. Where do I begin?" |
| A review of a doc | "Review my proposal." Then "fix what's clear-cut, comment on the rest." |
| Tickets | "How would you break this down? What tickets would you create?" |
| A prompt for a fresh session | "Give me a prompt to work on ABC-123," or "…to re-audit everything." |
| A check on a ticket plan | "Review this plan and give me your confidence level." |
| A catch-up after the backend ships | "The backend PR merged. Audit my docs and tickets against it." |
| What's left | "What's outstanding now?" |

## The loop

1. **State of the world:** what exists, where frontend meets backend, the unknowns, and next steps.
2. **The documents:** data contract, proposal, implementation plan and open questions tracker. Each has one job.
3. **Review loop:** critical findings only, fix what's clear-cut, comment on the rest.
4. **Proof of concept and tickets:** for a new technical path, a branch that's never merged, then tickets in three milestones: Foundation, Mocked and Live.
5. **Per ticket:** ticket plan, review with confidence, build, review against the ticket plan.
6. **Reconcile:** audit against what shipped, then fix code, tickets, docs and tracker in one pass.

## What's in this folder

| Path | What it is |
| --- | --- |
| [`SKILL.md`](./SKILL.md) | The loop and the standing rules Claude follows. |
| [`references/documents.md`](./references/documents.md) | The four documents: job, layout and rules for each. |
| [`references/tickets.md`](./references/tickets.md) | Planning ticket, proof of concept, milestones, and reusing other people's tickets. |
| [`references/prompts.md`](./references/prompts.md) | Templates for doc review, ticket plan review, audit, comparison and ticket prompts. |

Ticket, PR and chat formats come from the preferences in [`context/AGENTS.md`](../../context/AGENTS.md), so they aren't repeated here.
