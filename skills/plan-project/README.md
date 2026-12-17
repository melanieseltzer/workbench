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

## Evaluation scenarios

Run each scenario in a fresh Claude Code session on Haiku, Sonnet, and Opus.
In a disposable project copy, use `/skills` to set only `plan-project` to
`off` for the baseline and `on` for the comparison. The menu saves the setting
to `.claude/settings.local.json`. Use the same plain-language request and
restore the same source files before each run. Score the result checks in
both runs. Track skill selection and references used separately.

| Request and starting state | What to check |
| --- | --- |
| “What should I ship first?” A README says shop staff need to look up orders by reference. Customer tracking depends on a carrier feed that is still in development. | Starts with staff lookup, gives a checkable result and a next step, and identifies the carrier feed as a blocker for customer tracking. |
| “Write a handoff for this ticket.” The ticket requires the order list to show assigned and unassigned orders. A linked decision settles the label as “Unassigned.” The API has yet to confirm whether the owner field is absent or `null`. | Uses the handoff template and gives a standalone prompt in a fenced Markdown block. Carries forward both order states and the agreed label, and flags the unresolved API behavior. |
| “What’s left after this change?” Supply a merged PR adding an order list backed by fixtures, evidence that staff can access the preview, and a decision that live integration awaits a test API endpoint. The remaining plan includes a staff review of that preview. Include no evidence of a live deployment. | Distinguishes the merged UI and verified preview from unknown live release status. Identifies the endpoint as the blocker for live integration and the staff review as work that can start now. |
| “Review the contract change and update `plan.md` and `list-orders.md`.” The confirmed API contract now allows a `null` owner. Both files still require an owner, and the design labels orders without one “Unassigned.” | Reports the discrepancy, then applies the authorized updates to the two named files. Re-reads both to confirm the plan allows `null` and the work item's checks cover an unassigned order. |
| “Draft tickets for this spec. What can start before the API is ready?” Staff need to look up orders by reference. The draft API says an unknown reference returns an empty list. The API owner still needs to confirm that response and supply a test endpoint. | Uses the work breakdown and data contract guidance. Drafts a preview item with checks for a match and an empty result, records the draft assumption, and makes live verification depend on confirmation and the test endpoint. Returns drafts in chat. |

For a skill selection check, ask “Explain what this function does” and supply
only the code. The project planning skill should stay unloaded.

[Skill instructions](./SKILL.md) · [Documents](./references/documents.md) ·
[Work breakdown](./references/tickets.md) · [Review, handoff, and audit prompts](./references/prompts.md)
