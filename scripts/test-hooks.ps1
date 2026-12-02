# Behavioral tests for the PowerShell guard ports (global/hooks/guard-*.ps1), in BOTH
# directions, over the SAME cases as scripts/test-hooks.sh (scripts/fixtures/hook-cases.json).
# The ports are a separate implementation of each guard, so the bash runner proves nothing
# about them. Runs in CI under Windows PowerShell 5.1 (installer-smoke.yml), each hook in a
# child powershell.exe exactly as install.ps1 wires it, so [Console]::In sees the payload.
# Dialects: install.ps1 wires the ports for Claude Code only; guard-shell-edit.ps1 also
# speaks Antigravity, so that port is exercised in both. CI script: fails loud.
$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent $PSScriptRoot
$HooksDir = Join-Path $RepoRoot 'global\hooks'
$CasesFile = Join-Path $RepoRoot 'scripts\fixtures\hook-cases.json'
$AntigravityPorts = @('guard-shell-edit')

$WorkDir = Join-Path ([IO.Path]::GetTempPath()) ('test-hooks-' + [guid]::NewGuid().ToString('N'))
$OnMain = Join-Path $WorkDir 'on-main'
$OnFeature = Join-Path $WorkDir 'on-feature'
New-Item -ItemType Directory -Force -Path $OnMain, $OnFeature | Out-Null
# Unborn branches are enough: `git branch --show-current` reports them without a commit.
& git init -q -b main $OnMain
if ($LASTEXITCODE -ne 0) { throw 'git init failed' }
& git init -q -b feat/x $OnFeature
if ($LASTEXITCODE -ne 0) { throw 'git init failed' }

# ConvertTo-, not New-: PSScriptAnalyzer demands ShouldProcess on state-changing verbs.
function ConvertTo-HookPayload([string]$Dialect, [string]$Command, [string]$Cwd) {
    if ($Dialect -eq 'antigravity') {
        $payload = @{ toolCall = @{ args = @{ CommandLine = $Command } } }
        if ($Cwd) { $payload.workspaceRoot = $Cwd }
    } else {
        $payload = @{ tool_input = @{ command = $Command } }
        if ($Cwd) { $payload.cwd = $Cwd }
    }
    return ($payload | ConvertTo-Json -Compress -Depth 5)
}

function Get-CwdForBranch([string]$Branch) {
    switch ($Branch) {
        'main' { return $OnMain }
        'feature' { return $OnFeature }
        default { return '' }
    }
}

$script:Passed = 0
$script:Failed = 0

function Invoke-Case([string]$Hook, [string]$Expect, [string]$Dialect, [string]$Stdin, [string]$Label) {
    $hookPath = Join-Path $HooksDir ($Hook + '.ps1')
    $output = $Stdin | powershell.exe -NoProfile -ExecutionPolicy Bypass -File $hookPath | Out-String
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAIL [$Hook/$Dialect] exit $LASTEXITCODE (fail-open contract requires 0): $Label"
        $script:Failed++; return
    }
    try {
        $parsed = $output | ConvertFrom-Json
    } catch {
        Write-Host "FAIL [$Hook/$Dialect] stdout is not valid JSON: $Label -> $output"
        $script:Failed++; return
    }
    $actual = 'allow'
    if ($parsed.hookSpecificOutput -and $parsed.hookSpecificOutput.permissionDecision) {
        $actual = [string]$parsed.hookSpecificOutput.permissionDecision
    } elseif ($parsed.decision) {
        $actual = [string]$parsed.decision
    }
    if ($actual -ne $Expect) {
        Write-Host "FAIL [$Hook/$Dialect] expected $Expect, got ${actual}: $Label"
        $script:Failed++; return
    }
    $script:Passed++
}

try {
    $cases = ([IO.File]::ReadAllText($CasesFile) | ConvertFrom-Json).cases
    foreach ($case in $cases) {
        if (-not (Test-Path (Join-Path $HooksDir ($case.hook + '.ps1')))) {
            throw "unknown hook '$($case.hook)' (no .ps1 port)"
        }
        if ($case.PSObject.Properties.Name -contains 'raw') {
            Invoke-Case $case.hook $case.expect 'raw' $case.raw "raw stdin '$($case.raw)'"
            continue
        }
        $branch = ''
        if ($case.PSObject.Properties.Name -contains 'branch') { $branch = $case.branch }
        $cwd = Get-CwdForBranch $branch
        $dialects = @('claude')
        if ($AntigravityPorts -contains $case.hook) { $dialects += 'antigravity' }
        foreach ($dialect in $dialects) {
            Invoke-Case $case.hook $case.expect $dialect (ConvertTo-HookPayload $dialect $case.command $cwd) $case.command
        }
    }
} finally {
    Remove-Item -Recurse -Force $WorkDir -ErrorAction SilentlyContinue
}

Write-Host "test-hooks (PowerShell $($PSVersionTable.PSVersion)): $($script:Passed) passed, $($script:Failed) failed"
if ($script:Failed -gt 0) { exit 1 }
