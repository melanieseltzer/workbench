# context

How I like to work, loaded into every agent session.

## How sessions load it

[`AGENTS.md`](./AGENTS.md) holds everything, in one file. `install.sh` links it to each tool's global instructions:

```
context/AGENTS.md  ←── ~/.claude/CLAUDE.md    Claude Code
                   ←── ~/.codex/AGENTS.md     Codex
```

It's one file, not several, because only Claude Code follows `@` imports. Other tools would read an import line as plain text.

If either path is already a real file, `install.sh` moves it aside to a `.backup-<timestamp>` file before linking. Sessions that were already open pick up changes when you restart them.

## Keep it short

Everything here takes up room in every session.

- **Leave out what the agent already gets elsewhere:** a repo's `AGENTS.md`, `CONVENTIONS.md`, README and skills, and the tool's built-in instructions.
- **Keep the rule and a short reason.** Drop incident details like PR numbers and dates.
- **Keep it employer-neutral.** Knowledge about one job's codebase belongs in that job's repos or a work-only file, not here.

## Where this comes from: Claude's memory

Claude Code keeps its own notes in `~/.claude/projects/<project>/memory/`, separate for each project and never committed. That memory is the inbox for this file. Every so often, sort it:

1. Pick out notes that are really preferences.
2. Rewrite each one in my own voice, in the matching section, following "Keep it short".
3. Delete the note from memory and from its `MEMORY.md`, so it isn't loaded twice.

## Rules

- **No secrets.** This repo is public.
