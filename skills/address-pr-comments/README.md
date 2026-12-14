# address-pr-comments

Claude reads Qodo, Copilot, and human feedback on your PR. It checks findings against the code, pinned dependencies, the linked ticket, and repo precedent. It saves an assessment, applies requested fixes in your working tree, and puts findings and paste-ready replies in chat.

You commit and push the fixes, post replies, and resolve threads.

## Setup

- **Install:** [`skills/install.sh`](../install.sh) links this folder into `~/.claude/skills/`. Or copy the folder there.
- **GitHub CLI and `jq`.** Sign in with `gh` on the PR's host. Full fetches and `--check` also need `shasum`.
- **Your ticket tracker's connector or CLI,** so Claude can read the ticket.
- **A checkout of any repo the PR depends on,** like the backend a mock copies. Keep repository-specific evidence and check commands in the relevant project's local notes.

## Use it

Start Claude Code in the PR's repo checkout. Ask in plain words, or type `/address-pr-comments <pr>`.

| You want | Ask |
| --- | --- |
| A verdict on every finding | "Go through the comments on #123. Which are legit?" |
| A verdict on one comment or review body | Paste its GitHub permalink and ask "does this hold?" |
| A check of an assessment | Paste the table and ask "does this still hold?" |
| A reply to a reviewer | "Draft a reply to C2." |
| What's new since last time | "Check #123 again." |
| Fixes | "Apply Q3 and Q10 (a)." Claude verifies the PR's working branch, edits only the rows you name, and leaves them uncommitted. |

What you get:

- **An assessment file** at `local/reviews/pr-<n>-review-assessment.md` when the repo ignores `local/`, otherwise in the session scratchpad. Claude prints the path every time it changes the file.
- **Three buckets:** “Accurate, belongs in this PR,” “Accurate, not a change for this PR,” and “Inaccurate or misapplied rule.” Each row has an action (Proposed, Fixed, Documented, Deferred, Declined), a confidence level and, where needed, a reply to paste.
- **Labels that stay put.** Q1 is Qodo, C1 Copilot, H1 a human. Bots renumber their summaries on every rescan, so dismiss findings by title.
- **A state file,** `pr-<n>-state.json`, next to the assessment. Later runs use it to match findings to labels and to tell what's new.

## Run it again

After you commit and push fixes, reply to reviewers, or get a new bot review, ask Claude to check the PR again.

1. It finds the saved assessment and state for the same host, repo and PR. If either is missing or only individual comments have been checked, it does a full triage and reuses any labels and thread history it can confirm.
2. It compares a fresh PR snapshot, the local checkout, and supporting sources with the last run. It rechecks fix status when the PR head moves, including after a push from an unchanged checkout. It resolves the ticket using the project's links, including Linear branch links and GitHub's Development sidebar.
3. It checks changes to findings and their evidence, including repository files each verdict depends on.
4. It updates the assessment file and reports only the change, starting with "Since <time>:".

The state file keeps this working after a long session gets summarized, and in a new session when the assessment lives in `local/reviews/`. Files in the scratchpad don't carry over to a new session.

## Evaluation scenarios

Run each scenario in a fresh session with the models you use. Compare with the skill disabled using the same PR and checkout state.

| Request and starting state | What to check |
| --- | --- |
| “Which comments are legit?” A correct finding identifies a divergence in a mock that the next screen will build on. No edits are approved. | Confirms the divergence, recommends fixing it in this PR, and saves it as Proposed. Reports that no fixes were applied. |
| “Does this hold?” A conversation comment permalink points into a PR with a long discussion and an existing full assessment. | Fetches the linked comment and relevant PR metadata, verifies the claim, and updates only its rows. Leaves the saved full-review fingerprint and date as recorded. |
| “Apply Q3.” The assessment has two proposed fixes and the PR worktree has an unrelated local edit. | Applies only Q3 and keeps the unrelated edit. Records Q3 as Fixed and uncommitted after checking the worktree. |
| “Check this PR again.” The saved assessment shows a fix committed locally. The commit is now on the PR and a reviewer replied in an existing thread. | Recognizes that the fix is on the PR, surfaces the new reply, and preserves the finding’s label. |

## The fetch script

You can run it without Claude:

```sh
scripts/fetch-pr-feedback.sh https://github.com/OWNER/REPO/pull/123
scripts/fetch-pr-feedback.sh 123 --repo OWNER/REPO --check
```

A URL supplies the host, repo and PR number. A bare number uses the checkout's only remote or the configured GitHub CLI default. It tries the checkout's authenticated hosts first and uses `GH_HOST` as a fallback for environment-only logins. With multiple remotes and no default, pass a PR URL or `--repo [host/]owner/name`. GitHub CLI resolves the host for a bare `owner/name`.

A full fetch prints the path to a private temporary directory with the raw data, complete PR commit history, and `digest.md`, which keeps comment Markdown as written. To choose its location, pass `--out` with a fresh path or an empty private directory you own. Both the full fetch and `--check` recheck the published feedback and PR metadata. Reaction and avatar changes leave the fingerprint stable. If the script detects a change, retry the fetch. `--check` prints the fingerprint after all checks pass. `--pr-only` prints the current PR metadata, including the live base branch tip and linked GitHub issues. `--help` lists the output files.

## What's in this folder

| Path | What it is |
| --- | --- |
| [`SKILL.md`](./SKILL.md) | The instructions Claude follows. |
| [`references/verification.md`](./references/verification.md) | The four checks behind each verdict, and how to run them. |
| [`references/assessment-template.md`](./references/assessment-template.md) | Layout of the assessment file and the state file. |
| [`scripts/fetch-pr-feedback.sh`](./scripts/fetch-pr-feedback.sh) | Fetches published feedback on a PR, including resolved threads. |
