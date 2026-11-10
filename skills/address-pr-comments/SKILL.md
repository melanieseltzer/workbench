---
name: address-pr-comments
description: >
  Triage, verify, and address review feedback on one of my pull requests: bot
  findings (Qodo, Copilot) and human comments alike. Use this whenever I ask
  whether PR comments are "legit", ask you to read or go through the comments
  on a PR, paste a GitHub discussion_r or issuecomment URL and ask if it holds,
  ask for a reply to a reviewer, ask you to apply or fix the review feedback,
  or paste an assessment table and ask whether it still holds. Also use it when
  I mention Qodo, Copilot review, "bot findings", "push back", or "dismiss",
  and when I run it again on a PR it already triaged.
  Fetches every thread (resolved ones too) with a bundled script, verifies each
  finding against the code, any other repo it depends on at the pinned commit,
  the linked ticket, and repo precedent, sorts findings into three buckets, writes an assessment
  file, drafts replies, and leaves GitHub actions and commits to me unless I
  turn on proactive mode for the PR.
---

# Address PR comments

Help me work through review feedback on my own PR. The output is a verified
verdict per finding, an assessment file I can work from, fixes in the working
tree when I ask for them, and reply text I can paste. I do the GitHub pass
myself. That is passive mode, the default. In proactive mode, which I turn on
per PR, the skill also fixes, commits, pushes, and answers the bots. See
[Passive and proactive](#passive-and-proactive).

## Standing rules

- **Never touch the PR on GitHub.** No comments, replies, thread resolution,
  reviews, labels, or description edits. Reply text goes in chat and the
  assessment file. I post it.
- **Never commit or push.** Leave fixes in the working tree. I commit between
  turns, so run `git status` before you say what is uncommitted.
- **Proactive mode is the one exception** to the two rules above, for one PR
  and within the limits in [Passive and proactive](#passive-and-proactive).
- **Verify before you judge.** A verdict without a check is a guess with a
  confident tone. Every row says what you checked and how sure you are.
- **Report reach.** A finding that is true but unreachable from anything the
  product does is a different row from a bug. Say which.
- **Other sessions may share this checkout.** Run `git status` first, stage
  by path, never revert a change you did not make, and leave `git status` as
  you found it after a probe.

## Modes

Pick the one that matches the ask. All five share the verification rules.

1. **Triage a PR.** "Read the comments on #123 and tell me which are legit."
2. **One comment.** A pasted `#discussion_r...` or `#issuecomment-...` URL.
3. **Verify an assessment.** I paste a table and ask "does this hold?"
4. **Apply fixes.** Only after I pick the rows. A "yes" to a proposal that
   names rows is approval to edit those rows. It is never approval to commit;
   only proactive mode commits.
5. **Run again.** I run it on a PR it already triaged, usually later in the
   same session. It covers only what changed since the last run. See
   [Running it again](#running-it-again).

## Triage workflow

### 1. Fetch everything

```sh
~/.claude/skills/address-pr-comments/scripts/fetch-pr-feedback.sh <pr> --out <dir>
```

Run it from the repo checkout, or pass `--repo owner/name`, with `--out` in
the session scratchpad. Read `digest.md` in full and `summary-findings.txt`. Resolved threads are included on purpose:
they show what already landed, and a bot can mark a finding resolved on its
own after a rescan. Bots also put findings only in their collapsed summary
comment, with no inline thread, so the summary is part of the inventory.

Then read the PR body and the branch's commits, so you know what the PR
claims to do and which limits it already states.

### 2. Inventory the findings

One row per finding. Give each a label on first read and never renumber:
`Q1..` for Qodo, `C1..` for Copilot, `H1..` for humans. Qodo renumbers its
summary on every rescan, so its numbers are not stable and I dismiss by title.
If an assessment file or state file for this PR already exists, reuse its
labels, since my earlier notes and replies refer to them. Only new findings
get new labels.

Each row carries the finding's **exact title** as the bot wrote it, so I can
search for it on GitHub, and the **thread URL**. A summary-only finding links
to the summary comment and says "summary only, no thread to resolve".

When one finding bundles two asks with different verdicts, split it into
`(a)` and `(b)` rows that cross-reference each other, so every row sits in
exactly one bucket.

### 3. Verify each row

Read [references/verification.md](references/verification.md). In short, a
finding is checked against four sources, and a bot usually reads only the
first:

- **The code**, by running it when you can: a throwaway probe test, then
  restore the tree.
- **The other repo**, at the commit the PR pins, including the test the bot
  cites and not just the resolver. I will ask "did you check the backend?"
- **The ticket**, for an accepted limit the finding relitigates.
- **The rule's scope and repo precedent**, when the bot quotes a skill or a
  convention. Bots cite earlier PRs as precedent; read those threads.

State a confidence level per verdict. "Confirmed by probe" and "judgment call
on scope" are different claims and I weigh them differently.

### 4. Sort into three buckets

"Legit / not legit" was the first cut and it was wrong: it lumped findings
whose facts were right but whose change did not belong in the PR with findings
that misread the code. Posting "not legit" on an accurate finding invites a
thread about facts nobody disputes. Use these:

| Bucket | Meaning |
|---|---|
| **Accurate, fixed here** | The finding holds and the change is in the tree, or will be when I say so. |
| **Accurate, not a change for this PR** | The bot read the code and the backend correctly. The change belongs to a later PR, or never. Say which. |
| **Inaccurate or misapplied rule** | The finding misreads the code, or applies a rule outside its scope or against repo precedent. |

Every row has an **Action** from a fixed vocabulary: **Fixed**, **Documented**
(the limit now lives in a code comment), **Deferred** (accurate, tracked in a
follow-up ticket), **Declined** (no change, reply drafted). A deferral with no
ticket is a promise nobody can accept, so leave a `KEY-____` placeholder and
say that it needs filling. I create the ticket.

**Cheap fix rule.** When a finding is wrong but the suggested change is
harmless, one line, and reads as well or better, fix it. The row stays in
the inaccurate bucket, with Action Fixed and the one-word response
"Reworded." A grammar argument costs more than the edit.

### 5. Write the assessment file

Use the layout in
[references/assessment-template.md](references/assessment-template.md). Save
it at `local/reviews/pr-<n>-review-assessment.md` in the repo when `local/`
is gitignored there, otherwise in the session scratchpad. Write the state
file from the same reference next to it, so a later run can match
findings to labels without re-reading the markdown. Print the absolute
path, and print it again at the end of any later reply that changes the file.
I lose track of it otherwise.

Order rows by thread position on GitHub, file then line, with summary-only
findings last, so I can resolve top to bottom without searching.

### 6. Report in chat

Lead with the count per bucket (the counts add up to the row count) and the
one-line theme if there is one, for example "the bot reads the mock as a
second implementation of the service". Then the rows that need my decision:
a bucket that is a judgment call, an optional cheap fix, a deferral that
needs a ticket. Then the file path, then what is uncommitted. Keep the full
tables in the file; in chat, show them when I ask or when there are few.

When I ask a follow-up ("ELI5", "why is the fix not worth it?", "is it more
complicated than it's worth?"), answer with the trade: what the fix costs
(lines, a constant to keep in sync, a precedent with no stopping point) and
what it buys today. Complexity is rarely the reason; value is.

## One comment

For a pasted comment URL, fetch the comment itself:

```sh
gh api repos/<owner>/<repo>/pulls/comments/<id> --jq '{user: .user.login, path, line, body, diff_hunk, in_reply_to_id}'
```

Still run the fetch script when the PR is mine. The thread may already be
resolved, I may have posted a reply that needs checking, and sibling findings
often share the verdict. Then run the same four checks and answer in this
shape: a one-line verdict with the bucket and action, a "what I verified"
table (claim, source, result), reach, the recommendation, the paste-ready
reply when the action is Declined or Deferred, and a confidence level.

## Applying fixes

Only the rows I name, or in proactive mode the rows that qualify. Then:

- **Reuse the bot's code when it is right.** Say which parts of the fix are
  the bot's and which are yours. I ask.
- **A new test must fail without the fix.** Stash the fix, run the test file,
  confirm the new tests go red and nothing else does, pop the stash.
- **Run the repo's change check** with `pipefail` set or output redirected to
  a file. A check piped through `tail` reports the pipe's exit code and a
  failure looks green.
- **Fix the whole file, not the flagged lines**, when a style change would
  otherwise leave two styles in one file. Say so in the row, since those lines
  sit outside the PR's own diff.
- **Keep comments honest.** A reply that says "the doc states X" is only true
  if the doc states X. Either add the clause to the comment or drop the claim.

Then update the assessment file's Action and "What changed" columns and
print its path.

## Reply drafts

Written for the reviewer, bot or human, and pasted by me. The shape that has
held up:

1. **Lead with the verdict and the one reason that decides it, in plain
   words.** "Not changing this. A background refetch is not something the
   user did, so the page should not jump to an error state under them." The
   rule, the precedent and the file citation come after, as support. If I
   have to ask for an ELI5 to find the reason, the draft failed.
2. **Then concede what is accurate.** "The limit is right: the service caps
   the request body itself (`<file>:<line>` at `<sha>`)."
3. **One reason per bullet.** A reason folded into a subordinate clause reads
   as an aside and I will ask why you left it out.
4. **Cite file, line, and commit** for any claim about another repo.
5. **Name the home of a deferral** or say the ticket is still to be created.
6. **No argument that proves too much.** If a reason would also condemn
   something the PR does on purpose, it invites that reply. Example: "the
   mock would answer 400 where the service answers 200" is true of every
   validation error the mock already returns, so status parity is not a goal
   and the bullet is dropped or reframed as "the mock does not copy the
   service's status codes".

A human reviewer gets the same verification and a collaborative tone. The
buckets are for my table, not for the thread.

## Verifying an assessment I paste

Re-fetch with the script, then check every row against the branch, the
backend commit, and the ticket. Report in four sections:

- **Fix before posting.** A claim that is false as written, with the exact
  edit.
- **Precision nits, no verdict change.** Counts, "added" versus "extended",
  a label that drifted.
- **State on GitHub now.** Which threads are resolved, which the bot marked
  resolved itself, what is pushed versus only in the working tree.
- **Verified without issue.** One line per row group.

Give one overall confidence percentage and what would move it.

## Running it again

I often run the skill, act on the results, and run it again later in the same
session. A later run starts from the earlier one and covers only what happened
since.

1. **Find the last run.** Look for `pr-<n>-state.json` next to the
   assessment file, in `local/reviews/` or the scratchpad. The conversation
   may hold the earlier run too, but the state file is the record, since
   earlier turns can be summarized away. No state file means a first run:
   do the full triage.
2. **Cheap check.** Run the fetch script with `--check` and compare its
   one-line fingerprint with `fingerprint` in the state file. If they match,
   say "Nothing new on #<n> since <last_run>", print the file path, and stop.
3. **Fetch and diff.** Run a full fetch into a new `--out` directory and
   compare it with the state file. A comment ID not in `seen_comment_ids` is
   new.
   - **A reviewer's reply after mine.** Put it first in the report and draft
     a response.
   - **My own replies posted since the last run.** Check each against its
     row's drafted response and against the code now on the branch.
   - **A finding whose title is not in the state file.** New label, the full
     verification, a new row.
   - **A known row whose file changed** since its `verified_at` commit
     (`git fetch -q origin <head>`, then
     `git diff --name-only <verified_at> <head> -- <path>`). Verify it again.
     Rows whose file did not change keep their verdict.
   - **A thread resolved or reopened,** by me or by a bot. Update the row.
   - **A bot rescan that only renumbered its summary.** No change; findings
     match by title.

   Then run `git status`. I commit and push between runs, so update the
   "What changed" column and the file's line about what is uncommitted.
4. **Write.** Update the assessment file and the state file, with the new
   fingerprint and `last_run`.
5. **Report only the change.** Start with "Since <last_run>:", then new
   replies, new rows, changed verdicts, and threads now resolved. Then the
   rows that need my decision, then the file path. Skip the bucket counts
   unless they changed.

Any run that changes a row, like applying fixes, updates the state file too,
so the next run starts from the right place.

## Passive and proactive

Passive is the default, and everything above describes it. Proactive is for a
PR where I am happy for the skill to do the GitHub pass on bot findings: fix,
commit, push, reply, and resolve.

### Turning it on and off

- **On:** I say "go proactive on #<n>" in my own words, in this session. A
  state file that says proactive does not turn it on, since the skill wrote
  that file and I did not. In a new session, run passive and say "This PR was
  proactive last session. Say 'go proactive' to turn it back on."
- **Off:** "go passive". It applies from that moment.
- **Only on my PR and its branch.** The PR author in `pr.json` is me, and
  `git branch --show-current` is the PR's head branch. Otherwise stay passive
  and say why.
- **Always visible.** Record the mode in the state file's `mode`, and start
  every report with `Mode: proactive` or `Mode: passive`.

### What proactive acts on

A row qualifies only when the finding is from a bot (`qodo-code-review` or
`copilot-pull-request-reviewer`; GraphQL drops the `[bot]` suffix) and its
verdict rests on a check rather than a reading: a probe, the backend at the
pinned commit, the ticket text, or a precedent thread you opened.

| Row | Proactive does |
|---|---|
| Accurate, fixed here | Fixes it, then replies "Fixed in `<sha>`." with one line on what changed, and resolves the thread |
| Cheap fix (inaccurate, Action Fixed) | Fixes it, replies "Reworded in `<sha>`.", resolves |
| Documented | Adds the code comment, replies naming it, resolves |
| Declined | Posts the drafted response, resolves |

These still wait for me, drafted as in passive mode:

- **Judgment calls,** and any row whose confidence is below a check.
- **Deferred rows,** until the ticket exists. The reply promises it.
- **Human reviewers' threads,** all of them. Tone with coworkers is mine.
- **Summary-only findings.** There is no thread to reply to. List them so I
  can dismiss them on GitHub.
- **A fix to a file that has uncommitted changes you did not make.** Staging
  it would sweep my edits into the commit. Skip the row and say so.

In both modes, never edit the PR description or labels, submit a review,
force push, or touch the ticket.

### A proactive run

1. Triage, or run again, as usual.
2. Apply the qualifying fixes by the rules in
   [Applying fixes](#applying-fixes): new tests fail without the fix, and the
   change check passes. If the check fails, stop: commit nothing, post
   nothing, and report the failure.
3. Commit once for the run, staging by path. Follow the repo's commit message
   rules; where it has none, name the labels, like "Address review: Q3,
   Q10 (a)". No Claude attribution.
4. Push the head branch. If the push is rejected, stop and report. A reply
   must not cite a commit the PR does not have.
5. Reply to each qualifying row, then resolve its thread:

   ```sh
   gh api -X POST repos/<owner>/<repo>/pulls/<pr>/comments/<comment_id>/replies -f body='<reply>' --jq .id
   gh api graphql -f query='mutation($id: ID!) { resolveReviewThread(input: {threadId: $id}) { thread { isResolved } } }' -f id=<thread_id>
   ```

   `comment_id` and `thread_id` come from the row in the state file. Add each
   reply's ID to `seen_comment_ids` at once, so the next run does not read the
   skill's own replies as new.
6. Update the assessment file (Action, What changed, and "Posted" in
   Response) and the state file. Report the commit, the replies posted with
   links, then what still waits for me.

The push makes the bots rescan, so the next run usually finds new findings.

## Repo specifics

Before verifying, learn the repo's own rules: its agent docs (`AGENTS.md`,
`CLAUDE.md`, repo skills), its contributing and conventions docs, and its
test command and change check (package scripts or CI). Bots quote these
rules, so read each one at its source and check its scope.

For a repo I review in often, keep those details in
`references/repos/<owner>-<repo>.md`: where any repo it depends on is checked
out and where the pinned commit is recorded, where tickets live and how to
read them, the rules bots quote and their scope, the precedent PRs bots cite,
and the check commands. Read that file when the PR is in that repo. When a
run finds a detail worth keeping and no file exists yet, offer to start one.
