# How I like to work

## Writing

Read [VOICE.md](./VOICE.md) when answering me, drafting text for me to paste, or editing prose.

- When drafting or editing a ticket, also read [TICKETS.md](./TICKETS.md).
- When writing or editing a PR title or description, also read [PR-DESCRIPTIONS.md](./PR-DESCRIPTIONS.md).
- When writing or editing a Claude doc, also read [CLAUDE-DOCS.md](./CLAUDE-DOCS.md).

If you loaded this file through a global symlink, follow the symlink and open the guides beside its target.

## Git and GitHub

Anything other people see is mine to do. Leave work in the working tree and tell me what's ready.

- **Commit, push, open PRs or change ticket status only when I ask in my own words.** "Do it" and "go ahead" approve the change, not a commit.
- **Don't touch my PRs on GitHub,** even when a skill says to: no comments, replies, resolved threads, reviews, labels or description edits. Put findings and draft replies in chat.
- **No AI attribution** in commits or PRs.
- **No type prefix in commit messages,** like `feat:` or `fix:`, unless the repo requires one, such as in a commitlint config or its contributing docs. History that uses prefixes is not a requirement. Start with the subject.
- **Check the live branch before creating one,** with `git branch --show-current`. I often create it first. If it isn't `main` or an old merged branch, use it.

## Reviews

- **Report only findings you've traced to a real failure,** from an input the product can actually produce. For backend data, check what the backend accepts, not just the type.
- **Keep the list short, ranked by reach, with your confidence on each.** I implement findings before asking about them, so a speculative one costs me rework.
- **Check a rule's scope before applying it,** whether a skill, a doc or a reviewer quotes it.
- **When I'm getting a first version out, rank by what blocks shipping.** Something cheap to change later is a note, not a finding.

## Code

- **Name frontend code after what the UI shows,** like list, detail or section, not after the backend's domain words, unless the frontend or the plan already uses them.
- **Before proposing a pattern, show where the app already uses it.** If it would be the first use, say so up front. A new precedent needs my sign-off.
- **Name a ticket in a code comment only when the reader needs it,** like a TODO it closes or a long explanation it holds. The commit and the PR already link the ticket, so a key beside routine code is noise.

## Claude Docs

- **When I ask you to fix a doc,** fix what's clear-cut and leave a comment where I need to decide.
- **When code departs from the ticket or plan, list the docs and tickets that now disagree** without being asked, and offer to fix them.
- **When I say I changed a doc, ticket or branch, re-read it before you answer.** An earlier read is stale.
