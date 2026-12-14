# plan-project

Decide what to ship first and turn it into a plan you can build from. Start
with what you have, whether that’s a rough idea and a README, a team spec and
issue tracker, or an API another team is still building.

The skill helps you define a first version you can check, order work by what
needs to happen first, and record decisions where people already look. When the
scope or implementation changes, use it to check what actually shipped and
update what’s left.

## Use it

Copy the whole `plan-project` folder into your agent’s skills directory, then
ask for `plan-project` in plain words. Use whatever sources and project tools
you already have. The skill can draft a plan in the reply and asks for approval
before applying proposed changes from a review or audit.

| Your project | What to ask | What you get |
| --- | --- | --- |
| Something you’re building for yourself | “Here’s my rough idea and README. What should I ship first, and how do I start?” | A first version you can check, what can wait, and a first step. |
| A feature your team owns end to end | “Here’s our spec and issue tracker. Help me turn the scope into a build plan.” | An ordered set of UI and service outcomes with checkable acceptance criteria. |
| Work that depends on another team | “I own the frontend and the API is still changing. What can ship, what can I start, and what do I need from them?” | A first release, safe work to start now, and the decisions and dependencies that affect live integration. |

You can also ask for a plan review, a handoff for a single work item, or a
check of what changed and what’s left after a decision or release.

## When the plan needs more detail

- Write a **data contract** when ambiguity about an interface could change the
  build or release.
- Run a **proof of concept** when a technical unknown could change the approach.
- Keep a **separate questions tracker** when decisions are getting lost across
  owners or conversations.
- Use **mocked and live milestones** when mock-backed work or review can move
  ahead while the live dependency is still being built.

## Evaluation scenarios

Run each scenario in a fresh session with the models you use. Compare with the skill disabled using the same source material.

| Request and starting state | What to check |
| --- | --- |
| “What should I ship first?” A README describes a rough idea and two audiences. | Proposes one checkable first version with an audience, a next step, and an assumption about the other audience. |
| “Write a handoff for this ticket.” The ticket has acceptance criteria, a linked decision, and one unresolved dependency. | Selects the skill from the handoff request and produces a standalone prompt that carries forward the scope, checks, decision, and dependency. |
| “What’s left after this change?” The UI merged against a mock and live integration has no deployment evidence. | Traces the merged work and states what users can access only where release evidence supports it. Identifies what can start and what still blocks live integration. |

[Skill instructions](./SKILL.md) · [Documents](./references/documents.md) ·
[Work breakdown](./references/tickets.md) · [Review, handoff, and audit prompts](./references/prompts.md)
