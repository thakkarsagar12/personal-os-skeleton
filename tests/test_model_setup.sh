#!/usr/bin/env bash
# Model-aware setup contract. Sourced by tests/run.sh.
R="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
S="$R/.claude/settings.json"
# .claude/skills is a symlink to .agents/skills, so both paths are one source.

# 1. settings.json exists and is valid JSON
assert_ok test -f "$S"
assert_ok python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$S"

# 2. auto permission mode
assert_eq "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("permissions",{}).get("defaultMode",""))' "$S" 2>/dev/null)" "auto" "permissions.defaultMode"

# 3. deny rules for irreversible actions (substring match)
deny="$(python3 -c 'import json,sys; print("\n".join(json.load(open(sys.argv[1])).get("permissions",{}).get("deny",[])))' "$S" 2>/dev/null)"
for pat in 'git reset --hard' 'git push --force' 'rm -rf' '.env' '.ssh'; do
  assert_ok grep -qF -- "$pat" <<<"$deny"
  grep -qF -- "$pat" <<<"$deny" || echo "FAIL detail: no deny rule contains '$pat'"
done

# 4-6. skills mention model, settings.json, auto, /doctor prompt-audit
for f in "$R/.claude/skills/init-os/SKILL.md" "$R/.agents/skills/init-os/SKILL.md"; do
  assert_ok grep -qi 'model' "$f"
  assert_ok grep -q 'settings.json' "$f"
  assert_ok grep -qi 'auto' "$f"
  assert_ok grep -qF '/doctor prompt-audit' "$f"
done
assert_ok test -f "$R/.claude/skills/weekly-review/SKILL.md"
# cost, default model, no cloud (init-os)
I="$R/.claude/skills/init-os/SKILL.md"
assert_ok grep -qi 'cost' "$I"
assert_ok grep -qi 'sonnet' "$I"
assert_ok grep -qi 'default' "$I"
assert_ok grep -qi 'local' "$I"
assert_ok grep -qF 'RemoteTrigger' <<<"$deny"
bad="$(grep -i 'cloud session' "$I" 2>/dev/null | grep -viE '\b(no|never|avoid)\b')"
assert_eq "$bad" "" "init-os recommends cloud sessions: $bad"
for f in "$R/.claude/skills/weekly-review/SKILL.md" "$R/.agents/skills/weekly-review/SKILL.md"; do
  assert_ok grep -qi 'model' "$f"
  assert_ok grep -qF '/doctor prompt-audit' "$f"
  assert_ok grep -qi 'cost' "$f"
done

# 7. model-audit record
M="$R/system/model-audit.md"
assert_ok test -f "$M"
assert_ok grep -q '^model:' "$M"
assert_ok grep -q '^audited:' "$M"

# 8. no shouting in tracked markdown
shout="$(cd "$R" && git ls-files '*.md' | xargs grep -nwE 'IMPORTANT|CRITICAL|MANDATORY|MUST' 2>/dev/null)"
assert_eq "$shout" "" "shouting words in tracked markdown: $(echo "$shout" | head -3)"
