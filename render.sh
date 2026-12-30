#!/usr/bin/env bash
# Prints the version of a skill for one tool, generated from skills/<name>.md.
#
# Usage: ./render.sh <claude|opencode|cursor> <name>
#
# Drops the tldr (used by `just list`), turns the skill header into a rule header for Cursor, and
# resolves the markers:
#
#   <!-- tool: claude -->   text for the tools listed, separated by commas
#   <!-- else -->           optional: text for the tools not listed above
#   <!-- end -->

set -euo pipefail

if [ $# -ne 2 ]; then
  echo "Usage: $0 <claude|opencode|cursor> <name>" >&2
  exit 1
fi

tool="$1"
name="$2"
source="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills/$name.md"

case "$tool" in
  claude|opencode|cursor) ;;
  *) echo "Unknown tool: $tool (use claude, opencode, or cursor)" >&2; exit 1 ;;
esac

if [ ! -f "$source" ]; then
  echo "Unknown skill: $name (see: just list)" >&2
  exit 1
fi

awk -v tool="$tool" '
  function fail(message) {
    print FILENAME ":" FNR ": " message > "/dev/stderr"
    failed = 1
    exit 1
  }

  BEGIN { keep = 1 }

  # Header
  FNR == 1 && $0 == "---" { header = 1; print; next }
  header && $0 == "---" {
    if (tool == "cursor") print "globs:\nalwaysApply: false"
    header = 0; print; next
  }
  header && /^tldr:/ { next }
  header && tool == "cursor" && /^name:/ { next }

  # Markers
  /^<!-- tool: .* -->$/ {
    list = $0
    sub(/^<!-- tool: /, "", list)
    sub(/ -->$/, "", list)
    count = split(list, tools, /, */)
    if (in_else) fail("tool marker after else")
    if (!in_block) matched = 0
    in_block = 1
    keep = 0
    for (i = 1; i <= count; i++) {
      if (tools[i] !~ /^(claude|opencode|cursor)$/) fail("unknown tool: " tools[i])
      if (tools[i] == tool) keep = matched = 1
    }
    next
  }
  /^<!-- else -->$/ {
    if (!in_block) fail("else marker without an open block")
    if (in_else) fail("second else marker in the same block")
    in_else = 1; keep = !matched; next
  }
  /^<!-- end -->$/ {
    if (!in_block) fail("end marker without an open block")
    in_block = in_else = 0; keep = 1; next
  }
  /<!-- *(tool|else|end)/ { fail("malformed marker: " $0) }

  keep

  END { if (!failed && in_block) fail("block without an end marker") }
' "$source"
