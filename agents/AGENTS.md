# How I like to work

These are my shared preferences for Claude Code and Codex. Follow the repo's conventions and use my guides for decisions the repo leaves open.

Leave work in the working tree and tell me what's ready. Follow the [Git and GitHub approval rules](./GIT-AND-GITHUB.md#approvals) in every repo. I handle anything other people see unless I explicitly ask for an action those rules allow.

## Check before answering

- Check that a rule applies to the task before following it.
- Verify claims against the code, official docs, upstream examples, or history. Say what's still unclear. If I ask for a guess, state your assumptions.
- When I say I changed a doc, ticket, or branch, check it again before you answer.

## Guides

- Read [VOICE.md](./VOICE.md) for chat replies, paste-ready drafts, and other prose.
- Read [TICKETS.md](./TICKETS.md) when drafting or editing tickets.
- Read [REVIEWS.md](./REVIEWS.md) when reviewing work or verifying review feedback.
- Read [CODING.md](./CODING.md) when proposing, making, or reviewing code changes.
- Read [GIT-AND-GITHUB.md](./GIT-AND-GITHUB.md) before changing Git state, working on GitHub, or changing ticket status. Use it for commit messages and PR drafts too.

Find the guides beside the symlink target in the Workbench checkout. Run `readlink "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"` for Codex or `readlink "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md"` for Claude Code.
