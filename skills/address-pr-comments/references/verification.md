# Verifying a finding

## Contents

- [The code, by running it](#1-the-code-by-running-it)
- [The other repo, at the pinned commit](#2-the-other-repo-at-the-pinned-commit)
- [The ticket's accepted decisions](#3-the-tickets-accepted-decisions)
- [The rule's scope and repo precedent](#4-the-rules-scope-and-repo-precedent)
- [Reach](#reach)
- [Precision that gets sent back](#precision-that-gets-sent-back)

Use the checks that bear on the verdict. Record what each check established
and what evidence is still missing.

## 1. The code, by running it

For a runtime finding, write a test that asserts the expected behavior for an
input the product can produce. Run it in a disposable worktree at the reviewed
revision. If the behavior depends on local changes, copy only the relevant
changes. Use a new test filename. For example, if the pinned service returns
`null` for a paid order's refund, probe the same input through the repo's mock
query. This Vitest example uses a project test helper to run that query.

```ts
import { expect, test } from "vitest";
import { queryMockOrder } from "./test-helpers";

test("returns a null refund for a paid order", async () => {
	const order = await queryMockOrder({ id: "paid-order", status: "paid" });
	expect(order.refund).toBeNull();
});
```

Run the repo's test command for the probe and read the exit status and output.
Confirm the failure matches the review claim. Apply the proposed fix in the
disposable worktree and rerun the same probe. Remove that worktree after
recording both results. Keep the user's checkout, index, and stash intact.

Probe any behavior the proposed fix relies on. For a fix that seeds `null` into
a GraphQL mock store, verify that the pinned version preserves the seeded value
before recommending the fix as written.

## 2. The other repo, at the pinned commit

Cross-repo findings ("the backend does X, this mock does Y") are checkable
and must be checked. Read the other repo at the commit the PR pins, not at
main. The pin is usually recorded next to the synced file, like a README
beside a generated schema. Set `checkout`, `sha`, `file`, `scope`, and
`pattern` from the pinned source and the claim. If you need to find the PR
for a backend branch, set `repository` to its `owner/name` and set `branch`.

```sh
git -C "$checkout" cat-file -e "$sha^{commit}" 2>/dev/null || git -C "$checkout" fetch -q origin "$sha"
git -C "$checkout" show "$sha:$file" | sed -n '30,60p'
git -C "$checkout" grep -n -iE "$pattern" "$sha" -- "$scope"
gh pr list --repo "$repository" --head "$branch" --state all --json number,title,url
```

Read the test and line range the reviewer cites. Check which inputs the
backend accepts and what the cited test establishes about those inputs.

Report the result as "the bot reads the backend correctly" when it does, even
when the verdict is still Declined or Deferred. That sentence is what keeps
the reply from disputing a fact.

## 3. The ticket's accepted decisions

Use an explicit ticket I give you for this review when applicable. Otherwise,
resolve it using the project's linking convention and fresh PR metadata.

- Check the PR title and body for the project's ticket key or link.
- For Linear, also check `headRefName` for a branch-linked issue ID. The PR
  description can suppress that automatic link with `skip ENG-123` or
  `ignore ENG-123`.
  [Linear's linking rules](https://linear.app/docs/github#magic-words)
- For GitHub Issues, check `linkedIssueUrls` in the PR metadata for issues linked
  through Development, including links added without a title or body change.
  A `null` value means the link list is unavailable or incomplete.

Use fresh `pr.json` or `fetch-pr-feedback.sh --pr-only` when checking the
association. Resolve references to their canonical ticket URLs so a branch
key and a link to the same issue count once. If several issues remain, use
the project's convention for selecting the primary ticket.
If it does not identify one, keep the association ambiguous. Record `null` as
the ticket association only after the applicable sources confirm there is no
ticket. Fetch the resolved ticket through the tracker and read its acceptance
criteria and recorded limits. If a code comment would clarify an accepted
limit, propose it for approval.

Track the PR's ticket association in the top-level `pr_ticket` field. Re-resolve
it before reusing a verdict. When the association changes or the previous
association is unknown, recheck what belongs in this PR. A probe can confirm
the behavior before a newly linked ticket establishes that the fix belongs in
a follow-up. Record the canonical issue URL and evidence revision on each
row whose verdict used the ticket. If the current ticket is ambiguous or
unavailable, say which verdicts still need that evidence. For trackers
without a revision that covers all evidence used, hash the relevant text and
supporting comments. A ticket's update time may omit edits to comments.

State the exact requirement. For example, if the ticket requires an
incomplete page to be reachable, record the test scenario that makes it
reachable and whether the ticket specifies that scenario.

## 4. The rule's scope and repo precedent

When the bot quotes a skill or a convention, read the rule in the repo and
check its scope. A testing rule against asserting that "a mock received the
test's input" may target component mocking, in which case a proxy test that
asserts the forwarded body is behavior, not a tautology. A writing rule that
caps sentences at 25 words means counting the words before agreeing.

Bots cite earlier PRs as precedent, and sometimes as weak precedent in their
own relevance note. Open the cited thread. If the same ask was declined there,
the reply is one line: "One scenario per test, as in #NNNN."

For decisions based on a live precedent thread or policy, record its URL and
revision or a hash of the relevant content and replies alongside ticket evidence.

## Reach

For each accurate finding, trace the failure to an input the product can
produce today. "No page sends this filter", "queries are fixed at build time,
and the largest is `<size>`", and "nothing calls this function yet" each
affect whether an accurate finding belongs in this PR. Use the action to
record what happened to the fix.

One exception: when the PR is a mock or a contract that later work builds on,
a divergence nobody hits today still misleads the next page. Recommend fixing
it in this PR even at low reach and explain which later work relies on it.
Apply the fix only when requested.

## Precision that gets sent back

- Counts. A count from a probe and a count from the fixture file can both be
  true and mean different things. Say which you measured.
- "Added two tests" when one is new and one is extended. Say "one new, one
  extended".
- A doc comment that does not say what the reply claims it says.
- A summary number that changed when the bot rescanned.
- "Uncommitted" when I committed between turns. Run `git status` first.
