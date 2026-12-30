# AI Coding Rules & Skills

A small collection of reusable instructions that improve the quality of code written by AI coding agents. Each skill is written once, and installing it generates a **Claude Code skill**, an **OpenCode skill**, and a **Cursor rule** from it.

## Contents

| Name | What it does |
| ---- | ------------ |
| [`ml-unit-tests`](skills/ml-unit-tests.md) | Makes the agent write focused, isolated, readable unit tests that specify one unit's behavior and can fail, with guidance for machine learning, data, and scientific code. Triggers whenever the agent decides new code needs tests, not only when asked. |
| [`ml-code-review`](skills/ml-code-review.md) | Makes the agent review machine learning code for ML correctness (data leakage, wrong losses or metrics, irreproducible runs), code quality, and fit for engineers, researchers, and contributors, then report ranked findings and an improvement plan. Works on a whole codebase, a subsystem, or a diff. |
| [`open-source-review`](skills/open-source-review.md) | Makes the agent review a repository's readiness for an open-source release (leaks and private information in the history, licence, citation and credits, documentation, community guidelines, versioning, and tests), then report the gaps briefly. |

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

| Tool | Installed to |
| ---- | ------------ |
| Claude Code | `~/.claude/skills/<name>/SKILL.md` (Cursor and OpenCode also load skills from this folder) |
| OpenCode | `~/.config/opencode/skills/<name>/SKILL.md` (takes precedence over `~/.claude/skills/`) |
| Cursor | `~/.cursor/rules/<name>.mdc` |

To see all the commands, run `just help`. To see which skills the repository contains, run `just list`. To print one tool's version of a skill without installing it, run for example `just render cursor ml-code-review`.

To update, run `git pull` and then the same `just install` command again: existing copies are replaced.

To uninstall, run one of:

```bash
just uninstall            # all of them
just uninstall-claude     # only the Claude Code skills
just uninstall-opencode   # only the OpenCode skills
just uninstall-cursor     # only the Cursor rules
```

This removes only the skills and rules that are in this repository, and leaves any others you have installed in place.

## Editing the skills

Each skill is a single file, `skills/<name>.md`, with a header: `name`, `tldr` (one line, shown only by `just list`), and `description` (tells the agent when to use the skill). Text that only some tools should get goes between markers, each on its own line:

```markdown
<!-- tool: claude -->
Requested target: "$ARGUMENTS"
<!-- else -->
Review the target the user names.
<!-- end -->
```

The `else` part is optional, and `tool` can list several tools, as in `<!-- tool: opencode, cursor -->`. Everything outside the markers is shared by all tools. Run `just install` again after editing.

## Acknowledgments

`ml-code-review` is adapted from [`ludwig_review`](https://github.com/ludwig-ai/ludwig/blob/main/.claude/commands/ludwig_review.md) by [Piero Molino](https://github.com/w4nderlust), part of [Ludwig](https://github.com/ludwig-ai/ludwig) and licensed under [Apache 2.0](https://github.com/ludwig-ai/ludwig/blob/main/LICENSE).
