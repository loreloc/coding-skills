# AI Coding Rules & Skills

A small collection of reusable instructions that improve the quality of code written by AI coding agents. Each item is provided in three formats with the same content: a **Claude Code skill**, an **OpenCode skill**, and a **Cursor rule**.

## Contents

| Name | What it does | Claude Code skill | OpenCode skill | Cursor rule |
| ---- | ------------ | ----------------- | -------------- | ----------- |
| `ml-unit-tests` | Makes the agent write focused, isolated, readable unit tests that specify one unit's behavior and can fail, with guidance for machine learning, data, and scientific code. Triggers whenever the agent decides new code needs tests, not only when asked. | [`SKILL.md`](.claude/skills/ml-unit-tests/SKILL.md) | [`SKILL.md`](.opencode/skills/ml-unit-tests/SKILL.md) | [`ml-unit-tests.mdc`](.cursor/rules/ml-unit-tests.mdc) |
| `ml-code-review` | Makes the agent review machine learning code for ML correctness (data leakage, wrong losses or metrics, irreproducible runs), code quality, and fit for engineers, researchers, and contributors, then report ranked findings and an improvement plan. Works on a whole codebase, a subsystem, or a diff. | [`SKILL.md`](.claude/skills/ml-code-review/SKILL.md) | [`SKILL.md`](.opencode/skills/ml-code-review/SKILL.md) | [`ml-code-review.mdc`](.cursor/rules/ml-code-review.mdc) |
| `open-source-review` | Makes the agent review a repository's readiness for an open-source release (leaks and private information in the history, licence, citation and credits, documentation, community guidelines, versioning, and tests), then report the gaps briefly. | [`SKILL.md`](.claude/skills/open-source-review/SKILL.md) | [`SKILL.md`](.opencode/skills/open-source-review/SKILL.md) | [`open-source-review.mdc`](.cursor/rules/open-source-review.mdc) |

## Installation

Install [`just`](https://github.com/casey/just#installation), then clone the repository and run the `install` recipe from inside it (Linux and macOS):

```bash
git clone https://github.com/loreloc/coding-skills
cd coding-skills
just install
```

By default this installs for Claude Code, OpenCode, and Cursor. To install for only one of them:

```bash
just install-claude     # only the Claude Code skills
just install-opencode   # only the OpenCode skills
just install-cursor     # only the Cursor rules
```

Everything is installed for your user, so it applies in all your projects:

| From | To | Used by |
| ---- | -- | ------- |
| `.claude/skills/<name>/` | `~/.claude/skills/<name>/` | Claude Code (Cursor and OpenCode also load skills from this folder) |
| `.opencode/skills/<name>/` | `~/.config/opencode/skills/<name>/` | OpenCode (takes precedence over `~/.claude/skills/`) |
| `.cursor/rules/*.mdc` | `~/.cursor/rules/` | Cursor |

To see which skills and rules the repository contains, run `just list`.

To update, run `git pull` and then the same `just install` command again: existing copies are replaced.

To uninstall, run one of:

```bash
just uninstall            # all of them
just uninstall-claude     # only the Claude Code skills
just uninstall-opencode   # only the OpenCode skills
just uninstall-cursor     # only the Cursor rules
```

This removes only the skills and rules that are in this repository, and leaves any others you have installed in place.

## Acknowledgments

`ml-code-review` is adapted from [`ludwig_review`](https://github.com/ludwig-ai/ludwig/blob/main/.claude/commands/ludwig_review.md) by [Piero Molino](https://github.com/w4nderlust), part of [Ludwig](https://github.com/ludwig-ai/ludwig) and licensed under [Apache 2.0](https://github.com/ludwig-ai/ludwig/blob/main/LICENSE).
