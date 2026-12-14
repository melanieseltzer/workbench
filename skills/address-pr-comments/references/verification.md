# Verifying a finding

- [The code, by running it](#1-the-code-by-running-it)
- [The other repo, at the pinned commit](#2-the-other-repo-at-the-pinned-commit)
- [The ticket's accepted decisions](#3-the-tickets-accepted-decisions)
- [The rule's scope and repo precedent](#4-the-rules-scope-and-repo-precedent)
- [Reach](#reach)
- [Precision that gets sent back](#precision-that-gets-sent-back)

A bot reads the diff and sometimes one other repo. It does not read the
ticket, the PR body, repo precedent, or the scope of the rule it quotes. Each
check below closes one of those gaps. Record which checks a row passed; the
verdict's confidence comes from that list.

## 1. The code, by running it

Reading the code tells you what it should do. A probe tells you what it does.
When the finding is about runtime data (generated values, defaults, ordering,
what a function returns), run a throwaway test in a disposable worktree at the
revision being reviewed. If the behavior depends on local changes, copy only
the relevant changes to that worktree. Use a new test filename. In a TypeScript
repo with Vitest, for example:

```sh
cat > <dir-of-the-code>/zz-probe.test.ts <<'EOF2'
// @vitest-environment node
import { writeFileSync } from "node:fs";
import { expect, test } from "vitest";
import { thing } from "~/path/to/thing";

test("probe", async () => {
	const result = await thing(/* the input the finding describes */);
	writeFileSync("<scratchpad>/probe.json", JSON.stringify(result, null, 1));
	expect(result).toBeDefined();
});
EOF2
<the repo's test command> <dir>/zz-probe.test.ts > <scratchpad>/probe.log 2>&1
```

Check the test command's exit status and read the log. Apply a proposed fix
in the disposable worktree and run the probe again. Remove that worktree
after recording the results. Keep the user's checkout, index and stash intact.

Also probe the fix's known hazards. For example, seeding `null` into a
GraphQL mock store has a known issue, so a probe should confirm the store
honors an explicit null before the row says "apply as written".

## 2. The other repo, at the pinned commit

Cross-repo findings ("the backend does X, this mock does Y") are checkable
and must be checked. Read the other repo at the commit the PR pins, not at
main. The pin is usually recorded next to the synced file, like a README
beside a generated schema.

```sh
cd <other-repo-checkout>
git cat-file -e <sha> 2>/dev/null || git fetch -q origin <sha>
git show <sha>:<path/to/file> | sed -n '30,60p'
git grep -n -iE 'pattern' <sha> -- '<path/>'
gh pr list --repo <owner>/<other-repo> --head <branch> --state all --json number,title,url
```

Read the test the bot cites, not only the code under test. The code can look
complete while the cited test is the line that pins the behavior, and I will
ask "did you verify with the backend?" until that is true. If the bot cites a
line range, open that range.

Report the result as "the bot reads the backend correctly" when it does, even
when the verdict is still Declined or Deferred. That sentence is what keeps
the reply from disputing a fact.

## 3. The ticket's accepted decisions

Use an explicit ticket I give you for this review when applicable. Otherwise,
resolve it using the project's linking convention and fresh PR metadata.

- Check the PR title and body for the project's ticket key or link.
- For Linear, also check `headRefName` for a branch-linked issue ID. Follow
  Linear's linking rules, including `skip` or `ignore` for that issue ID.
- For GitHub Issues, check `linkedIssueUrls` in `pr.json` for issues linked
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

Be precise about what the ticket requires. "The ticket requires this" and
"the ticket requires this state to be reachable, and this coupling was the
chosen way to reach it" are different claims. The second is usually the true
one, and overstating it is the kind of thing I catch and send back.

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
change the bucket. Reach decides Fixed versus Deferred more often than
correctness does.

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
