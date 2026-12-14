# skills

Personal agent skills. `skills/install.sh` links each one into `~/.claude/skills/`, and the root [`install.sh`](../install.sh) runs it for you. Run either again after you add a skill.

| Skill | What it does |
| --- | --- |
| [`address-pr-comments`](./address-pr-comments) | Verify bot and human feedback on your PR, save an assessment, apply requested fixes locally, and draft replies for you to post. |
| [`plan-project`](./plan-project) | Define a first release, order work by dependencies, and update the plan as you build solo, with one team, or across teams. |

To use one skill without the whole repo, copy its folder into `~/.claude/skills/`.

`install.sh` never replaces a real folder in `~/.claude/skills/`. If a skill from somewhere else, like a team's shared skills repo, already uses the name, it skips that skill and says so.
