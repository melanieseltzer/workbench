# Tickets

Follow the project's ticket instructions, including its title format and template. Use the guidance below for decisions the project leaves open.

Write the outcome. When using the default format, ask before adding a section beyond those listed here for the ticket type.

Link to plans where they help the reader. Leave out activity logs, sections that repeat linked docs, sub-issue plumbing, and counts you can't verify.

## Titles

Keep titles short and use sentence case. Start build, planning, and spike titles with a verb.

- For build work, name the outcome the ticket delivers.
- For planning, name the decision to settle.
- For a spike, name the question to answer.
- For bugs, describe the observed failure. Include the condition that triggers it when that helps identify the issue.

## Ticket format

1. Start without a header. Give the problem or question, where it came from with a link, and the outcome the ticket should deliver. Give each its own short paragraph.
2. Add `### Context:` when a line or two linking a plan, precedent, or mechanism to copy helps the reader. Keep file paths, helper names, and other mechanics out of the ticket.
3. Under `### Acceptance criteria:`, include the checks a reviewer needs to verify the outcome. Point to the linked design or contract for details it already covers. Copy a detail when it's settled or the reviewer needs it right there. Check whether a likely change in the design or contract would make the bullet false.

## Build tickets

Name what will change. Write acceptance criteria that show what a user or reviewer can do or observe when the work is done.

[Example](./examples/tickets.md#build-tickets)

## Planning tickets

Name what needs to be decided and what the decision unlocks. Write acceptance criteria a reviewer can verify in the linked design, plan, or decision record. Include the next step or any blocker when it affects what can start.

[Example](./examples/tickets.md#planning-tickets)

## Spike tickets

Name one question and the decision its answer will inform. Set a time limit and describe the smallest check that could answer the question.

Under `### Acceptance criteria:`, say where to record the evidence, what it supports, and the recommended next step. A result that rules out an approach counts. If the time runs out before the question is settled, record what remains unknown and what would settle it.

[Example](./examples/tickets.md#spike-tickets)

## Bug tickets

Describe what happened, link the report or evidence, and say what should happen.

Add `### Steps to reproduce:` when you have a sequence someone can follow. Include any setup needed to trigger the bug. If the bug hasn't been reproduced, say what was reported and what's still unknown.

Use the acceptance criteria to check that the reported failure is fixed and cover related behavior the fix could affect.

[Example](./examples/tickets.md#bug-tickets)
