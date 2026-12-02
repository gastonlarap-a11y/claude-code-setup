# PreToolUse hook (Bash) - native PowerShell port of guard-shell-edit.sh for Windows
# without Git Bash. Denies shell commands that write to source files inside the repo
# (pathlib.write_text, open(...,'w'), sed -i, tee, redirections into source files) and
# tells the model to use Edit/Write instead. Generated/temp paths pass.
# Fail-open by design.
$ErrorActionPreference = 'SilentlyContinue'

$raw = [Console]::In.ReadToEnd()
$cmd = ''
# Dialect: 'claude' covers Claude Code and Codex CLI (identical contract);
# 'antigravity' is agy, which reads .toolCall.args.CommandLine and answers {"decision":...}.
$dialect = 'claude'
try {
    $d = $raw | ConvertFrom-Json
    if ($d.tool_input -and $d.tool_input.command) {
        $cmd = [string]$d.tool_input.command
    } elseif ($d.toolCall -and $d.toolCall.args -and $d.toolCall.args.CommandLine) {
        $cmd = [string]$d.toolCall.args.CommandLine
        $dialect = 'antigravity'
    }
} catch { }

function Write-Allow {
    if ($dialect -eq 'antigravity') { Write-Output '{"decision": "allow"}' } else { Write-Output '{}' }
    exit 0
}

if (-not $cmd) { Write-Allow }

$exts = 'cs|ts|tsx|js|jsx|mjs|cjs|json|md|csproj|props|targets|go|kt|kts|dart|py|rb|java|swift|rs|vue|svelte|css|scss|html'

# 1. Which files could this command write? (same logic as guard-shell-edit.sh)
#    - in-place writers (write_text, writeFileSync, open(...'w'), sed -i) take their target
#      as an argument, so every source file the command mentions is a candidate;
#    - redirections and tee write ONLY to the path right after `>`/`>>`/`tee`; a source file
#      the command merely reads is not a target. `> $null` and `2>&1` never qualify.
if ($cmd -match "write_text\s*\(|\.writeFileSync|open\s*\([^)]*[`"'][wa]|sed\s+-i") {
    $targets = [regex]::Matches($cmd, "[A-Za-z0-9_.~`$@{}/\\-]+\.($exts)") | ForEach-Object { $_.Value }
} else {
    $targets = [regex]::Matches($cmd, "(>>?|(^|\s)tee(\s+-a)?)\s*[`"']?(?<path>[^\s|&;<>`"']+)") |
        ForEach-Object { $_.Groups['path'].Value } |
        Where-Object { $_ -match "\.($exts)$" }
}
if (-not $targets) { Write-Allow }

# 2. If every target is a generated/temp path, the write is legitimate tooling work.

$exempt = '(^|[/\\])(dist|build|out|bin|obj|target|coverage|node_modules|vendor|\.git|\.next|\.venv|__pycache__|scratchpad)([/\\]|$)|^/tmp/|^/private/tmp/|^/var/folders/|\$TMPDIR|\$\{TMPDIR|\$env:TEMP|[A-Za-z]:\\Users\\[^\\]+\\AppData\\Local\\Temp'

$protected = $null
foreach ($t in $targets) {
    if ($t -match $exempt) { continue }
    # A path behind a variable cannot be resolved from the command text. $PWD and
    # $CLAUDE_PROJECT_DIR point into the repo, so they stay checked; any other variable is
    # unknowable here - fail-open.
    if ($t.StartsWith('$') -and $t -notmatch '^\$(\{)?(PWD|CLAUDE_PROJECT_DIR)\b') { continue }
    $protected = $t
    break
}
if (-not $protected) { Write-Allow }

# The reason doubles as an instruction: the model reads it and retries correctly.
$reason = "Blocked by policy: this command writes to '$protected' through the shell. " +
          "Use Edit (or Write for a brand-new file) instead - they emit a diff rather than " +
          "re-serializing the whole file, and the harness tracks their state. Read files with " +
          "Read and search with Grep/Glob for the same reason. Shell writes are only for " +
          'generated or temporary paths (dist, build, bin, obj, node_modules, $TMPDIR, /tmp).'

if ($dialect -eq 'antigravity') {
    $out = @{ decision = 'deny'; reason = $reason }
} else {
    $out = @{
        hookSpecificOutput = @{
            hookEventName            = 'PreToolUse'
            permissionDecision       = 'deny'
            permissionDecisionReason = $reason
        }
    }
}
Write-Output ($out | ConvertTo-Json -Compress -Depth 5)
