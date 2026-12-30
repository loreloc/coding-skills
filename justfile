# Installs or uninstalls the skills (Claude Code, OpenCode) and Cursor rules of this repository for
# the current user. Run it from anywhere inside the repository. Works on Linux and macOS.
#
#   .claude/skills/<name>/  ->  ~/.claude/skills/<name>/   (Claude Code; Cursor also loads it)
#   .opencode/skills/<name>/  ->  ~/.config/opencode/skills/<name>/   (OpenCode; skills identical to
#                                 the Claude Code ones are symlinks, installed as regular files)
#   .cursor/rules/*.mdc     ->  ~/.cursor/rules/           (Cursor user rule files, local to this machine)
#
# `install` and `uninstall` act on all tools; the -claude, -opencode, and -cursor variants on one.

export REPO_DIR := justfile_directory()
export SKILLS_SRC := REPO_DIR / ".claude/skills"
export OPENCODE_SKILLS_SRC := REPO_DIR / ".opencode/skills"
export RULES_SRC := REPO_DIR / ".cursor/rules"
export SKILLS_DEST := env("HOME") / ".claude/skills"
export RULES_DEST := env("HOME") / ".cursor/rules"

# OpenCode follows XDG_CONFIG_HOME and treats an empty value as unset
xdg_config := env("XDG_CONFIG_HOME", "")
config_home := if xdg_config == "" { env("HOME") / ".config" } else { xdg_config }
export OPENCODE_SKILLS_DEST := config_home / "opencode/skills"

# List the available recipes
default:
    @just --justfile "{{ justfile() }}" --list

# List the skills and rules available in this repository
list:
    #!/usr/bin/env bash
    set -euo pipefail
    names="$(
      for skill in "$SKILLS_SRC"/*/SKILL.md "$OPENCODE_SKILLS_SRC"/*/SKILL.md; do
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

    printf '%-30s %-8s %-10s %s\n' NAME CLAUDE OPENCODE CURSOR
    sort -u <<< "$names" | while IFS= read -r name; do
      claude=no; [ ! -f "$SKILLS_SRC/$name/SKILL.md" ] || claude=yes
      opencode=no; [ ! -f "$OPENCODE_SKILLS_SRC/$name/SKILL.md" ] || opencode=yes
      cursor=no; [ ! -f "$RULES_SRC/$name.mdc" ] || cursor=yes
      printf '%-30s %-8s %-10s %s\n' "$name" "$claude" "$opencode" "$cursor"
    done

# Install the skills and the Cursor rules for all tools, replacing existing copies
install: install-claude install-opencode install-cursor

# Install only the Claude Code skills (Cursor also loads them from ~/.claude/skills)
install-claude: (_install-skills SKILLS_SRC SKILLS_DEST)
    @echo "Note: restart Claude Code if ~/.claude/skills did not exist when your session started."

# Install only the OpenCode skills
install-opencode: (_install-skills OPENCODE_SKILLS_SRC OPENCODE_SKILLS_DEST)

_install-skills $src $dest:
    #!/usr/bin/env bash
    set -euo pipefail
    installed=0
    for skill in "$src"/*/; do
      skill="${skill%/}"
      [ -f "$skill/SKILL.md" ] || continue
      name="$(basename "$skill")"
      mkdir -p "$dest"
      rm -rf "${dest:?}/$name"
      cp -RL "$skill" "$dest/$name"  # -L: copy the files behind symlinked skills
      echo "Installed skill: $name -> $dest/$name"
      installed=$((installed + 1))
    done
    if [ "$installed" -eq 0 ]; then
      echo "Nothing to install: no <name>/SKILL.md found under $src" >&2
      exit 1
    fi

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
uninstall: uninstall-claude uninstall-opencode uninstall-cursor

# Uninstall only the Claude Code skills
uninstall-claude: (_uninstall-skills SKILLS_SRC SKILLS_DEST)

# Uninstall only the OpenCode skills
uninstall-opencode: (_uninstall-skills OPENCODE_SKILLS_SRC OPENCODE_SKILLS_DEST)

_uninstall-skills $src $dest:
    #!/usr/bin/env bash
    set -euo pipefail
    removed=0
    for skill in "$src"/*/; do
      skill="${skill%/}"
      [ -f "$skill/SKILL.md" ] || continue
      target="${dest:?}/$(basename "$skill")"
      [ -e "$target" ] || [ -L "$target" ] || continue
      rm -rf "$target"
      echo "Removed skill: $target"
      removed=$((removed + 1))
    done
    [ "$removed" -gt 0 ] || echo "No skills from this repository are installed in $dest."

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
