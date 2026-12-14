# Review, handoff, and audit prompts

Use these to draft a work-item handoff or a prompt for a fresh session. Fill in
real links, paths, and revisions. Include only sources that exist and matter.
Name any missing source that limits the work. Give the recipient enough context
to start without the original conversation, and include the settled decisions
that apply.

## Review a plan or work item

```markdown
Review <plan or work item> for <first release or outcome>.

Use <relevant sources, revisions, and existing discussion>. The agreed scope
and settled decisions are <scope and decisions>.

Check whether the plan delivers the outcome, orders work by real dependencies,
and follows relevant repo precedents. Read the specific evidence the plan
depends on. Identify discrepancies that would change scope, acceptance criteria,
or the ability to ship.

Report material findings in order of impact. Give the source, what would
change, and a confidence level for each finding. Flag decisions the owner
needs to make. Return findings before editing.
```

## Hand off a work item

```markdown
Work on <issue or named outcome>. Confirm the current branch when applicable.

The scope and checks for success are <outcome and acceptance criteria>. The
relevant sources and repo precedents are <links, paths, and revisions>. The
settled decisions are <decisions>. The dependencies or remaining questions
are <items that matter for this work>.

Use the agreed work item for scope. Flag conflicts that would change the
acceptance criteria before building. Check the result against those criteria
and the repo’s relevant checks. Follow the user’s instructions for edits and
any external actions.
```

A ticket requires assigned and unassigned orders in one list. The design
settles the label. The API representation is still open.

```markdown
Work on the order list in [ORD-42](tickets/ORD-42.md). Check that an assigned
order shows its owner and an unassigned order shows “Unassigned” as specified
in the [design decision](decisions/order-owner-label.md).

The [draft contract](contracts/orders.md) leaves one question open for the API
owner. Confirm whether an unassigned order omits `owner` or returns `null`
before wiring up the live API. Check both display states with fixtures.
```

## Audit after a change

```markdown
Reconcile <project and first release> against <the changed decision, spec,
implementation, or release>. Report first.

Use <current sources and relevant revisions, plus the last audit if one
exists>. Use release or deployment evidence if the question is what shipped.
Say what is merged and what users can use, and mark release status unknown when
the evidence is missing.

Check what the change confirms or contradicts in the plan, dependencies, and
work items. Check any affected contracts, open questions, and links. For a
changing interface, compare what the plan depends on with actual behavior.
Consider response shape, missing or partial data, failures, access, limits,
and rollout where relevant.

Lead with what changed, what can start or ship, and what is blocked. Trace
each material finding to its source. List exact proposed updates and where
they belong, call out decisions that need an owner, and record the evidence
and revisions checked.
```

For a comparison before release, use the current plan and the first real
implementation, such as a PR, schema, or test deployment. For each material gap,
state what each side expects, what needs to change, and who can make the change.
Keep draft behavior provisional until it is confirmed.

## Applying an approved reconciliation across shared sources

Keep this detail for changes that touch several shared docs or issues, or need
to be safe to resume. Record each intended result and its exact destination in
the existing project notes or progress report. Before each write, re-read the
destination and the evidence behind it. Apply the change only if the evidence
and destination still match what was approved. Use revision checks when
available. Verify the result and record the live link or revision.

On resume, check live destinations even for updates marked pending. Before
repeating a create, look in the approved project for the same outcome. Reuse a
single exact match. If the result is uncertain or the change now needs different
approval, leave that item pending, state why, and continue with independent
approved work.
