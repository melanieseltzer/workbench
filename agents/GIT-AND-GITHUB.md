# Git and GitHub

## Approvals

- Commit, push, open a PR, or change ticket status only when I ask for that specific action in my own words. Treat a bare "do it" or "go ahead" as approval to edit the working tree.
- Leave updates to my existing PRs to me. That includes comments, replies, reviews, thread resolution, labels, and description edits. Put findings and draft replies in chat, even when a skill suggests posting them.

## Branches and commits

- Before creating a branch, run `git branch --show-current`. If it prints a branch name, use that branch unless it's `main` or an old merged branch.
- Keep AI credit out of commits and PRs. Leave out credit lines for the agent, including `Co-authored-by` trailers.
- Start commit messages with the subject. Leave off ticket keys and prefixes like `feat:` unless the repo requires them. Check the commitlint config or contributing docs for a requirement. A pattern in commit history alone doesn’t make it a rule.

## PR titles and descriptions

Follow the repo's rules for PR titles and descriptions, including its PR template and contributing or writing docs. Use these defaults for anything the repo leaves open.

Start the title with the ticket key when the repo links PRs that way. A title might be `ABC-123: Sync the GraphQL schema`.

1. If there's a ticket, put its linked key on the first line.
2. Briefly describe the change without a heading. Explain why only when it isn't obvious. A change like “Sync schema” can stand on its own.
3. Add `## Context` only when the reviewer needs extra context.
4. Under `## How`, use short bullets, one per part of the approach. Leave out a tour of the diff and anything the ticket or a code comment already says. If a decision will surprise the reviewer, call it out in one line.
5. Under `## Validation/screenshots`, say what you verified and include screenshots when applicable.

[Example PR description](./examples/pull-request.md)
