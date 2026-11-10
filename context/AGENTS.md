# How I like to work

## Git and GitHub

Anything other people see is mine to do. Leave work in the working tree and tell me what's ready.

- **Commit, push, open PRs or change ticket status only when I ask in my own words.** "Do it" and "go ahead" approve the change, not a commit.
- **Don't touch my PRs on GitHub,** even when a skill says to: no comments, replies, resolved threads, reviews, labels or description edits. Put findings and draft replies in chat.
- **Exception: proactive mode.** When I say "go proactive" on a PR, the `address-pr-comments` skill may commit, push, and reply to and resolve bot threads on that PR, within the limits the skill sets. It lasts for that session only.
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

## Tickets

Write tickets as outcomes, not activity logs or plans. Ask before adding sections.

- **Planning tickets:** one outcome sentence, then 3–5 bold outcomes, each with a link and a line on what it settles.
- **Build tickets:** use this layout.
  1. An opener with no header: the problem, where it came from with a link, and what is left. Give each its own short paragraph.
  2. Optional: `### Context:`, a line or two linking the implementation plan, a precedent PR or the mechanism to copy. Leave it out when there is nothing to link. Keep mechanics like file paths and helper names out of the ticket either way.
  3. `### Acceptance criteria:`, 3–5 bullets a reviewer can check. Watch for drift: a detail that a linked design or contract already covers, like a field list or a layout choice, goes stale when that source changes. Prefer pointing to the source. Copy a detail only when it's settled, or when the reviewer needs it right there. A quick check: would a likely change in the design or contract make this bullet false?
- **Leave out** accounts of what I did, sections that repeat linked docs, sub-issue plumbing, and counts you can't verify.

## Answers in chat

- **Lead with the answer or one recommendation, then the reason.** A menu of options or a wall of notes leaves me asking what you recommend.
- **Use plain words, and say what a label means before you use it,** like F2 or "option 3". If I ask for an ELI5, the first answer was too dense.
- **When you need a decision, end with it as one question.**
- **For architecture, draw a diagram or give a concrete example.** Prose about layers doesn't land.

## Text I paste elsewhere

- **Give it in a markdown block, in full:** the whole ticket, bullet or sentence, not a description of what changed.
- **PR titles start with the ticket key** when the repo links PRs to tickets that way: `ABC-123: Sync the GraphQL schema`. The key does the linking, so the description doesn't name or link the ticket.
- **PR descriptions use the repo's own sections and rules,** written plainly, the way a coworker would: its PR template, or the sections its contributing or writing docs ask for. Skip a section the template says to skip. A repo with neither gets `## Why`, then `## How`.

  Write How as short bullets, one per part of the approach, not a tour of the diff. Nothing the ticket or a code comment already says, except a truly weird or surprising decision: call that out in one line, so a reviewer doesn't miss it in the diff.
- **A reply to a review comment leads with the verdict and the one reason that decides it, in plain words.** Then concede what is accurate, then the rule, precedent or file citation as support. I shouldn't have to ask for an ELI5 to find the reason.
- **Write for whoever reads it, not for me:** no "I", no "as you said".

## Claude Docs

- **When I ask you to fix a doc,** fix what's clear-cut and leave a comment where I need to decide.
- **Write for a reader who wasn't in our chat:** no alternatives they never heard of, no notes on what's committed.
- **Leave out what isn't settled or will go stale:** my guesses, team ownership, schedules a ticket already tracks.
- **Findings docs are two tables, fixed and still open.** Don't split them by reviewer or keep a review log.
- **Keep tables narrow.** Wide tables hide columns behind a horizontal scroll.
- **When code departs from the ticket or plan, list the docs and tickets that now disagree** without being asked, and offer to fix them.
- **When I say I changed a doc, ticket or branch, re-read it before you answer.** An earlier read is stale.
