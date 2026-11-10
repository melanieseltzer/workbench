# Assessment file layout

Save as `local/reviews/pr-<n>-review-assessment.md` when the repo gitignores
`local/`, else in the scratchpad. Print the absolute path every time you
write it.

The file is for me to work from while I resolve threads on GitHub. Rows are in
thread order (file, then line), summary-only findings last. Labels are from
the first read and never change. Titles are the bot's exact text.

````markdown
# PR <n> review assessment

<Bot names> findings on [<PR title>](<PR url>). Fixes landed in commit
`<sha>` ("<subject>"), plus <what is still uncommitted, or "nothing">.

Rows are in thread order on GitHub. Labels (Q1, C1, H1) are stable; the
bot's summary numbers are not, so dismiss by title.

Actions: **Fixed**, **Documented** (the limit is stated in the code),
**Deferred** (accurate, tracked in KEY-____), **Declined** (no change). A
Deferred or Declined row is a block with its paste-ready reply in a fenced
code block.

## Accurate, fixed here

| # | Finding (exact title) | Link | Bot's fix | Why it holds | Action | What changed |
|---|---|---|---|---|---|---|
| Q3 | **Mock orders show made-up refunds** | [thread](...#discussion_r<id>) | Seed the nullable fields as `null` before overrides | A probe showed made-up refunds on `<n>` of `<m>` paid orders. The store generates any key left out, nullable or not. | Fixed | Applied Qodo's code as written, plus a test. |
| Q10 (a) | **Mock-branch tests can miss unexpected calls**, the zero-count half | [summary, no thread](...#issuecomment-<id>) | Use `toHaveBeenCalledTimes(0)` | The repo's testing rules ban a bare `toHaveBeenCalled()`. | Fixed | Every call site in the file, not just the ones flagged. Other half: last table. |

## Accurate, not a change for this PR

A row with a reply is a block, not a table row: a markdown cell cannot hold
line breaks, and I read the row and copy the reply in one place.

### Q5 · History outages mislabel complete pages · Deferred (KEY-____)

[thread](...)

- **What is accurate:** the service takes the completeness flag from the live page and keeps the history error separate. The mock couples the two.
- **Why not this PR:** the ticket requires the incomplete page to be reachable; the mock reaches it inside the history-outage scenario instead of a new one. The scenario JSDoc now says so.
- **Confidence:** backend at the pinned commit and the ticket. Judgment call on the scenario shape.

```markdown
Deferring to KEY-____. The ticket needs the incomplete page reachable, and the mock reaches it in the history-outage scenario rather than a new one.

- The reading is right: the service takes the completeness flag from the live page alone, and the scenario doc now states that.
```

### Q8 · Oversized queries pass only in mock · Declined

[thread](...)

- **What is accurate:** the mock accepts queries larger than the service allows.
- **Why not this PR:** a mock renders pages and does not copy service guards. Page queries are a few hundred bytes. Permanent decline, not a deferral.
- **Confidence:** backend at the pinned commit, no judgment left.

```markdown
Not changing this. A mock renders pages and does not copy the service's guards, and page queries are a few hundred bytes.

- The limit is right: the service caps the request body (`<file>:<line>` at `<sha>`) and enforces that cap itself.
```

## Inaccurate or misapplied rule

### Q2 · Failure prose uses passive voice · Fixed

[thread](...)

- **Bot's fix:** make the resolver the subject.
- **Why it does not hold:** not passive: "thrown" is a participial adjective after `is`. The reword reads better anyway.

```markdown
Reworded.
```

### Q11 · One test mixes list and status checks · Declined

[summary, no thread](...) · dismiss by title inside the summary comment

- **Bot's fix:** split into focused tests.
- **Why it does not hold:** one query, assertions on one response. Qodo's own precedent, #NNNN, declined this split.
- **Confidence:** precedent, no judgment left.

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
- **Link.** `#discussion_r<id>` for a thread. For summary-only findings link
  the summary comment and say "summary, no thread".
- **Reply.** Every Deferred and Declined row, and a Fixed row in the
  inaccurate bucket where a one-word reply ("Reworded.") saves me a thread,
  ends with the reply in a fenced `markdown` block, ready to paste: the
  verdict and the deciding reason first, one reason per bullet after. The
  rows in these two buckets are blocks, not table rows, so the block fits.
- **What changed.** Says what landed and whether it has a test. "No test" is
  a valid value and must be stated.

## State file

Save `pr-<n>-state.json` next to the assessment file. A later run reads it to
match findings to labels and to tell what changed. The markdown stays the
file I read; this one is for the skill.

```
{
  "pr": <n>,
  "repo": "<owner>/<repo>",
  "fingerprint": {"head": "<sha>", "state": "OPEN", "threads": <n>, "open": <n>, "comments": <n>, "reviews": <n>, "latest": "<timestamp>"},
  "last_run": "<timestamp>",
  "mode": "passive",
  "seen_comment_ids": [<comment id>, ...],
  "rows": {
    "Q3": {
      "title": "Mock orders show made-up refunds",
      "url": "https://github.com/<owner>/<repo>/pull/<n>#discussion_r<comment id>",
      "comment_id": <comment id>,
      "thread_id": "PRRT_...",
      "path": "<path/to/file>",
      "thread": "resolved",
      "bucket": "fixed",
      "action": "Fixed",
      "verified_at": "<sha>"
    }
  }
}
```

- **fingerprint.** The output of `fetch-pr-feedback.sh --check`, or
  `fingerprint.json` from a full fetch.
- **last_run.** When the last run fetched. The next report starts "Since
  <last_run>:".
- **mode.** `passive` or `proactive`, as a record. It never turns proactive
  on by itself; only my words in the session do.
- **seen_comment_ids.** Every thread comment and conversation comment ID
  already read. A new ID is a new comment.
- **rows.** Keyed by label. `title` is the match key for bot findings, since
  bots renumber their summaries. `path` is empty for summary-only findings
  that name no file. `verified_at` is the head commit the verdict was checked
  at. `comment_id` is the thread's first comment and `thread_id` the
  thread's GraphQL `id` from `threads.json`; proactive mode replies to the
  first and resolves the second. Both are empty for summary-only findings.
