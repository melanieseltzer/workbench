# Agent instructions

Installing this module applies my personal defaults to Claude Code and Codex across projects.

## Install

Run [install.sh](./install.sh) to link [AGENTS.md](./AGENTS.md) to both global instruction paths.

| Tool | Global instruction path |
| --- | --- |
| Claude Code | `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md` |
| Codex | `${CODEX_HOME:-$HOME/.codex}/AGENTS.md` |

The installer backs up a regular file or directory at either path to a `.backup-<timestamp>` path before linking. If a symlink points somewhere else, the installer replaces it without a backup. Start a new session to pick up changes.

In Codex, a nonempty `AGENTS.override.md` in the config directory takes precedence. [Codex instruction discovery](https://learn.chatgpt.com/docs/agent-configuration/agents-md#how-codex-discovers-guidance)

## Maintain the guides

- Keep [AGENTS.md](./AGENTS.md) short. Put preferences that apply across tasks there. Link to each task-specific guide and say when to read it. Link examples and narrower guides from the guide that uses them. Read them only for the relevant task.
- Put repo setup commands, project conventions, and codebase details in that repo's docs. Put employer-specific preferences in a work-only file.
- Keep one home for each preference. Check the guides, repo docs, skills, and tool defaults before adding a rule. State the action and give a short reason when it helps. Leave out incident details like PR numbers and dates.
- Keep secrets out of this public repo.

## Bringing in preferences from Claude's memory

In Claude Code, run `/memory` and choose the option to open the auto memory folder. [Claude Code memory docs](https://code.claude.com/docs/en/memory#view-and-edit-with-memory)

1. Pick out notes that are really preferences.
2. Rewrite each one in my own voice and put it in the file where it fits.
3. Once the preference is in the guide, remove the old note and its entry in `MEMORY.md`.
