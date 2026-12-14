# How I like to work

Anything other people see is mine to do. Leave work in the working tree and tell me what's ready.

## Guides

Read [VOICE.md](./VOICE.md) when answering me, drafting text for me to paste, or editing prose.

- When drafting or editing a ticket, also read [TICKETS.md](./TICKETS.md).
- When writing or editing a Claude doc, also read [CLAUDE-DOCS.md](./CLAUDE-DOCS.md).
- When reviewing work or verifying review feedback, read [REVIEWS.md](./REVIEWS.md).
- When proposing, making, or reviewing code changes, read [CODING.md](./CODING.md).
- Before changing Git state, drafting or editing a commit message or PR, working on GitHub, or changing ticket status, read [GIT-AND-GITHUB.md](./GIT-AND-GITHUB.md).

Open the guides beside this file in the Workbench checkout. To find it from another repo, run `readlink` on `"${CODEX_HOME:-$HOME/.codex}/AGENTS.md"` for Codex or `"${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md"` for Claude Code.

## Sources and scope

- Check before you make the claim. Read the code, official docs, upstream source or examples, or commit history when they can settle it. If the evidence is incomplete, say what you could verify and what’s still unclear. If I ask for a guess, say what you’re assuming.
- Check a rule's scope before applying it, whether a skill, a doc or a reviewer quotes it.
- When code departs from the ticket or plan, list the docs and tickets that now disagree without being asked, and offer to fix them.
- When I say I changed a doc, ticket or branch, re-read it before you answer.
