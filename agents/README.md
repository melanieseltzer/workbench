# agents

Shared instructions for Claude Code and Codex.

## How sessions load it

[`AGENTS.md`](./AGENTS.md) holds the shared preferences. By default, `install.sh` links it to these global instruction paths.

```
agents/AGENTS.md  ←── ~/.claude/CLAUDE.md    Claude Code
                  ←── ~/.codex/AGENTS.md    Codex
```

Codex loads the shared file by default. A nonempty `AGENTS.override.md` in the Codex config directory takes precedence. That directory defaults to `~/.codex` and can be set with `CODEX_HOME`.

If either path is already a real file, `install.sh` moves it aside to a `.backup-<timestamp>` file before linking. Sessions that were already open pick up changes when you restart them.

## Where preferences go

The Guides section in `AGENTS.md` tells the agent when to open each file. A chat answer calls for `VOICE.md`. A PR draft also calls for `GIT-AND-GITHUB.md`.

- Put rules that apply across tasks in `AGENTS.md`.
- Put preferences for chat, paste-ready drafts, and review replies in [`VOICE.md`](./VOICE.md).
- Put instructions for writing or editing tickets and Claude docs in [`TICKETS.md`](./TICKETS.md) and [`CLAUDE-DOCS.md`](./CLAUDE-DOCS.md).
- Put review standards in [`REVIEWS.md`](./REVIEWS.md) and code conventions in [`CODING.md`](./CODING.md).
- Put Git and GitHub workflow rules and PR writing defaults in [`GIT-AND-GITHUB.md`](./GIT-AND-GITHUB.md).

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
