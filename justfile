# Generates the skills of this repository for Claude Code, OpenCode, and Cursor (with render.sh), and
# installs or uninstalls them for the current user. Run it from anywhere inside the repository. Works
# on Linux and macOS.
#
#   skills/<name>.md  ->  ~/.claude/skills/<name>/SKILL.md            (Claude Code)
#                     ->  ~/.config/opencode/skills/<name>/SKILL.md   (OpenCode)
#                     ->  ~/.cursor/rules/<name>.mdc                  (Cursor)
#
# `install` and `uninstall` act on all tools; the -claude, -opencode, and -cursor variants on one.

export SKILLS_SRC := justfile_directory() / "skills"
export RENDER := justfile_directory() / "render.sh"
export CLAUDE_DEST := env("HOME") / ".claude/skills"
export CURSOR_DEST := env("HOME") / ".cursor/rules"

# OpenCode follows XDG_CONFIG_HOME and treats an empty value as unset
xdg_config := env("XDG_CONFIG_HOME", "")
config_home := if xdg_config == "" { env("HOME") / ".config" } else { xdg_config }
export OPENCODE_DEST := config_home / "opencode/skills"

# Show the available recipes
help:
    @just --justfile "{{ justfile() }}" --list

# List the skills available in this repository, with the tldr of each
list:
    #!/usr/bin/env bash
    set -euo pipefail
    for skill in "$SKILLS_SRC"/*.md; do
      [ -f "$skill" ] || continue
      tldr="$(awk '/^tldr:/ { sub(/^tldr: */, ""); print; exit }' "$skill")"
      printf '%-20s %s\n' "$(basename "$skill" .md)" "$tldr"
    done

# Print the version of a skill for one tool (claude, opencode, or cursor)
render $tool $name:
    @"$RENDER" "$tool" "$name"

# Install the skills for all tools, replacing existing copies
install: install-claude install-opencode install-cursor

# Install only the Claude Code skills (Cursor and OpenCode also load them from ~/.claude/skills)
install-claude: (_install "claude" CLAUDE_DEST)
    @echo "Note: restart Claude Code if ~/.claude/skills did not exist when your session started."

# Install only the OpenCode skills
install-opencode: (_install "opencode" OPENCODE_DEST)

# Install only the Cursor rules
install-cursor: (_install "cursor" CURSOR_DEST)
    @echo "Note: Cursor rules in ~/.cursor/rules stay on this machine and do not sync."

# Everything is generated before anything is replaced, so an invalid source leaves existing copies alone
_install $tool $dest:
    #!/usr/bin/env bash
    set -euo pipefail
    generated="$(mktemp -d)"
    trap 'rm -rf "$generated"' EXIT
    for skill in "$SKILLS_SRC"/*.md; do
      if [ ! -f "$skill" ]; then
        echo "Nothing to install: no .md files found under $SKILLS_SRC" >&2
        exit 1
      fi
      name="$(basename "$skill" .md)"
      if [ "$tool" = cursor ]; then
        target="$generated/$name.mdc"
      else
        mkdir "$generated/$name"
        target="$generated/$name/SKILL.md"
      fi
      "$RENDER" "$tool" "$name" > "$target"
    done
    mkdir -p "$dest"
    for item in "$generated"/*; do
      target="${dest:?}/$(basename "$item")"
      rm -rf "$target"
      cp -R "$item" "$target"
      echo "Installed for $tool: $target"
    done

# Uninstall this repository's skills for all tools, leaving any others in place
uninstall: uninstall-claude uninstall-opencode uninstall-cursor

# Uninstall only the Claude Code skills
uninstall-claude: (_uninstall CLAUDE_DEST "")

# Uninstall only the OpenCode skills
uninstall-opencode: (_uninstall OPENCODE_DEST "")

# Uninstall only the Cursor rules
uninstall-cursor: (_uninstall CURSOR_DEST ".mdc")

_uninstall $dest $extension:
    #!/usr/bin/env bash
    set -euo pipefail
    removed=0
    for skill in "$SKILLS_SRC"/*.md; do
      [ -f "$skill" ] || continue
      target="${dest:?}/$(basename "$skill" .md)$extension"
      [ -e "$target" ] || [ -L "$target" ] || continue
      rm -rf "$target"
      echo "Removed: $target"
      removed=$((removed + 1))
    done
    [ "$removed" -gt 0 ] || echo "Nothing from this repository is installed in $dest."
