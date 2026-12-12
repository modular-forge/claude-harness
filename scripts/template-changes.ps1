<#
.SYNOPSIS
  Shows what changed in a template since it was applied to (or last updated in) a project.

.DESCRIPTION
  Reads the project's .claude/template.json (template name and harness commit) and:
  - lists the harness commits that touch that template or the base layer (templates/base,
    shared by every template) since that commit;
  - saves the diff to a temporary file, to hand to Claude Code inside the project.
  With -Mark, after the changes have been applied, records the current harness commit (and the
  date) in template.json so that next time only newer changes show up.
  ASCII only: Windows PowerShell 5.1 reads .ps1 files without a BOM as ANSI.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File C:\Git\claude-harness\scripts\template-changes.ps1 -Project C:\Git\<project>
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File C:\Git\claude-harness\scripts\template-changes.ps1 -Project C:\Git\<project> -Mark
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)] [string] $Project,
  [switch] $Mark
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
$utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Stop-WithError([string] $message) {
  Write-Host "STOP: $message" -ForegroundColor Red
  exit 1
}

$root = (Resolve-Path -LiteralPath (Split-Path -Parent $PSScriptRoot)).Path
if (-not (Test-Path -LiteralPath $Project -PathType Container)) { Stop-WithError "folder $Project does not exist" }
$Project = (Resolve-Path -LiteralPath $Project).Path
$infoPath = Join-Path $Project '.claude\template.json'
if (-not (Test-Path -LiteralPath $infoPath)) { Stop-WithError "$infoPath does not exist (apply the template first)" }

$info = [System.IO.File]::ReadAllText($infoPath) | ConvertFrom-Json
$template = [string] $info.template
$from = [string] $info.commit
if ($template -notmatch '^[a-z0-9-]+$') { Stop-WithError "invalid template name in template.json: $template" }
if ($from -notmatch '^[0-9a-f]{40}$') { Stop-WithError "invalid commit in template.json: $from" }

# In Windows PowerShell 5.1, redirecting a program's stderr while ErrorActionPreference is Stop
# turns any message into a terminating error: relax it for this check only.
$ErrorActionPreference = 'Continue'
git -C $root cat-file -e "$from^{commit}" 2>$null
$exists = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = 'Stop'
if (-not $exists) { Stop-WithError "commit $from is not in the harness (run git pull in $root)" }
$to = (git -C $root rev-parse HEAD).Trim()
$templatePath = "templates/$template"
$basePath = 'templates/base'

if ($Mark) {
  $applied = if ($info.PSObject.Properties.Name -contains 'applied') { [string] $info.applied } else { '' }
  $today = (Get-Date).ToString('yyyy-MM-dd')
  $json = "{`n  `"template`": `"$template`",`n  `"commit`": `"$to`",`n  `"applied`": `"$applied`",`n  `"updated`": `"$today`"`n}`n"
  [System.IO.File]::WriteAllText($infoPath, $json, $utf8NoBom)
  Write-Host "template.json now points to $($to.Substring(0, 7)) ($today). Commit it together with the applied changes."
  exit 0
}

if ($from -eq $to) {
  Write-Host "No changes: the project is already at the current harness commit ($($to.Substring(0, 7)))."
  exit 0
}

Write-Host "Harness commits touching $templatePath or $basePath since $($from.Substring(0, 7)):"
git -C $root log --oneline "$from..$to" -- $templatePath $basePath
Write-Host ''

$output = Join-Path $env:TEMP "template-$template-$($from.Substring(0, 7))-$($to.Substring(0, 7)).diff"
git -C $root diff --output="$output" "$from" "$to" -- $templatePath $basePath
if ($LASTEXITCODE -ne 0) { Stop-WithError 'git diff failed' }
if ((Get-Item -LiteralPath $output).Length -eq 0) {
  Write-Host 'There are new harness commits, but none of them changes this template or the base layer.'
  exit 0
}

Write-Host "Diff saved to: $output"
Write-Host ''
Write-Host 'In Claude Code, inside the project and on a new branch, ask for something like:'
Write-Host "  Apply to this project the template changes in $output."
Write-Host "  Paths in the diff start with $templatePath/ or $basePath/; both map to the project root,"
Write-Host '  so a file moved from one to the other changes nothing in the project. When both have'
Write-Host "  the same file, the one in $templatePath/ applies."
Write-Host "  (With git apply: -p$(($templatePath -split '/').Count + 1) strips either prefix, and --include"
Write-Host '  matches the paths after stripping.)'
Write-Host '  Adapt each change to what this project has already customised and do not touch'
Write-Host '  project-specific content; if a change conflicts with a project decision, ask me.'
Write-Host ''
Write-Host 'After reviewing it: template-changes.ps1 -Project <path> -Mark, then commit.'
