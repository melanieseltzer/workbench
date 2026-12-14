# Tickets

Write the outcome. Ask before adding sections.

Leave out activity logs, plans, sections that repeat linked docs, sub-issue plumbing, and counts you can't verify.

## Titles

Use the project's title format when it has one. Otherwise, keep titles short and use sentence case. Start build, planning, and spike titles with a verb.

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

### Example

**Title** `Run manual CSV exports in the background`

```markdown
Users have to stay on a report until a manual CSV download starts.

The [background export plan](https://docs.example.com/plans/background-csv-exports) calls out manual report exports as the remaining gap.

Run manual exports in the background so users can leave the report and download the finished file later.

### Context:

Follow the [scheduled CSV export flow](https://docs.example.com/designs/scheduled-csv-exports) for how exports appear in history.

### Acceptance criteria:

- Starting a manual CSV export adds a pending entry to export history.
- The finished CSV can be downloaded from export history after leaving the report.
- The CSV uses the filters selected when the export was requested, as defined in the [export contract](https://docs.example.com/contracts/csv-exports).
```

## Planning tickets

Name what needs to be decided and what the decision unlocks. Write acceptance criteria a reviewer can verify in the linked design, plan, or decision record. Include the next step or any blocker when it affects what can start.

### Example

**Title** `Define the background CSV export flow`

```markdown
Users have to stay on a report until a manual CSV download starts.

The [draft design](https://docs.example.com/designs/background-csv-exports) proposes background exports. The export history flow and failure behavior are still open.

Settle the first-release scope so the team can draft the build tickets.

### Context:

Use the [scheduled export flow](https://docs.example.com/designs/scheduled-csv-exports) as the starting point for export history.

### Acceptance criteria:

- The design shows where users start a manual export and find it while it's pending or ready.
- The [export contract](https://docs.example.com/contracts/csv-exports) records which filters apply when a shared report changes while an export is queued.
- The design shows what users see when an export fails and says whether retry is in the first release.
```

## Spike tickets

Name one question and the decision its answer will inform. Set a time limit and describe the smallest check that could answer the question.

Under `### Acceptance criteria:`, say where to record the evidence, what it supports, and the recommended next step. A result that rules out an approach counts. If the time runs out before the question is settled, record what remains unknown and what would settle it.

### Example

**Title** `Check whether the scheduled export worker can use request-time filters`

```markdown
A shared report's filters can change while a manual CSV export is queued. The file needs to reflect what the user requested.

The [export contract](https://docs.example.com/contracts/csv-exports) calls for request-time filters. The build plan depends on whether the scheduled export worker can use those filters.

Spend up to half a day checking whether the worker can generate a CSV using the filters supplied with the export request.

### Acceptance criteria:

- The ticket records the result of trying one export whose report filters change while it's queued, or what blocked the check.
- The write-up says whether the CSV used the original filters and calls out anything the check couldn't establish.
- The [build plan](https://docs.example.com/plans/background-csv-exports) links the result and records whether to reuse the worker, change the approach, or run a specific follow-up check.
```

## Bug tickets

Describe what happened, link the report or evidence, and say what should happen.

Add `### Steps to reproduce:` when you have a sequence someone can follow. Include any setup needed to trigger the bug. If the bug hasn't been reproduced, say what was reported and what's still unknown.

Use the acceptance criteria to check that the reported failure is fixed and cover related behavior the fix could affect.

### Example

**Title** `Queued CSV exports use filters applied after the request`

```markdown
A queued CSV export can pick up filters that changed after the user clicked **Export**.

In the [support report](https://support.example.com/requests/1042), an export requested for West contained East rows after a teammate edited the shared report.

The CSV should use the filters that were active when the export was requested.

### Steps to reproduce:

1. On a shared report with West and East rows, filter to West and request a CSV export.
2. Before the export job starts, use another session to change the shared report filter to East.
3. Download the finished CSV from export history. The file contains East rows.

### Acceptance criteria:

- A queued export keeps its original filters if the requester changes the report before the job starts.
- A queued export keeps its original filters if another user edits the shared report before the job starts.
- An export requested after a filter change uses the updated filters.
```
