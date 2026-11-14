# AI Coding Rules & Skills

A small collection of reusable instructions that improve the quality of code written by AI coding agents. Each item is provided in two formats with the same content: a **Claude Code skill** and a **Cursor rule**.

## Contents

| Name | What it does | Claude Code skill | Cursor rule |
| ---- | ------------ | ----------------- | ----------- |
| `writing-unit-tests` | Makes the agent write focused, isolated, readable unit tests that specify one unit's behavior and can fail. Triggers whenever the agent decides new code needs tests, not only when asked. | [`SKILL.md`](.claude/skills/writing-unit-tests/SKILL.md) | [`writing-unit-tests.mdc`](.cursor/rules/writing-unit-tests.mdc) |

## Installation

Clone the repository and run the install script from inside it (Linux and macOS):

```bash
git clone https://github.com/loreloc/coding-skills
cd coding-skills
bash install.sh
```

The script installs every skill and rule for your user, so they apply in all your projects:

| From | To | Used by |
| ---- | -- | ------- |
| `.claude/skills/<name>/` | `~/.claude/skills/<name>/` | Claude Code (Cursor also loads skills from this folder) |
| `.cursor/rules/*.mdc` | `~/.cursor/rules/` | Cursor |

To update, run `git pull` and then `bash install.sh` again: existing copies are replaced.

