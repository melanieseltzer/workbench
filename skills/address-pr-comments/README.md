# address-pr-comments

Triage and verify review feedback on your own PR: Qodo and Copilot findings and human comments. Claude checks each finding against the code, any repo it depends on at the commit the PR pins, the linked ticket, and repo precedent. It writes an assessment file to work from while you resolve threads, and drafts replies for you to paste.

By default it never posts to GitHub, resolves threads, commits or pushes. You do the GitHub pass yourself. For a PR where you'd rather it handled the bots too, turn on [proactive mode](#passive-and-proactive).

## Setup

- **Install:** [`skills/install.sh`](../install.sh) links this folder into `~/.claude/skills/`. Or copy the folder there.
- **`gh` and `jq`:** `gh` signed in with access to the PR's repo.
- **Your ticket tracker's connector or CLI,** so Claude can read the ticket.
- **A checkout of any repo the PR depends on,** like the backend a mock copies. Notes for a repo you review in often go in `references/repos/<owner>-<repo>.md`; the skill offers to start one.

## Use it

Start Claude Code in the PR's repo checkout. Ask in plain words, or type `/address-pr-comments <pr>`.

| You want | Ask |
| --- | --- |
| A verdict on every finding | "Go through the comments on #123. Which are legit?" |
| A verdict on one comment | Paste a `#discussion_r…` URL and ask "does this hold?" |
| A check of an assessment | Paste the table and ask "does this still hold?" |
| A reply to a reviewer | "Draft a reply to C2." |
| What's new since last time | "Check #123 again." |
| Fixes | "Apply Q3 and Q10 (a)." Claude edits only the rows you name and leaves them uncommitted. |

What you get:

- **An assessment file** at `local/reviews/pr-<n>-review-assessment.md` when the repo ignores `local/`, otherwise in the session scratchpad. Claude prints the path every time it changes the file.
- **Three buckets:** accurate and fixed here, accurate but not a change for this PR, and inaccurate or misapplied rule. Each row has an action (Fixed, Documented, Deferred, Declined), a confidence level and, where needed, a reply to paste.
- **Labels that stay put.** Q1 is Qodo, C1 Copilot, H1 a human. Bots renumber their summaries on every rescan, so dismiss findings by title.
- **A state file,** `pr-<n>-state.json`, next to the assessment. Later runs use it to match findings to labels and to tell what's new.

## Run it again

The usual cycle: run it, fix and reply, push, wait for the bots to rescan, then run it again in the same session. A later run picks up where the last one stopped.

1. It finds the last run's state file. If there is none, it does a full triage.
2. It checks a one-line fingerprint of the PR. If nothing changed, it says "Nothing new since <time>" and stops.
3. Otherwise it fetches the feedback and handles only what is new: reviewer replies, your own replies, new findings, rows whose file changed since they were checked, and threads resolved or reopened.
4. It updates the assessment file and reports only the change, starting with "Since <time>:".

The state file keeps this working after a long session gets summarized, and in a new session when the assessment lives in `local/reviews/`. Files in the scratchpad don't carry over to a new session.

## Passive and proactive

Passive is the default: Claude reports, fixes only the rows you name, and leaves GitHub to you.

Say "go proactive on #123" and, for that PR and the rest of the session, Claude also does the GitHub pass on bot findings:

- Fixes every bot finding whose verdict rests on a check (a probe, the backend at the pinned commit, the ticket, a precedent thread), not just a reading.
- Runs the change check, commits once, and pushes. If the check fails, it stops and posts nothing.
- Replies on each of those bot threads ("Fixed in `abc123`." or the drafted decline) and resolves them.

It still leaves these to you, with drafts:

- Judgment calls.
- Deferrals that need a ticket.
- Every human reviewer's thread.
- Summary-only findings, which have no thread.
- Files that have uncommitted edits it didn't make.

It never edits the PR description or labels, submits a review, force pushes, or touches the ticket.

Every report starts with `Mode: proactive` or `Mode: passive`. Say "go passive" to switch back. A new session always starts passive, even if the state file says the PR was proactive.

Proactive mode needs a matching exception in your global Claude rules if they forbid commits or GitHub writes. Without it, those rules win.

## The fetch script

You can run it without Claude:

```sh
scripts/fetch-pr-feedback.sh 123 --out /tmp/pr-123   # everything, plus a readable digest.md
scripts/fetch-pr-feedback.sh 123 --check               # one-line fingerprint, writes nothing
```

Run it from the repo checkout, or add `--repo owner/name`. `--help` lists the files it writes.

## What's in this folder

| Path | What it is |
| --- | --- |
| [`SKILL.md`](./SKILL.md) | The instructions Claude follows. |
| [`references/verification.md`](./references/verification.md) | The four checks behind each verdict, and how to run them. |
| [`references/assessment-template.md`](./references/assessment-template.md) | Layout of the assessment file and the state file. |
| [`scripts/fetch-pr-feedback.sh`](./scripts/fetch-pr-feedback.sh) | Fetches every thread, review and comment on a PR. |
