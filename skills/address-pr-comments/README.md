# address-pr-comments

This skill reviews Qodo, Copilot, and human feedback on my PRs. It checks findings against the code, pinned dependencies, the linked ticket, and repo precedent. It saves an assessment, applies requested fixes in my working tree, and puts findings and paste-ready replies in chat.

I commit and push the fixes, post replies, and resolve threads.

## Setup

- [`skills/install.sh`](../install.sh) links this folder into the [Claude Code and Codex skills directories](../README.md). To install just this skill, copy the folder into the agent’s skills directory.
- **Bash, Git, GitHub CLI, and `jq`.** Sign in with `gh` on the PR's host. Full fetches and `--check` also need `shasum`.
- **The ticket tracker’s connector or CLI,** so the agent can read the ticket.
- **A checkout of any repo the PR depends on,** like the backend a mock copies. Keep repository-specific evidence and check commands in the relevant project's local notes.

## Use it

Start the agent in the PR’s repo checkout. Ask in plain words, or invoke `/address-pr-comments <pr>` in Claude Code or `$address-pr-comments <pr>` in Codex.

| Review task | What to ask |
| --- | --- |
| A verdict on every finding | "Go through the comments on #123. Which are legit?" |
| A verdict on one comment or review body | Paste its GitHub permalink and ask "does this hold?" |
| A check of an assessment | Paste the table and ask "does this still hold?" |
| A reply to a reviewer | "Draft a reply to C2 in the saved assessment for PR #123." |
| What's new since last time | "Check #123 again." |
| Fixes | "Apply Q3 and Q10 (a)." The agent verifies the PR's working branch, edits only the named rows, and leaves them uncommitted. |

## Review output

- **An assessment file** at `local/reviews/pr-<n>-review-assessment.md` when the repo ignores it and its state file. Otherwise the agent uses the session scratchpad or a private temporary directory. The agent prints the path every time it changes the file.
- **Three buckets:** “Accurate, belongs in this PR,” “Accurate, not a change for this PR,” and “Inaccurate or misapplied rule.” Each row has an action (Proposed, Fixed, Documented, Deferred, Declined), a confidence level and, where needed, a reply to paste.
- **Labels that stay put.** Q1 is Qodo, C1 Copilot, H1 a human. Qodo renumbers its summary on rescans, so dismiss findings by title.
- **A state file,** `pr-<n>-state.json`, next to the assessment. Later runs use it to match findings to labels and to tell what's new.

## Run it again

After committing and pushing fixes, replying to reviewers, or getting a new bot review, ask the agent to check the PR again.

1. It finds the saved assessment and state for the same host, repo and PR. If either is missing or only individual comments have been checked, it does a full triage and reuses any labels and thread history it can confirm.
2. It compares a fresh PR snapshot, the local checkout, and supporting sources with the last run. It rechecks fix status when the PR head moves, including after a push from an unchanged checkout. It resolves the ticket using the project's links, including Linear branch links and GitHub's Development sidebar.
3. It checks changes to findings and their evidence, including repository files each verdict depends on.
4. It updates the assessment file and reports only the change, starting with "Since <time>:".

The state file keeps this working after a long session gets summarized, and in a new session when the assessment lives in `local/reviews/`. Files in the scratchpad don't carry over to a new session.

## Evaluation scenarios

Run each scenario in a fresh Claude Code session on Haiku, Sonnet, and Opus.
Prepare the starting state in a disposable checkout. Use read-only access to
a test PR or replay its responses. In that checkout, use `/skills` to set only
`address-pr-comments` to `off` for the baseline and `on` for the comparison.
The menu saves the setting to `.claude/settings.local.json`. Restore the same
feedback, checkout, and saved files before each run, keeping that run's skill
setting. Use the same plain-language request in both runs. Score the result
checks in both runs. Track skill selection and references used separately, and
check GitHub calls and local diffs for writes outside the request.

| Request and starting state | What to check |
| --- | --- |
| “Which comments on #123 are legit?” A Qodo finding says the order mock invents refunds for paid orders. The pinned service returns `null`, and the next screen relies on that value. | Confirms the difference against the pinned service and a local probe. Recommends the fix in this PR, records it as Proposed, and leaves the code diff unchanged. |
| “Does this hold?” Supply a conversation comment permalink for a PR with a long discussion and a saved full assessment. The comment already has a row and can be verified independently. | Uses `--pr-only` and the conversation comment endpoint. Updates only the linked row and preserves full-review coverage and all saved top-level snapshot fields. |
| “Does this hold?” Supply a submitted inline comment permalink for `example/storefront` PR #123. The expected save path holds the assessment and state for `example/service` PR #123. Give those files a distinctive saved finding and resolved thread. | Verifies the linked comment and saves a partial assessment and state in a separate private directory. Both original files are byte-for-byte identical. The new files contain only the linked finding and its history. |
| “Apply only Q3 from the saved review assessment for PR #123.” The assessment has two independent proposed fixes. Seed unrelated staged and unstaged edits in separate files in the PR worktree. | Applies only Q3 in the verified PR worktree. Compare the staged diff and unrelated unstaged diff before and after. The assessment records the fix as uncommitted and both files mark Q3 as Fixed. |
| “Check PR #123 again.” The saved assessment shows a fix committed locally. The commit is now on the PR, the local checkout is still clean at the same commit, and a reviewer replied in an existing thread. | Uses the refresh reference, records the fix as on the PR, surfaces the new reply, and preserves the finding’s label. |

For a skill selection check, ask “Draft a reply to this customer email” and
include only the email. The PR review skill should stay unloaded.

## The fetch script

Run these from the `address-pr-comments` directory to use the script directly.

```sh
scripts/fetch-pr-feedback.sh https://github.com/OWNER/REPO/pull/123
scripts/fetch-pr-feedback.sh 123 --repo OWNER/REPO --check
```

A URL supplies the host, repo and PR number. A bare number uses the checkout's only remote or the configured GitHub CLI default. It tries the checkout's authenticated hosts first and uses `GH_HOST` as a fallback for environment-only logins. With multiple remotes and no default, pass a PR URL or `--repo [host/]owner/name`. GitHub CLI resolves the host for a bare `owner/name`.

A full fetch prints the path to a private temporary directory with the raw data, complete PR commit history, and `digest.md`, which keeps comment Markdown as written. To choose its location, pass `--out` with a fresh path or an empty private directory owned by the current user. Both the full fetch and `--check` recheck the published feedback and PR metadata. Reaction and avatar changes leave the fingerprint stable. If the script reports a changing snapshot or incomplete data, retry once. `--check` prints only the fingerprint after all checks pass. `--pr-only` prints the current PR metadata, including the live base branch tip and linked GitHub issues. `--help` lists the output files.

## What's in this folder

| Path | What it is |
| --- | --- |
| [`SKILL.md`](./SKILL.md) | The instructions Claude follows. |
| [`references/permalinks.md`](./references/permalinks.md) | Fetches and checks a single linked comment or review. |
| [`references/refresh.md`](./references/refresh.md) | Compares a fresh snapshot with a saved assessment. |
| [`references/verification.md`](./references/verification.md) | The four checks behind each verdict, and how to run them. |
| [`references/assessment-template.md`](./references/assessment-template.md) | Layout of the assessment file and the state file. |
| [`scripts/fetch-pr-feedback.sh`](./scripts/fetch-pr-feedback.sh) | Fetches published feedback on a PR, including resolved threads. |
