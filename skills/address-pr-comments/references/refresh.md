# Refresh a saved assessment

Start with a full assessment when there is no matching full-review fingerprint.
Reuse any matching labels and thread history from single-comment checks.

If the assessment is missing, empty, or unreadable, rebuild it from fresh
evidence even when the fingerprint matches. Reuse labels and thread history
from matching state. Report the rebuild and its path. If the assessment cannot
be saved, report the blocker and keep the previous state.

1. **Compare the PR snapshot and checkout.** Compare the new fingerprint with
   the last successful assessment. Verify the PR worktree as in
   the **Apply the fixes I request** section of `SKILL.md` before checking
   local fix status. In that worktree, read the current branch,
   `git rev-parse --verify HEAD`, and
   `git status --porcelain=v1 --untracked-files=normal`. If the PR worktree is
   unavailable, check GitHub's fix status and report that local status still
   needs verification.

   Recheck fix status if the saved snapshot is missing, the local branch or
   HEAD changed, either snapshot has local edits, or GitHub's PR head changed
   since fix status was last checked. Recheck when that last checked PR head
   is unknown. Compare the relevant patches in the worktree, local commits,
   and GitHub's PR head to tell what is uncommitted, committed locally, or
   pushed. Check the pushed commit even when the reviewed files stayed the
   same after a rewrite.
2. **Recheck supporting evidence.** Re-resolve the ticket using fresh `pr.json`
   and the ticket lookup rules in `verification.md`, linked from `SKILL.md`.
   Compare its association with `pr_ticket` and the PR title and body hashes
   with `feedback.pr`. If any changed or was missing, recheck verdicts that
   depend on PR scope, including rows without a ticket citation. Compare
   revisions for the ticket and other sources, fetching each source once.
   Reverify affected verdicts when a revision changed or was missing. Say
   which verdicts need verification if a source is unavailable.

   If the current PR head differs from a row's `verified_at`, compare its
   `repo_paths` between those commits, fetching the commits from the verified
   head repository if needed. Reverify when a path changed, including
   additions and deletions, or when the path list or comparison is
   unavailable. Reverify any row missing `verified_at`. Check diff-dependent
   verdicts again when the base ref, recorded base commit (`baseRefOid`), or
   live base tip (`liveBaseRefOid`) changed or the saved live base tip was
   missing.
3. **Compare the feedback.** Check thread IDs and statuses and the ID and body
   revision of each thread comment, conversation comment, and review body.
   Reassess additions, edits, and removals. If revisions are missing, recheck
   the current feedback and preserve matching labels.

   - Put a reviewer's reply after mine first in the report and draft a
     response. Check my newly posted replies against their drafts and the
     code now on the branch.
   - Match inline findings by thread ID, and split rows by claim within the
     thread. Match summary-only findings by bot, source, and title. Ignore
     renumbering alone. Give new findings new labels and verify them.
   - Update rows for resolved or reopened threads. Record `reopened: true`
     before replacing a previously resolved status and flag the thread in
     chat.
4. **Save and report the changes.** Update What changed and the assessment
   summary for fix status changes. Save the checkout snapshot, including the
   PR head used to check fix status, after that check succeeds. Update evidence
   revisions, `verified_at`, and `repo_paths` for rechecked verdicts. Save
   `pr_ticket` and the title and body hashes after resolving
   the association and rechecking affected verdicts. Advance `fingerprint`
   and `last_run` once the fetched feedback has been assessed.

   Start the report with "Since <last_run>:" using the previous saved time.
   Cover new replies and rows, changed verdicts and fix status, threads
   resolved or reopened, and decisions I need to make. Include the
   assessment path. Give bucket counts if they
   changed. Say "Nothing new on #<n> since <last_run>" and give the assessment
   path only when there is a readable assessment for this PR, the fingerprint
   and supporting evidence match, no verdict or local fix status needs
   rechecking, and there is no further work in my request.
