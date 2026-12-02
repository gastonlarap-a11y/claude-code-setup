#!/usr/bin/env bash
# Behavioral tests for the bash guard hooks (global/hooks/guard-*.sh), in BOTH directions:
# each case in scripts/fixtures/hook-cases.json says whether the guard must deny or allow.
# A guard that never fires and a guard that blocks legitimate work are both failures —
# structural checks (shellcheck, JSON) catch neither. Every case runs in each dialect the
# bash guards speak (Claude Code/Codex and Antigravity, via lib/agent-io.sh), and also
# asserts the fail-open contract: exit 0 and valid JSON on stdout, whatever the input.
# The PowerShell ports have their own runner over the same cases: scripts/test-hooks.ps1.
# CI script: fails loud.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cases_file="$repo_root/scripts/fixtures/hook-cases.json"
hooks_dir="$repo_root/global/hooks"

command -v jq >/dev/null 2>&1 || { echo "test-hooks: jq is required" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "test-hooks: git is required" >&2; exit 1; }

# Explicit template: BSD mktemp ignores $TMPDIR without one (and sandboxes only allow $TMPDIR).
work_dir="$(mktemp -d "${TMPDIR:-/tmp}/test-hooks.XXXXXX")"
trap 'rm -rf "$work_dir"' EXIT
# Unborn branches are enough: `git branch --show-current` reports them without a commit.
git init -q -b main "$work_dir/on-main"
git init -q -b feat/x "$work_dir/on-feature"

# Builds the stdin payload a given agent CLI sends for a shell tool call.
build_payload() {
  local dialect="$1" command="$2" cwd="$3"
  case "$dialect" in
    claude)
      jq -cn --arg c "$command" --arg d "$cwd" \
        '{tool_input: {command: $c}} + (if $d == "" then {} else {cwd: $d} end)' ;;
    antigravity)
      jq -cn --arg c "$command" --arg d "$cwd" \
        '{toolCall: {args: {CommandLine: $c}}} + (if $d == "" then {} else {workspaceRoot: $d} end)' ;;
  esac
}

# Normalizes both output dialects to "deny" or "allow".
decision_of() {
  jq -r '.hookSpecificOutput.permissionDecision // .decision // "allow"'
}

cwd_for_branch() {
  case "$1" in
    main) printf '%s' "$work_dir/on-main" ;;
    feature) printf '%s' "$work_dir/on-feature" ;;
    *) printf '' ;;
  esac
}

passed=0
failed=0

run_case() {
  local hook="$1" expect="$2" dialect="$3" stdin="$4" label="$5"
  local output exit_code=0 actual
  output="$(printf '%s' "$stdin" | bash "$hooks_dir/$hook.sh")" || exit_code=$?

  if [ "$exit_code" -ne 0 ]; then
    echo "FAIL [$hook/$dialect] exit $exit_code (fail-open contract requires 0): $label"
    failed=$((failed + 1)); return
  fi
  if ! actual="$(printf '%s' "$output" | decision_of 2>/dev/null)"; then
    echo "FAIL [$hook/$dialect] stdout is not valid JSON: $label -> $output"
    failed=$((failed + 1)); return
  fi
  if [ "$actual" != "$expect" ]; then
    echo "FAIL [$hook/$dialect] expected $expect, got $actual: $label"
    failed=$((failed + 1)); return
  fi
  passed=$((passed + 1))
}

while IFS= read -r case_json; do
  hook="$(jq -r '.hook' <<<"$case_json")"
  expect="$(jq -r '.expect' <<<"$case_json")"
  [ -f "$hooks_dir/$hook.sh" ] || { echo "test-hooks: unknown hook '$hook'" >&2; exit 1; }

  if jq -e 'has("raw")' >/dev/null <<<"$case_json"; then
    raw="$(jq -r '.raw' <<<"$case_json")"
    run_case "$hook" "$expect" "raw" "$raw" "raw stdin '$raw'"
    continue
  fi

  command="$(jq -r '.command' <<<"$case_json")"
  cwd="$(cwd_for_branch "$(jq -r '.branch // ""' <<<"$case_json")")"
  for dialect in claude antigravity; do
    run_case "$hook" "$expect" "$dialect" "$(build_payload "$dialect" "$command" "$cwd")" "$command"
  done
done < <(jq -c '.cases[]' "$cases_file")

echo "test-hooks: $passed passed, $failed failed"
[ "$failed" -eq 0 ]
