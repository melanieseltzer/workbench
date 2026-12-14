# Coding

- Prefer the simplest approach that solves the problem. Add dependencies, abstractions, configuration, or process only when they solve a concrete problem.
- Name frontend code after what the UI shows, like list, detail or section. Use the backend's domain words only when the frontend or the plan already uses them. Keep names short but distinct.
- Before proposing a pattern, show where the app already uses it. If it would be the first use, say so up front. A new precedent needs my sign-off.
- Explain the choice the reader might miss. Use a comment to explain why the code works that way or what constraint it has to respect. If the code already tells the reader what they need, skip the comment.
- Name a ticket in a code comment only when the reader needs it, like a TODO it closes or a long explanation it holds.
- When code departs from the ticket or plan, list the docs and tickets that now disagree and offer to fix them.
