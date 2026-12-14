# Prompts for other sessions

I run reviews and audits in fresh sessions so each read isn't anchored on
the last one. When I ask for a prompt, fill in one of these templates with
real links, ids and file paths. A fresh session knows only what the prompt
says, so put everything it needs in the prompt. Write it out in full, in a
markdown block.

Every prompt has the same parts: the goal, the sources, what's settled, what
to check, and what to return.

Fill "what's settled" from the decisions in the proposal and the
implementation plan, the tracker's Resolved table, and the dismissed findings
in the project's memory note.

## Review a doc

```markdown
Please review my <proposal | plan | data contract>: <link>

I'm most interested in whether it:
- follows our repo's conventions (nothing that goes against the norms)
- follows industry norms for <tech> (I don't have much experience with it)
- has any serious problems, or things likely to come up
- achieves what the <spec or RFC> and the design prototype need

Sources:
- Repos: <repos and the branches or revisions to review>
- <Spec or RFC>: <link>
- Design prototype: <link>
- <Other linked docs, and whether to skip them>

Settled. Don't reopen these:
- <one line per decision>

Read the comments on the doc first, so you don't flag something I already know.
Report critical findings only, ranked, each with a confidence level. Don't
edit anything until I say go.
```

## Review a ticket plan

Use before building, in a fresh session so the review isn't anchored on the
session that wrote the plan.

```markdown
Review the ticket plan for <TICKET>, "<title>", at
`local/plans/<ticket>-<slug>-plan.md` in the <repo>. Don't edit
anything until I say go.

## Sources
- The ticket: <link>, with relations and comments
- Implementation plan: <link>, especially <sections>
- Proof-of-concept branch, reference only: <branch, which files matter>
- Design prototype, for design intent only: <link, what to skip>
- Repos: <repos and the branches or revisions to review>

## Settled. Don't reopen these.
- <one line per decision>

## What to check
1. Does the plan deliver every acceptance criterion, and nothing another
   ticket owns?
2. Precedence: the ticket beats the implementation plan, the implementation
   plan beats the proof of concept. Flag where the plan follows the wrong
   source.
3. Does each part follow a repo precedent? Name the first use of any pattern.
4. What's likely to fail when built as written?

## Output
- A confidence percentage that the plan ships the ticket as written, and
  what would raise it.
- Findings that block shipping, ranked, each with a confidence level and a
  trace.
- Anything that would change the ticket's acceptance criteria. The ticket
  edit is mine.
```

## Audit against what shipped

Use after a backend PR merges or a big decision changes.

```markdown
Re-audit the <project> work: my docs, my tickets, and the code, against
what the backend has actually shipped. Tell me the state of the world and what
needs to happen next. Report first. Don't edit any doc, ticket or code until I
say go.

## Context
<What I own, the tracker project, what shipped and when, and the sources and
revisions from the last audit, including any approved fixes still pending.>

## Sources
- Live docs (exactly these; don't recreate deleted ones): <links and ids>
- Backend: <repo, paths, and default or release branch>. Fetch and record the SHA.
- Frontend: <repo, paths, and default or release branch>. Fetch and record the SHA.
- Deployment or release evidence, when available: <source and deployed revision>.
- Specs: <links>
- Issue tracker: <project, milestones, ticket ranges>

## Settled. Don't reopen these.
- <one line per decision>

## What to check
1. Backend drift since <date>, with file:line for each change.
2. Every claim in the docs that the shipped code contradicts: quote it and
   cite the file:line.
3. The data contract: does every source name something that really exists?
4. The tracker: open rows now answered, resolved rows that are wrong, and
   questions living outside the tracker.
5. Issue tracker: ticket text against the code and docs, missing tickets, stale or
   duplicate tickets.
6. Links that point at deleted docs.

## Output
- Lead with what has shipped in three or four sentences, using the deployment
  or release evidence. Say if the deployed revision is unknown. Call out
  relevant merged work still waiting to ship, what's blocked, and on whom.
- Then findings ranked by reach, each with a confidence level and a trace.
  Report only what you traced, not speculation.
- Split them into clear-cut fixes to apply on go, and calls that need me. End
  with the calls as one question.
- Give doc edits as exact before and after text, and ticket text in full in a
  markdown block.
- Record the revisions checked and the specific fixes pending approval or
  carried over from an interrupted pass.
```

## Compare my side with theirs

Use when the other team opens its first real PR and my plan was written
against a draft.

```markdown
# Is the <frontend> directionally aligned with the <backend PR>?

## Goal
<What I own, what I wrote before their PR existed.> Tell me where I'm
directionally wrong, where I'm right, and what to change first. I care about
direction, not lint.

## Inputs
<My PR, docs and key files; their PR and key files, with paths.>

## Compare these seams, one at a time
For each: what they do, what I assume, whether the gap is directional or
cosmetic, and who moves (I change, ask them, or fine as is).
1. <Contract shape>
2. <Failure and partial-data behavior>
3. <HTTP errors>
4. <Transport and auth>
5. <Types and codegen>
6. <Cost limits and polling>
7. <Each page's data model>
8. <Rollout dependencies: what can I demo, and when?>
9. <Sentences in my docs their PR now contradicts>

## Already known, don't re-report
- <one line each>

## Output
1. A verdict in two or three sentences.
2. Ranked findings with file:line on both sides, severity and who moves.
3. Asks for them, phrased as questions, only what I can't absorb myself.
4. Doc edits as a checklist of sections.
5. What's fine: decisions their PR confirms, so I stop second-guessing them.

Verify every claim against the files. If you can't read something, say so
instead of guessing.
```

## Work on a ticket

```markdown
Work on <TICKET>, "<title>". The branch is `<branch>`. Run
`git branch --show-current` first to confirm you're on it.

## Step 1: Load all context yourself, in full
Do the reads yourself, not through a subagent, because a summary drops the
details this ticket depends on. Don't cut output short; save large output to
the scratchpad and read it from there.
1. The ticket, with relations and comments, and the tickets it hands work to.
2. The implementation plan, in full, then <sections> again closely.
3. The proof-of-concept branch, reference only: <how to read the diff, which
   files matter, what already landed on main>.
4. The design prototype, for design intent only: <how to read it without
   checking it out, which folders, what to skip>.
5. Repo docs and skills: <list>, and existing precedents: <files>.

## Step 2: Context report, then stop
Before writing code, report: what to keep, change or drop from the proof of
concept; the prototype compared with this ticket's first cut; conflicts between
sources (the ticket beats the implementation plan, the implementation plan
beats the proof of concept); and open questions. Wait for my go-ahead.

## Scope
In scope: <from the acceptance criteria>
Out of scope: <what other tickets own>

## Settled. Don't reopen these.
- <one line per decision>

## How to work
- Build in small units: <list>. Run <check command> after each.
- <Browser check, if any.>
- Don't commit, push, or comment on any PR.
```
