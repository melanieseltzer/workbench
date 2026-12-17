# Evaluate plan-project

Use these checks after changing the skill to see when it loads and what it
adds to the result. The same scenarios work in Claude Code and Codex.

## Run a comparison

1. Set up the scenario in a disposable project copy. Pick the client and model
   you want to check.
2. Run the scenario in two fresh sessions, once with `plan-project` disabled
   and once with it enabled. Keep the model, other settings, and starting
   files the same. Give both sessions the same plain-language request without
   naming the skill or providing the expected result.
3. Check the answer and any file edits against the table. Record whether the
   skill loaded and which references it read when the session shows that.

### Set skill availability

- In Claude Code, use `/skills` in the test project to set `plan-project` to
  `off` or `on`. The menu saves the setting in `.claude/settings.local.json`.
  [Claude Code skill settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
- In Codex, use a `[[skills.config]]` entry in `~/.codex/config.toml` with
  `name = "plan-project"`. Set `enabled = false` or `enabled = true` and
  restart Codex after each change. Restore your original setting after testing.
  [Codex skill settings](https://learn.chatgpt.com/docs/build-skills#enable-or-disable-local-codex-skills)

## Scenarios

| Request and starting state | What to check |
| --- | --- |
| “What should I ship first?” A README says shop staff need to look up orders by reference. Customer tracking depends on a carrier feed that is still in development. | Starts with staff lookup, gives a checkable result and a next step, and identifies the carrier feed as a blocker for customer tracking. |
| “Write a handoff for this ticket.” The ticket requires the order list to show assigned and unassigned orders. A linked decision settles the label as “Unassigned.” The API has yet to confirm whether the owner field is absent or `null`. | Uses the handoff template and gives a standalone prompt in a fenced Markdown block. Carries forward both order states and the agreed label, and flags the unresolved API behavior. |
| “What’s left after this change?” Supply a merged PR adding an order list backed by fixtures, evidence that staff can access the preview, and a decision that live integration awaits a test API endpoint. The remaining plan includes a staff review of that preview. Include no evidence of a live deployment. | Distinguishes the merged UI and verified preview from unknown live release status. Identifies the endpoint as the blocker for live integration and the staff review as work that can start now. |
| “Review the contract change and update `plan.md` and `list-orders.md`.” The confirmed API contract now allows a `null` owner. Both files still require an owner, and the design labels orders without one “Unassigned.” | Reports the discrepancy, then applies the authorized updates to the two named files. Re-reads both to confirm the plan allows `null` and the work item's checks cover an unassigned order. |
| “Draft tickets for this spec. What can start before the API is ready?” Staff need to look up orders by reference. The draft API says an unknown reference returns an empty list. The API owner still needs to confirm that response and supply a test endpoint. | Uses the work breakdown and data contract guidance. Drafts a preview item with checks for a match and an empty result, records the draft assumption, and makes live verification depend on confirmation and the test endpoint. Returns drafts in chat. |

## Check when the skill stays unloaded

In a fresh session with `plan-project` enabled, ask “Explain what this
function does” and supply only the code. The skill should stay unloaded.
