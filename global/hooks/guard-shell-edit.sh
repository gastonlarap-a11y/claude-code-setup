#!/usr/bin/env bash
# PreToolUse hook: keep the shell out of the editing business.
# Measured problem: an agent rewrote whole React/C# files through `python3 -c` +
# pathlib.write_text() heredocs instead of Edit/Write — 229 such commands in a single
# session, averaging 14 lines each, against only 245 Edit calls. That burns output tokens
# (whole file vs diff), loses the edit-tracking the harness does for Edit/Write, and is
# error-prone. This denies shell writes that target source files inside the repo and tells
# the model what to use instead. Generated/temp paths pass.
# Works on Claude Code, Codex CLI and Antigravity CLI via lib/agent-io.sh.
# Fail-open by design: anything unparseable proceeds untouched.
set -uo pipefail

# shellcheck source=lib/agent-io.sh disable=SC1091
. "$(dirname "${BASH_SOURCE[0]}")/lib/agent-io.sh" 2>/dev/null || { echo '{}'; exit 0; }

hook_read_command
[ -n "${HOOK_CMD:-}" ] || hook_allow

cmd="$HOOK_CMD"

# Source extensions worth protecting. Data/log/text files are deliberately absent:
# scripting those is normal shell work.
exts='cs|ts|tsx|js|jsx|mjs|cjs|json|md|csproj|props|targets|go|kt|kts|dart|py|rb|java|swift|rs|vue|svelte|css|scss|html'

# 1. Which files could this command write? Two kinds of writer, two ways to find targets:
#    - in-place writers (write_text, writeFileSync, open(...'w'), sed -i) take their target
#      as an argument, so every source file the command mentions is a candidate;
#    - redirections and tee write ONLY to the path right after `>`/`>>`/`tee`. A source file
#      the same command merely reads (`jq . a.json > "$TMPDIR/b.json"`) is not a target —
#      counting it was a measured false positive. `> /dev/null` and `2>&1` never qualify.
set -f  # the command may contain globs; do not let the shell expand them
if printf '%s' "$cmd" | grep -qE 'write_text[[:space:]]*\(|\.writeFileSync|open[[:space:]]*\([^)]*["'"'"'][wa]|sed[[:space:]]+-i'; then
  targets="$(printf '%s' "$cmd" | grep -oE '[A-Za-z0-9_.~$@{}/-]+\.('"$exts"')' || true)"
else
  targets="$(printf '%s' "$cmd" \
    | grep -oE '(>>?|(^|[[:space:]])tee([[:space:]]+-a)?)[[:space:]]*["'"'"']?[^[:space:]|&;<>"'"'"']+' \
    | sed -E 's/^[[:space:]]*(>>?|tee([[:space:]]+-a)?)[[:space:]]*["'"'"']?//' \
    | grep -E '\.('"$exts"')$' || true)"
fi
[ -n "$targets" ] || hook_allow

# 2. If every target is a generated/temp path, the write is legitimate tooling work.

# shellcheck disable=SC2016  # this is a regex: $TMPDIR must stay literal, not expand
exempt='(^|/)(dist|build|out|bin|obj|target|coverage|node_modules|vendor|\.git|\.next|\.venv|__pycache__|scratchpad)(/|$)|^/tmp/|^/private/tmp/|^/var/folders/|\$TMPDIR|\$\{TMPDIR'

protected=""
while IFS= read -r t; do
  [ -n "$t" ] || continue
  printf '%s' "$t" | grep -qE "$exempt" && continue
  # A path behind a shell variable cannot be resolved from the command text. $PWD and
  # $CLAUDE_PROJECT_DIR point into the repo, so they stay checked; any other variable
  # (a script's work dir, a loop var) is unknowable here — fail-open, as everywhere else.
  # shellcheck disable=SC2016  # literal patterns: the text names a variable, nothing expands
  case "$t" in
    '$PWD'*|'${PWD}'*|'$CLAUDE_PROJECT_DIR'*|'${CLAUDE_PROJECT_DIR}'*) ;;
    '$'*) continue ;;
  esac
  protected="$t"
  break
done <<EOF
$targets
EOF

[ -n "$protected" ] || hook_allow

hook_deny "Blocked by policy: this command writes to '$protected' through the shell. Use Edit (or Write for a brand-new file) instead — they emit a diff rather than re-serializing the whole file, and the harness tracks their state. Read files with Read and search with Grep/Glob for the same reason. Shell writes are only for generated or temporary paths (dist, build, bin, obj, node_modules, \$TMPDIR, /tmp)."
