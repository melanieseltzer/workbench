# Assessment file layout

## Contents

- [Assessment template](#assessment-template)
- [State file](#state-file)

## Assessment template

The file is for me to work from while I resolve threads on GitHub. Rows are in
thread order (file, then line), summary-only findings last. Labels are from
the first read and never change. Titles are the bot's exact text. Replace the
example findings, links, and values with evidence from the PR.

````markdown
# PR <n> review assessment

<Reviewer names> findings on [<PR title>](<PR url>).
<Fix status. Use "No fixes applied." when there are no applied fixes. For
applied fixes, state what is uncommitted, committed locally, or on the PR.
Include commit IDs only when verified.>

Rows are in thread order on GitHub. Labels (Q1, C1, H1) are stable; the
bot's summary numbers are not, so dismiss by title.

Actions: **Proposed** (edit pending), **Fixed** (edit applied), **Documented**
(the limit is stated in the code), **Deferred** (accurate, tracked in KEY-____),
**Declined** (no change). A Deferred or Declined row is a block with its
paste-ready reply in a fenced code block.

## Accurate, belongs in this PR

| # | Finding (exact title) | Link | Bot's fix | Why it holds | Action | What changed |
|---|---|---|---|---|---|---|
| Q3 | **Mock orders show made-up refunds** | [thread](https://github.com/example/storefront/pull/123#discussion_r456) | Seed the nullable fields as `null` before overrides | High confidence. A probe found made-up refunds on 3 of 10 paid orders. The mock store generates values for absent keys. | Proposed | No edit applied. |

## Accurate, not a change for this PR

A row with a reply is a block, not a table row: a markdown cell cannot hold
line breaks, and I read the row and copy the reply in one place.

### Q5 · History outages mislabel complete pages · Deferred (KEY-____)

[thread](...)

- **What is accurate:** the service takes the completeness flag from the live page and keeps the history error separate. The mock couples the two.
- **Why not this PR:** the ticket requires the incomplete page to be reachable; the mock reaches it inside the history-outage scenario instead of a new one. The scenario JSDoc now says so.
- **Confidence:** high on the behavior, based on the pinned backend and the ticket. Medium on whether to split the scenario.

```markdown
Deferring to KEY-____. The ticket needs the incomplete page reachable, and the mock reaches it in the history-outage scenario rather than a new one.

- The reading is right: the service takes the completeness flag from the live page alone, and the scenario doc now states that.
```

### Q8 · Oversized queries pass only in mock · Declined

[thread](...)

- **What is accurate:** the mock accepts queries larger than the service allows.
- **Why not this PR:** a mock renders pages and does not copy service guards. Page queries are a few hundred bytes. Permanent decline, not a deferral.
- **Confidence:** high, based on the backend at the pinned commit and the query sizes in the PR.

```markdown
Not changing this. A mock renders pages and does not copy the service's guards, and page queries are a few hundred bytes.

- The limit is right: the service caps the request body (`<file>:<line>` at `<sha>`) and enforces that cap itself.
```

## Inaccurate or misapplied rule

### Q2 · Failure prose uses passive voice · Fixed

[thread](...)

- **Bot's fix:** make the resolver the subject.
- **Why it does not hold:** not passive: "thrown" is a participial adjective after `is`. The reword reads better anyway.
- **Confidence:** high, based on the sentence structure.
- **What changed:** reworded the sentence. The edit is uncommitted. No new test.

```markdown
Reworded.
```

### Q11 · One test mixes list and status checks · Declined

[summary, no thread](...) · dismiss by title inside the summary comment

- **Bot's fix:** split into focused tests.
- **Why it does not hold:** one query, assertions on one response. Qodo's own precedent, #NNNN, declined this split.
- **Confidence:** high, based on the repo's precedent for the same test shape.

```markdown
Not changing this. One scenario per test, as in #NNNN.
```

**One-line framing for the deferred group** (`<labels>`): the
fixtures follow the pages. This PR bootstraps the list page, and the
shortcuts are commented where they sit. The detail page refines the states
it consumes, under KEY-____.

**Where the findings live.** Inline findings, from Qodo and Copilot, are
threads. Findings that exist only in Qodo's [summary comment](...) have no
thread to resolve; each has a "Dismiss" link inside that comment. Review
links: [Qodo](...#pullrequestreview-...), [Copilot](...#pullrequestreview-...).
````

Column notes:

- **Finding (exact title).** Copilot's inline comments have no title; use the
  title from its review overview and add `(opens "...")` with the comment's
  first words.
- **Link.** `#discussion_r<id>` for a thread. For a summary-only finding, link
  the summary comment and say "summary, no thread". For a finding in a
  standalone review body, link the review and say "no thread".
- **Reply.** Every Deferred and Declined row, and a Fixed row in the
  inaccurate bucket where a one-word reply ("Reworded.") saves me a thread,
  ends with the reply in a fenced `markdown` block, ready to paste: the
  verdict and the deciding reason first, one reason per bullet after. The
  rows in these two buckets are blocks, not table rows, so the block fits.
- **What changed.** For a proposal, state that no edit was applied. For an
  applied edit, say what changed, whether it is uncommitted, committed locally,
  or on the PR, and whether it has a test.
- **Confidence.** Include the verification basis and confidence with the
  verdict, in the Why it holds column or in the row's evidence above its reply.

## State file

Save `pr-<n>-state.json` next to the assessment file. A later run reads it to
match findings to labels and to tell what changed. Use the fields below when
saving state and ignore extra fields when reading a saved file.

Save the assessment before updating this state. If only the state is available,
use its matching labels and thread history while rebuilding the assessment
from fresh evidence. The example shows the state for Q3. Include every
assessed row when saving a full assessment.

```json
{
  "pr": 123,
  "repo": "github.com/example/storefront",
  "fingerprint": {"sha256": "<hash>"},
  "last_run": "<timestamp>",
  "pr_ticket": "<canonical ticket URL>",
  "local_checkout": {"branch": "<branch>", "head": "<sha>", "clean": false, "pr_head": "<sha>"},
  "feedback": {
    "pr": {"head": "<sha>", "base_ref": "<branch>", "base_sha": "<sha>", "live_base_sha": "<sha>", "state": "OPEN", "title_hash": "<hash>", "body_hash": "<hash>"},
    "threads": {"PRRT_...": {"resolved": false, "outdated": false}},
    "comments": {"<kind>:<id>": "<body hash>"}
  },
  "rows": {
    "Q3": {
      "title": "Mock orders show made-up refunds",
      "url": "https://github.com/example/storefront/pull/123#discussion_r456",
      "comment_id": "456",
      "thread_id": "PRRT_...",
      "path": "<path/to/file>",
      "thread": "open",
      "bucket": "fixed",
      "action": "Proposed",
      "verified_at": "<sha>",
      "repo_paths": ["<path/to/file>", "<path/to/dependency>"],
      "pr_ticket": "<canonical ticket URL>",
      "evidence_revisions": {"<source URL>": "<revision or evidence hash>"}
    }
  }
}
```

- **fingerprint.** The output of `fetch-pr-feedback.sh --check`, or
  `fingerprint.json` from a full fetch. A saved fingerprint from an older
  version may differ on the first rerun. Compare the recorded feedback with
  the fresh snapshot to identify what changed.
- **last_run.** When the last run fetched. The next report starts "Since
  <last_run>:".
- **pr_ticket (top level).** The canonical ticket URL for the PR at the last
  completed scope check. Use `null` when you confirmed the PR has no ticket.
  A missing field means the previous association is unknown. Update it after
  resolving the current association and rechecking the affected verdicts.
- **local_checkout.** Record the verified PR worktree's branch, local HEAD,
  whether status was clean, and GitHub's PR head (`pr_head`) when fix status
  was last checked. Use `null` if no matching checkout is available. Recheck
  fix status before the fingerprint shortcut if the snapshot or `pr_head` is
  missing, the local branch or either head changed, or either checkout snapshot
  was dirty. Keep the previous snapshot if the fix status check is incomplete.
- **feedback.** Record the PR head, base ref, recorded base SHA (`baseRefOid`),
  live base branch tip (`liveBaseRefOid`), state, title hash and body hash.
  Use `null` for `live_base_sha` if GitHub has no live base ref. An absent
  `live_base_sha` means the previous run never checked it. If either PR text
  hash changes or was never recorded, recheck
  verdicts that depend on the PR's scope before saving both hashes. Record
  thread status by thread ID. Keep `reopened: true` when a thread previously
  recorded as resolved becomes open. Preserve that flag on later snapshots
  and report reopened threads. Record a hash of each assessed body
  by source (`thread`, `conversation`, or `review`) and ID. Compare IDs,
  statuses and hashes to recognize additions, edits and removals, including
  edits to review bodies whose submission time stays the same.
- **rows.** Keyed by label. Match inline findings by `thread_id` and claim.
  Match summary-only findings by bot, source, and exact `title`, since bots
  renumber their summaries. Keep the existing `bucket` value `fixed` for
  **Accurate, belongs in this PR**. The `action` records whether the edit is
  proposed or applied. `path` is empty for summary-only findings
  that name no file. `comment_id` is the first comment's `databaseId` from
  `threads.json`.
  Keep it as a decimal string to preserve all digits. `thread_id` is the
  thread's GraphQL `id` from the same file and matches inline findings across
  runs. Both IDs are empty for summary-only findings.
- **verified_at and repo_paths (per row).** Save the head commit where the
  verdict was checked and the repo-relative paths it depends on. Include the
  reviewed file when it matters, plus dependencies such as helpers, tests,
  configuration, and repo rules used as evidence. Include a directory when the
  claim depends on which files exist there. Use `[]` if no path matters. Omit
  the field if the dependencies are unknown or the list is incomplete. A
  missing list requires reverification on a changed head. Update the commit
  and paths together after reverifying.
- **pr_ticket (per row).** Record the canonical URL of the PR ticket used as
  evidence for this verdict, or `null` if the verdict used no PR ticket
  evidence. Reverify an older ticket-backed row that lacks this field. Update
  the URL and its evidence revision together after verification.
- **evidence_revisions.** Key by the canonical URL of each mutable source the
  verdict depends on, including tickets and cited precedent threads. Record a
  revision that covers the evidence used, or hash the relevant text and replies.
  An empty map means verification used no mutable source outside the PR and
  its commits. A missing map means the previous run did not track all of this
  evidence. Use older `ticket_revisions` to locate ticket evidence, reverify
  the row, and then save the complete map. Advance a revision only when the
  verdict has been verified against it.
