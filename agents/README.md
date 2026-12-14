# agents

Shared instructions for Claude Code and Codex.

## How sessions load it

[`AGENTS.md`](./AGENTS.md) holds the shared preferences. By default, `install.sh` links it to these global instruction paths.

```
agents/AGENTS.md  ←── ~/.claude/CLAUDE.md    Claude Code
                  ←── ~/.codex/AGENTS.md    Codex
```

If either path is already a real file, `install.sh` moves it aside to a `.backup-<timestamp>` file before linking. Sessions that were already open pick up changes when you restart them.

## Where preferences go

`AGENTS.md` is the file both tools load at startup. Its Writing section tells the agent when to open the other guides from this directory. A chat answer calls for `VOICE.md`. A PR draft also calls for `PR-DESCRIPTIONS.md`.

- Put rules about how the agent works in `AGENTS.md`.
- Put preferences for chat, paste-ready drafts, and review replies in [`VOICE.md`](./VOICE.md).
- Put format rules in the guide for the thing being written. See [`TICKETS.md`](./TICKETS.md), [`PR-DESCRIPTIONS.md`](./PR-DESCRIPTIONS.md), and [`CLAUDE-DOCS.md`](./CLAUDE-DOCS.md).

## Keep it short

- **Leave out what the agent already gets elsewhere.** Check the repo's `AGENTS.md`, `CONVENTIONS.md`, README, and skills, plus the tool's built-in instructions.
- **Keep the rule and a short reason.** Drop incident details like PR numbers and dates.
- **Keep it employer-neutral.** Knowledge about one job's codebase belongs in that job's repos or a work-only file, not here.

## Bringing in preferences from Claude's memory

Claude Code keeps its own notes in `~/.claude/projects/<project>/memory/`, separate for each project and never committed. Every so often, sort those notes.

1. Pick out notes that are really preferences.
2. Rewrite each one in my own voice and put it in the file where it fits.
3. Delete the note from memory and from its `MEMORY.md`, so it isn't loaded twice.

## Rules

- **No secrets.** This repo is public.
