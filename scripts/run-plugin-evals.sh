#!/usr/bin/env bash
# Behavioral evals for dev-plugins: runs `claude plugin eval` (with-plugin arm vs no-plugin
# baseline, reporting the delta) for every plugin that ships an evals/ suite, or for the
# plugins named as arguments. Extra flags after `--` go to `claude plugin eval` verbatim
# (e.g. -- --runs 1 --threshold 0.5 --max-cost-usd 5).
#
# Why a copy: every plugin here sets `defaultEnabled: false` (the "nothing enabled
# globally" rule), and the eval sandbox honors it — the with-arm then runs WITHOUT the
# plugin and every delta reads 0 (CLI 2.1.334 warns "nothing in the eval sandbox enables
# it"). The run therefore evaluates a temp copy whose manifest drops only that key; the
# repo manifests keep the policy.
#
# Local only, on the Claude Code subscription login: it consumes plan quota and must never
# cost money, so there is no CI workflow for it and it refuses to run while ANTHROPIC_API_KEY
# is set (Claude Code would bill that key's API credits instead of the subscription). Scores
# and HTML reports land in the gitignored plugins/<name>/evals/results/. Fails loud; exit 1
# if any plugin's run failed (below threshold, load error, cost ceiling hit).
set -euo pipefail

if [ -n "${ANTHROPIC_API_KEY:-}" ]; then
  echo "run-plugin-evals: ANTHROPIC_API_KEY is set — evals run on your Claude Code subscription login only (no API billing). Unset it and re-run." >&2
  exit 3
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

plugins=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --) shift; break ;;
    *) plugins+=("$1"); shift ;;
  esac
done
eval_args=("$@")

if [ "${#plugins[@]}" -eq 0 ]; then
  for suite in "$repo_root"/plugins/*/evals; do
    [ -d "$suite" ] && plugins+=("$(basename "$(dirname "$suite")")")
  done
fi
[ "${#plugins[@]}" -gt 0 ] || { echo "run-plugin-evals: no plugin ships an evals/ suite" >&2; exit 1; }

command -v claude >/dev/null 2>&1 || { echo "run-plugin-evals: the claude CLI is required" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "run-plugin-evals: jq is required" >&2; exit 1; }

work_dir="$(mktemp -d "${TMPDIR:-/tmp}/plugin-evals.XXXXXX")"
trap 'rm -rf "$work_dir"' EXIT
stamp="$(date -u +%Y-%m-%dT%H-%M-%SZ)"

failed=()
for name in "${plugins[@]}"; do
  source_dir="$repo_root/plugins/$name"
  [ -d "$source_dir/evals" ] || { echo "run-plugin-evals: plugins/$name has no evals/ suite" >&2; exit 1; }

  copy_dir="$work_dir/$name"
  cp -R "$source_dir" "$copy_dir"
  rm -rf "$copy_dir/evals/results"
  jq 'del(.defaultEnabled)' "$source_dir/.claude-plugin/plugin.json" > "$copy_dir/.claude-plugin/plugin.json"

  results_dir="$source_dir/evals/results/$stamp"
  mkdir -p "$results_dir"
  echo "== $name"
  if claude plugin eval "$copy_dir" --trust-plugin --no-publish \
      --output-dir "$results_dir" --report "$results_dir/report.html" \
      --json "$results_dir/result.json" ${eval_args[@]+"${eval_args[@]}"}; then
    :
  else
    failed+=("$name (exit $?)")
  fi
  if [ -f "$results_dir/result.json" ]; then
    jq -r --arg n "$name" \
      '"\($n): score \(.aggregates.overallScore) · mean Δ \(.aggregates.meanDelta) · cases \(.aggregates.casesPassed)/\(.aggregates.casesTotal)\(if .partial then " · PARTIAL: \(.partialReason)" else "" end)"' \
      "$results_dir/result.json"
    # Per case: a Δ near 0 with the skill never firing means its description does not
    # trigger on natural phrasing — fix the description, not the skill body.
    jq -r '.cases[] |
      "   \(.name): Δ \(.aggregates.delta) · skill fired \(
        [.arms.with[] | .graders[] | select(.name == "skill-fired") | select(.passed)] | length
      )/\(.arms.with | length) runs"' "$results_dir/result.json"
  fi
done

if [ "${#failed[@]}" -gt 0 ]; then
  echo "run-plugin-evals: failed: ${failed[*]}" >&2
  exit 1
fi
echo "run-plugin-evals: OK (${plugins[*]})"
