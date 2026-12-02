#!/usr/bin/env bash
# Ledger guard (HARNESS-LEDGER.md): every standing control — path-scoped rules and guard
# hooks — must say why it exists and when to re-test it. Controls written "just in case"
# pile up and are never removed (2026 rule-maintenance studies: stale instructions are the
# largest failure class), so the ledger makes retirement a scheduled event, not a memory.
#   fail: a control has no entry · an entry has no valid `Review by` · an entry names a path
#         that no longer exists
#   warn: a `Review by` date has passed (re-test the control; CI stays green)
# CI script: fails loud.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ledger="$root/HARNESS-LEDGER.md"
today="${LEDGER_TODAY:-$(date -u +%Y-%m-%d)}"

[ -f "$ledger" ] || { echo "check-ledger: $ledger is missing" >&2; exit 1; }

errors=0
fail() { echo "check-ledger: $*" >&2; errors=$((errors + 1)); }

# Entries: "## <path>" headings after the format example (fenced blocks are skipped).
entries="$(awk '/^```/{fence=!fence; next} !fence && /^## /{sub(/^## /,""); print}' "$ledger")"

# 1. Every control has an entry.
while IFS= read -r control; do
  [ -n "$control" ] || continue
  grep -qxF "$control" <<<"$entries" || fail "no ledger entry for $control"
done < <(cd "$root" && ls global/rules/*.md .claude/rules/*.md global/hooks/guard-*.sh 2>/dev/null)

# 2. Every entry points at a real path and carries a valid review date.
overdue=0
while IFS= read -r entry; do
  [ -n "$entry" ] || continue
  [ -e "$root/$entry" ] || fail "entry for $entry, which no longer exists — delete the entry"
  review="$(awk -v e="## $entry" '
    /^```/{fence=!fence; next}
    !fence && $0 == e {inside=1; next}
    inside && /^## /{exit}
    inside && /^- Review by:/{sub(/^- Review by:[[:space:]]*/,""); print; exit}' "$ledger")"
  if ! [[ "$review" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
    fail "entry for $entry has no '- Review by: YYYY-MM-DD' line"
    continue
  fi
  if [[ "$review" < "$today" || "$review" == "$today" ]]; then
    echo "check-ledger: WARN review due for $entry (since $review) — re-test it, then push the date or retire it"
    overdue=$((overdue + 1))
  fi
done <<<"$entries"

[ "$errors" -eq 0 ] || exit 1
echo "check-ledger: OK ($(grep -c . <<<"$entries") entries, $overdue due for review)"
