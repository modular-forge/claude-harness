<#
.SYNOPSIS
  Copies a harness template into a project without overwriting anything that already exists.

.DESCRIPTION
  - Stops if the harness or the project has uncommitted changes, or if the project is on
    main/master (the copy goes on a branch so it can be reviewed in a PR).
  - Copies every file of templates/<Template> that does not exist in the project. Files that
    already exist are listed and left untouched: merge them by hand or with Claude Code.
  - Writes .claude/template.json with the template name and the harness commit it came from
    (template-changes.ps1 uses it later to show what changed).
  - Appends missing lines to .gitignore and .prettierignore (never removes or rewrites lines).
  - Lists the steps that must be done by hand (knip, plugins, OpenSpec, anvil).
  ASCII only: Windows PowerShell 5.1 reads .ps1 files without a BOM as ANSI.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File C:\Git\claude-harness\scripts\apply-template.ps1 -Template web-angular -Target C:\Git\<project> -DryRun
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)] [string] $Template,
  [Parameter(Mandatory = $true)] [string] $Target,
  [switch] $DryRun
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
$utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Stop-WithError([string] $message) {
  Write-Host "STOP: $message" -ForegroundColor Red
  exit 1
}

# --- Preconditions ---------------------------------------------------------------------------
$root = (Resolve-Path -LiteralPath (Split-Path -Parent $PSScriptRoot)).Path
$sourceRel = Join-Path 'templates' $Template
if (-not (Test-Path -LiteralPath (Join-Path $root $sourceRel) -PathType Container)) {
  Stop-WithError "template '$Template' not found in $root\templates"
}
$source = (Resolve-Path -LiteralPath (Join-Path $root $sourceRel)).Path

if (-not (Test-Path -LiteralPath $Target -PathType Container)) { Stop-WithError "folder $Target does not exist" }
$Target = (Resolve-Path -LiteralPath $Target).Path
if (-not (Test-Path -LiteralPath (Join-Path $Target '.git'))) {
  Stop-WithError "$Target is not the root of a git repository"
}
if ($Target -eq $root) { Stop-WithError 'the target is the harness itself' }

$harnessDirty = git -C $root status --porcelain
if ($LASTEXITCODE -ne 0) { Stop-WithError 'git status failed in the harness' }
if ($harnessDirty) { Stop-WithError 'claude-harness has uncommitted changes; commit them first (the commit is recorded in the project)' }
$commit = (git -C $root rev-parse HEAD).Trim()

$projectDirty = git -C $Target status --porcelain
if ($LASTEXITCODE -ne 0) { Stop-WithError 'git status failed in the project' }
if ($projectDirty) { Stop-WithError 'the project has uncommitted changes; commit or stash them first' }
$branch = (git -C $Target rev-parse --abbrev-ref HEAD).Trim()
if ($branch -eq 'main' -or $branch -eq 'master') {
  Stop-WithError "you are on '$branch'. Create a branch first: git -C `"$Target`" switch -c chore/claude-harness"
}

if ($DryRun) { Write-Host '== DRY RUN: nothing is written ==' -ForegroundColor Yellow }
Write-Host "Template: $Template (harness commit $($commit.Substring(0, 7)))"
Write-Host "Project:  $Target (branch $branch)"
Write-Host ''

# --- Copy without overwriting ----------------------------------------------------------------
$copied = New-Object System.Collections.Generic.List[string]
$existing = New-Object System.Collections.Generic.List[string]
Get-ChildItem -LiteralPath $source -Recurse -File -Force | Sort-Object FullName | ForEach-Object {
  $rel = $_.FullName.Substring($source.Length).TrimStart('\', '/')
  $dst = Join-Path $Target $rel
  if (Test-Path -LiteralPath $dst) {
    $existing.Add($rel)
    return
  }
  if (-not $DryRun) {
    $folder = Split-Path -Parent $dst
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    Copy-Item -LiteralPath $_.FullName -Destination $dst
  }
  $copied.Add($rel)
}

# --- .claude/template.json -------------------------------------------------------------------
$infoRel = '.claude\template.json'
$infoPath = Join-Path $Target $infoRel
if (Test-Path -LiteralPath $infoPath) {
  $existing.Add("$infoRel (not updated: use template-changes.ps1 -Mark)")
} else {
  $today = (Get-Date).ToString('yyyy-MM-dd')
  $json = "{`n  `"template`": `"$Template`",`n  `"commit`": `"$commit`",`n  `"applied`": `"$today`"`n}`n"
  if (-not $DryRun) {
    $folder = Split-Path -Parent $infoPath
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    [System.IO.File]::WriteAllText($infoPath, $json, $utf8NoBom)
  }
  $copied.Add($infoRel)
}

# --- Lines in .gitignore and .prettierignore ---------------------------------------------------
function Add-Lines([string] $file, [string[]] $lines, [string] $comment) {
  $path = Join-Path $Target $file
  if (-not (Test-Path -LiteralPath $path)) {
    return "  $file does not exist; if needed, create it with: $($lines -join ', ')"
  }
  $current = [System.IO.File]::ReadAllText($path)
  $missing = @($lines | Where-Object { $current -notmatch ('(?m)^' + [regex]::Escape($_) + '\s*$') })
  if ($missing.Count -eq 0) { return "  $file already had every line" }
  $text = $current
  if ($text.Length -gt 0 -and -not $text.EndsWith("`n")) { $text += "`n" }
  $text += "`n# $comment`n" + ($missing -join "`n") + "`n"
  if (-not $DryRun) { [System.IO.File]::WriteAllText($path, $text, $utf8NoBom) }
  return "  $file += $($missing -join ', ')"
}

$ignoreNotes = @(
  (Add-Lines '.gitignore' @('.claude/settings.local.json', 'CLAUDE.local.md') 'Claude Code: personal settings and instructions'),
  (Add-Lines '.gitignore' @('.playwright-mcp/', '.impeccable/') 'Output of browser and design tools (machine paths, screenshots)'),
  (Add-Lines '.prettierignore' @('.claude/', '.mcp.json', 'openspec/') 'Claude Code and OpenSpec: files their own tools write'),
  (Add-Lines '.prettierignore' @('.playwright-mcp/', '.impeccable/') 'Output of browser and design tools')
)

# --- Report ------------------------------------------------------------------------------------
Write-Host "Copied ($($copied.Count)):" -ForegroundColor Green
$copied | ForEach-Object { Write-Host "  $_" }
Write-Host ''
if ($existing.Count -gt 0) {
  Write-Host "Already present, left untouched ($($existing.Count)) -> merge them by hand:" -ForegroundColor Yellow
  $existing | ForEach-Object { Write-Host "  $_" }
  Write-Host ''
}
Write-Host 'Ignore files:'
$ignoreNotes | ForEach-Object { Write-Host $_ }
Write-Host ''

# --- Manual steps ------------------------------------------------------------------------------
$todo = New-Object System.Collections.Generic.List[string]
$knip = @('knip.json', 'knip.jsonc', '.knip.json', '.knip.jsonc') | Where-Object { Test-Path -LiteralPath (Join-Path $Target $_) }
if ($knip) {
  $todo.Add("In $($knip -join ', '): add `"ignoreFiles`": [`".claude/hooks/*.mjs`"] (knip also scans dot folders and would report the hook as an unused file).")
}
foreach ($tool in @('prettier', 'eslint', 'stylelint')) {
  if (-not (Test-Path -LiteralPath (Join-Path $Target "node_modules\$tool\package.json"))) {
    $todo.Add("node_modules\$tool is missing: the lint hook skips it until it is installed (npm ci).")
  }
}
$todo.Add('Fill in CLAUDE.md (everything between <angle brackets>) and review .claude/rules/.')
$todo.Add('Official plugins at project scope: claude plugin install <name>@claude-plugins-official --scope project (typescript-lsp, security-guidance, pr-review-toolkit, frontend-design).')
$todo.Add('OpenSpec: openspec init --tools claude (in the project root).')
$todo.Add('anvil plugin, if this PC does not have it yet: claude plugin marketplace add modular-forge/anvil-hq, then claude plugin install anvil@anvil-hq.')
$todo.Add('anvil: run anvil project link in the project root, so the session briefing finds the project. Without it the anvil part of the workflow in CLAUDE.md does nothing.')
$todo.Add('Review the result with git status and git diff before committing.')

Write-Host 'Manual steps:' -ForegroundColor Cyan
$todo | ForEach-Object { Write-Host "  - $_" }
if ($DryRun) { Write-Host ''; Write-Host '== DRY RUN finished: run again without -DryRun to apply ==' -ForegroundColor Yellow }
