# plan-project

Decide what to ship first and turn that decision into a build plan.
Start with whatever’s available, whether that’s a rough idea and a README, a
team spec and issue tracker, or an API another team is still building.

Define a first release with a checkable result, put work in dependency order,
and record decisions where people already look. When the scope or
implementation changes, check what actually shipped and update what’s left.

## Use it

After running the [Workbench installer](../../README.md#clone-and-install),
ask for `plan-project` in plain words, run `/plan-project` in Claude Code, or
mention `$plan-project` in Codex. The skill can draft a plan in chat. For
reviews and audits, it reports findings first and makes the edits I authorize.

| Situation | What to ask | Expected result |
| --- | --- | --- |
| Solo project | “Here’s my rough idea and README. What should I ship first, and how do I start?” | A checkable first release, what can wait, and a first step. |
| A feature my team owns end to end | “Here’s our spec and issue tracker. Help me turn the scope into a build plan.” | An ordered set of UI and service outcomes with checkable acceptance criteria. |
| Work that depends on another team | “I own the frontend and the API is still changing. What can ship, what can I start, and what do I need from them?” | A first release, safe work to start now, and the decisions and dependencies that affect live integration. |

Also use it to review a plan, draft a handoff for a single work item, or check
what changed and what’s left after a decision or release.

## When the plan needs more detail

- Write a **data contract** when ambiguity about an interface could change the
  build or release.
- Run a **proof of concept** when a technical unknown could change the approach.
- Keep a **separate questions tracker** when decisions are getting lost across
  owners or conversations.
- Use **mocked and live milestones** when mock-backed work or review can move
  ahead while the live dependency is still being built.

[Skill instructions](./SKILL.md) · [Documents](./references/documents.md) ·
[Work breakdown](./references/tickets.md) · [Review, handoff, and audit prompts](./references/prompts.md) ·
[Manual evaluations](./EVALS.md)
