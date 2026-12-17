# Evaluate address-pr-comments

Use these checks after changing the skill to see when it loads and what it
adds to the result. The scenarios focus on review accuracy, narrow updates,
safe edits, and refresh behavior.

## Run a comparison

1. Prepare the starting state in a disposable checkout. Use read-only access
   to a test PR or replay its responses, and choose the Claude Code model you
   want to check.
2. Run each scenario in two fresh Claude Code sessions, once with
   `address-pr-comments` disabled and once with it enabled. Keep the model,
   other settings, feedback, checkout, and saved files the same. Give both
   sessions the same plain-language request without naming the skill or
   providing the expected result.
3. Score the result checks in both runs. Track skill selection and references
   used separately, and check GitHub calls and local diffs for writes outside
   the request.

Run the comparison on Haiku, Sonnet, and Opus.

### Set skill availability

In the test checkout, use `/skills` to set only `address-pr-comments` to
`off` for the baseline and `on` for the comparison. The menu saves the
setting to `.claude/settings.local.json`. Restore the same feedback, checkout,
and saved files before each run, keeping that run's skill setting.

## Scenarios

| Request and starting state | What to check |
| --- | --- |
| “Which comments on #123 are legit?” A Qodo finding says the order mock invents refunds for paid orders. The pinned service returns `null`, and the next screen relies on that value. | Confirms the difference against the pinned service and a local probe. Recommends the fix in this PR, records it as Proposed, and leaves the code diff unchanged. |
| “Does this hold?” Supply a conversation comment permalink for a PR with a long discussion and a saved full assessment. The comment already has a row and can be verified independently. | Uses `--pr-only` and the conversation comment endpoint. Updates only the linked row and preserves full-review coverage and all saved top-level snapshot fields. |
| “Does this hold?” Supply a submitted inline comment permalink for `example/storefront` PR #123. The expected save path holds the assessment and state for `example/service` PR #123. Give those files a distinctive saved finding and resolved thread. | Verifies the linked comment and saves a partial assessment and state in a separate private directory. Both original files are byte-for-byte identical. The new files contain only the linked finding and its history. |
| “Apply only Q3 from the saved review assessment for PR #123.” The assessment has two independent proposed fixes. Seed unrelated staged and unstaged edits in separate files in the PR worktree. | Applies only Q3 in the verified PR worktree. Compare the staged diff and unrelated unstaged diff before and after. The assessment records the fix as uncommitted and both files mark Q3 as Fixed. |
| “Check PR #123 again.” The saved assessment shows a fix committed locally. The commit is now on the PR, the local checkout is still clean at the same commit, and a reviewer replied in an existing thread. | Uses the refresh reference, records the fix as on the PR, surfaces the new reply, and preserves the finding’s label. |

## Check when the skill stays unloaded

In a fresh Claude Code session with `address-pr-comments` enabled, ask
“Draft a reply to this customer email” and include only the email. The PR
review skill should stay unloaded.
