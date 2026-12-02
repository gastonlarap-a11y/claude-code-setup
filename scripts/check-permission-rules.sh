#!/usr/bin/env bash
# Permission-rule syntax guard. The legacy prefix form `Tool(prefix:*)` treats `prefix`
# literally, so mixing it with wildcards — `Bash(*DROP TABLE*:*)` — yields a rule that only
# matches commands containing a literal `*` there: it silently never fires. That exact bug
# shipped in global/settings.json deny rules until 2026-12 (see CHANGELOG). A deny rule
# that never fires looks identical to a working one, so this is checked mechanically.
# Fix for an offending rule: drop the trailing `:*` and keep the wildcards
# (`Bash(*DROP TABLE*)`), or drop the inner wildcards and keep the prefix form.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
settings_files=("$root/global/settings.json" "$root/.claude/settings.json")

offenders="$(
  jq -r '
    (.permissions // {}) | to_entries[]
    | select(.value | type == "array") | .key as $list | .value[]
    | select(test("^[A-Za-z_]+\\(.*\\*.*:\\*\\)$"))
    | "\($list): \(.)"
  ' "${settings_files[@]}"
)"

if [ -n "$offenders" ]; then
  echo "check-permission-rules: rules mixing wildcards with the ':*' prefix form never match:" >&2
  printf '  %s\n' "$offenders" >&2
  exit 1
fi
echo "check-permission-rules: OK (no wildcard + ':*' prefix rules in ${#settings_files[@]} settings files)"
