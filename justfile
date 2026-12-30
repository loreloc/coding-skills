# Installs or uninstalls the Claude Code skills and Cursor rules of this repository for the
# current user. Run it from anywhere inside the repository. Works on Linux and macOS.
#
#   .claude/skills/<name>/  ->  ~/.claude/skills/<name>/   (Claude Code; Cursor also loads it)
#   .cursor/rules/*.mdc     ->  ~/.cursor/rules/           (Cursor user rule files, local to this machine)
#
# `install` and `uninstall` act on both tools; the -claude and -cursor variants on one of them.

export REPO_DIR := justfile_directory()
export SKILLS_SRC := REPO_DIR / ".claude/skills"
export RULES_SRC := REPO_DIR / ".cursor/rules"
export SKILLS_DEST := env("HOME") / ".claude/skills"
export RULES_DEST := env("HOME") / ".cursor/rules"

# List the available recipes
default:
    @just --justfile "{{ justfile() }}" --list

# List the skills and rules available in this repository
list:
    #!/usr/bin/env bash
    set -euo pipefail
    names="$(
      for skill in "$SKILLS_SRC"/*/SKILL.md; do
        [ -f "$skill" ] && basename "$(dirname "$skill")"
      done
      for rule in "$RULES_SRC"/*.mdc; do
        [ -f "$rule" ] && basename "$rule" .mdc
      done
      true
    )"

    if [ -z "$names" ]; then
      echo "No skills or rules found under $REPO_DIR" >&2
      exit 1
    fi

    printf '%-30s %-8s %s\n' NAME CLAUDE CURSOR
    sort -u <<< "$names" | while IFS= read -r name; do
      claude=no; [ ! -f "$SKILLS_SRC/$name/SKILL.md" ] || claude=yes
      cursor=no; [ ! -f "$RULES_SRC/$name.mdc" ] || cursor=yes
      printf '%-30s %-8s %s\n' "$name" "$claude" "$cursor"
    done

# Install the Claude Code skills and the Cursor rules, replacing existing copies
install: install-claude install-cursor

# Install only the Claude Code skills (Cursor also loads them from ~/.claude/skills)
install-claude:
    #!/usr/bin/env bash
    set -euo pipefail
    installed=0
    for skill in "$SKILLS_SRC"/*/; do
      skill="${skill%/}"
      [ -f "$skill/SKILL.md" ] || continue
      name="$(basename "$skill")"
      mkdir -p "$SKILLS_DEST"
      rm -rf "${SKILLS_DEST:?}/$name"
      cp -R "$skill" "$SKILLS_DEST/$name"
      echo "Installed skill: $name -> $SKILLS_DEST/$name"
      installed=$((installed + 1))
    done
    if [ "$installed" -eq 0 ]; then
      echo "Nothing to install: no <name>/SKILL.md found under $SKILLS_SRC" >&2
      exit 1
    fi
    echo "Note: restart Claude Code if ~/.claude/skills did not exist when your session started."

# Install only the Cursor rules
install-cursor:
    #!/usr/bin/env bash
    set -euo pipefail
    installed=0
    for rule in "$RULES_SRC"/*.mdc; do
      [ -f "$rule" ] || continue
      mkdir -p "$RULES_DEST"
      cp -f "$rule" "$RULES_DEST/"
      echo "Installed rule: $(basename "$rule") -> $RULES_DEST/"
      installed=$((installed + 1))
    done
    if [ "$installed" -eq 0 ]; then
      echo "Nothing to install: no .mdc files found under $RULES_SRC" >&2
      exit 1
    fi
    echo "Note: Cursor rules in ~/.cursor/rules stay on this machine and do not sync."

# Uninstall this repository's skills and rules, leaving any others in place
uninstall: uninstall-claude uninstall-cursor

# Uninstall only the Claude Code skills
uninstall-claude:
    #!/usr/bin/env bash
    set -euo pipefail
    removed=0
    for skill in "$SKILLS_SRC"/*/; do
      skill="${skill%/}"
      [ -f "$skill/SKILL.md" ] || continue
      dest="${SKILLS_DEST:?}/$(basename "$skill")"
      [ -e "$dest" ] || [ -L "$dest" ] || continue
      rm -rf "$dest"
      echo "Removed skill: $dest"
      removed=$((removed + 1))
    done
    [ "$removed" -gt 0 ] || echo "No Claude Code skills from this repository are installed."

# Uninstall only the Cursor rules
uninstall-cursor:
    #!/usr/bin/env bash
    set -euo pipefail
    removed=0
    for rule in "$RULES_SRC"/*.mdc; do
      [ -f "$rule" ] || continue
      dest="${RULES_DEST:?}/$(basename "$rule")"
      [ -e "$dest" ] || [ -L "$dest" ] || continue
      rm -f "$dest"
      echo "Removed rule: $dest"
      removed=$((removed + 1))
    done
    [ "$removed" -gt 0 ] || echo "No Cursor rules from this repository are installed."
