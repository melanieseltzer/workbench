# Verifying a finding

A bot reads the diff and sometimes one other repo. It does not read the
ticket, the PR body, repo precedent, or the scope of the rule it quotes. Each
check below closes one of those gaps. Record which checks a row passed; the
verdict's confidence comes from that list.

## 1. The code, by running it

Reading the code tells you what it should do. A probe tells you what it does.
When the finding is about runtime data (generated values, defaults, ordering,
what a function returns), write a throwaway test that prints the result, run
it, and delete it. In a TypeScript repo with vitest, for example:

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
<the repo's test command> <dir>/zz-probe.test.ts 2>&1 | grep -E 'Tests|FAIL|Error'
rm -f <dir>/zz-probe.test.ts && git status --short <dir>
```

Write the output to a file. Console output inside a test runner is easy to
lose.

To test a proposed fix the same way: apply it with `sed` or an edit, run the
probe, then `git checkout -- <file>` and confirm `git status` is clean. That
is how "the bot's remedy works" becomes a fact rather than a reading.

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

Fetch the linked ticket, usually by the key in the PR title, with whatever
connector or CLI the tracker has. Read the acceptance criteria and any
recorded limits. A finding that relitigates an accepted limit gets a doc
comment stating the limit, not code.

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

## Reach

For each accurate finding, trace the failure to an input the product can
produce today. "No page sends this filter", "queries are fixed at build time,
and the largest is `<size>`", and "nothing calls this function yet" each
change the bucket. Reach decides Fixed versus Deferred more often than
correctness does.

One exception: when the PR is a mock or a contract that later work builds on,
a divergence nobody hits today still misleads the next page. Fix those even
at low reach, and say that is why.

## Precision that gets sent back

- Counts. A count from a probe and a count from the fixture file can both be
  true and mean different things. Say which you measured.
- "Added two tests" when one is new and one is extended. Say "one new, one
  extended".
- A doc comment that does not say what the reply claims it says.
- A summary number that changed when the bot rescanned.
- "Uncommitted" when I committed between turns. Run `git status` first.
