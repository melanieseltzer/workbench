# Git and GitHub

- Commit, push, open PRs or change ticket status only when I ask in my own words. "Do it" and "go ahead" approve the change, not a commit.
- Don't touch my PRs on GitHub, even when a skill says to: no comments, replies, resolved threads, reviews, labels or description edits. Put findings and draft replies in chat.
- Keep AI credit out of commits and PRs. Leave out credit lines for the agent, including `Co-authored-by` trailers.
- Start commit messages with the subject. Leave off ticket keys and prefixes like `feat:` unless the repo requires them. Check the commitlint config or contributing docs for a requirement. A pattern in commit history alone doesn’t make it a rule.
- Check the live branch before creating one, with `git branch --show-current`. If it isn't `main` or an old merged branch, use it.

## PR titles and descriptions

Follow the repo's rules for PR titles and descriptions, including its PR template and contributing or writing docs. Use these defaults for anything the repo leaves open.

Start the title with the ticket key when the repo links PRs that way. A title might be `ABC-123: Sync the GraphQL schema`.

1. If there's a ticket, put its linked key on the first line.
2. Briefly describe the change without a heading. Explain why only when it isn't obvious. A change like “Sync schema” can stand on its own.
3. Add `## Context` only when the reviewer needs extra context.
4. Under `## How`, use short bullets, one per part of the approach. Leave out a tour of the diff and anything the ticket or a code comment already says. If a decision will surprise the reviewer, call it out in one line.
5. Under `## Validation/screenshots`, say what you verified and include screenshots when applicable.

### Example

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
