#!/usr/bin/env bash
# Cross-tool layout: AGENTS.md + .agents/skills are canonical; Claude paths point at them.
R="$(dirname "${BASH_SOURCE[0]}")/.."
assert_ok test -f "$R/AGENTS.md"
assert_ok grep -qx '@AGENTS.md' "$R/CLAUDE.md"
assert_ok test -L "$R/.claude/skills"
assert_eq "$(readlink "$R/.claude/skills")" "../.agents/skills" ".claude/skills symlink target"
for d in "$R"/.agents/skills/*/; do assert_ok test -f "$d/SKILL.md"; done
