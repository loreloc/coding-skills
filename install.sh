#!/usr/bin/env bash
#
# Installs the Claude Code skills and Cursor rules of this repository for the current user.
# Run it from anywhere inside the repository. Works on Linux and macOS. Safe to re-run:
# existing copies are replaced.
#
#   .claude/skills/<name>/  ->  ~/.claude/skills/<name>/   (Claude Code; Cursor also loads it)
#   .cursor/rules/*.mdc     ->  ~/.cursor/rules/           (Cursor user rule files, local to this machine)

set -euo pipefail

REPO_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
SKILLS_SRC="$REPO_DIR/.claude/skills"
RULES_SRC="$REPO_DIR/.cursor/rules"
SKILLS_DEST="$HOME/.claude/skills"
RULES_DEST="$HOME/.cursor/rules"

installed=0

# Claude Code skills (also picked up by Cursor from ~/.claude/skills)
if [ -d "$SKILLS_SRC" ]; then
  mkdir -p "$SKILLS_DEST"
  for skill in "$SKILLS_SRC"/*/; do
    skill="${skill%/}"
    [ -f "$skill/SKILL.md" ] || continue
    name="$(basename "$skill")"
    rm -rf "${SKILLS_DEST:?}/$name"
    cp -R "$skill" "$SKILLS_DEST/$name"
    echo "Installed skill: $name -> $SKILLS_DEST/$name"
    installed=$((installed + 1))
  done
fi

# Cursor user rule files
if [ -d "$RULES_SRC" ]; then
  mkdir -p "$RULES_DEST"
  for rule in "$RULES_SRC"/*.mdc; do
    [ -f "$rule" ] || continue
    cp -f "$rule" "$RULES_DEST/"
    echo "Installed rule:  $(basename "$rule") -> $RULES_DEST/"
    installed=$((installed + 1))
  done
fi

if [ "$installed" -eq 0 ]; then
  echo "Nothing to install: no skills or rules found under $REPO_DIR" >&2
  echo "Expected .claude/skills/<name>/SKILL.md and/or .cursor/rules/*.mdc" >&2
  exit 1
fi

echo
echo "Done. Notes:"
echo "  - Claude Code: restart it if ~/.claude/skills did not exist when your session started."
echo "  - Cursor: rules in ~/.cursor/rules stay on this machine and do not sync."

