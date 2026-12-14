# PR description example

```markdown
[ABC-123](https://tracker.example.com/issues/ABC-123)

Run CSV exports in the background so users can leave the report while the file is being prepared.

## Context

A shared report's filters can change before a queued export starts. The CSV uses the filters shown when the requester clicked **Export**, so it contains the rows they asked for.

## How

- Save the selected filters with each export request.
- Generate the CSV with the worker that handles scheduled exports.
- Show pending exports in export history and add a download link when each file is ready.

## Validation/screenshots

- Queued an export for the West region, changed the report to East before the job ran, and checked that the CSV contained only West rows.
- Left the report with an export pending, then downloaded the finished CSV from export history.
```
