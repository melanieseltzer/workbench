# skills

The root [`install.sh`](../install.sh) runs `skills/install.sh` to link the same skill folders for both agents. Run either installer again after adding a skill.

| Agent | Skills directory |
| --- | --- |
| Claude Code | `~/.claude/skills/` by default. `CLAUDE_CONFIG_DIR` changes the config directory, and `CLAUDE_SKILLS_DIR` overrides the full skills path. |
| Codex | `~/.agents/skills/` |

| Skill | What it does |
| --- | --- |
| [`address-pr-comments`](./address-pr-comments) | Verify bot and human feedback on your PR, save an assessment, apply requested fixes locally, and draft replies for you to post. |
| [`plan-project`](./plan-project) | Define a first release, order work by dependencies, and update the plan as you build solo, with one team, or across teams. |

To use one skill without the whole repo, copy its folder into your agent’s skills directory.

`install.sh` never replaces a real folder in the destination. If a skill from somewhere else, like a team's shared skills repo, already uses the name, it skips that skill and says so.
