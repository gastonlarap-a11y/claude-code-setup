---
paths:
  - "**/*.sh"
  - "**/*.ps1"
---

# Shell and PowerShell scripts

- Error contract by location. `global/hooks/*` and `global/statusline.*` are fail-open:
  bash uses `set -uo pipefail` (never `-e`), PowerShell `$ErrorActionPreference = 'SilentlyContinue'`,
  and every unexpected path emits the no-op output (`{}`) and exits 0. `install.*` and
  `scripts/*` fail loud: bash uses `set -euo pipefail`; `install.ps1` checks `$LASTEXITCODE`
  after each native call and prints the failure — never a silent skip.
- Every hook, `global/statusline.sh` and `install.sh` has a `.ps1` twin, changed in the same
  commit. `scripts/check-*.sh` are CI-only (Linux) and have none.
- `.ps1` files must run under Windows PowerShell 5.1, not only `pwsh` — the smoke matrix
  executes `install.ps1` with `powershell.exe`.
- Agent payload dialects (Claude Code / Codex vs Antigravity) are parsed and emitted only in
  `global/hooks/lib/agent-io.sh`; a new bash guard sources it instead of reading stdin itself.
- A hook opens with a comment naming its event and matcher, its purpose, and its fail-open
  behavior — as the existing hooks do.
- No `A && B || C`: CI's older shellcheck flags SC2015. Use `if`/`then`, or, when the fallback
  is the intent, add `# shellcheck disable=SC2015` with the reason (see `format-on-edit.sh`).
