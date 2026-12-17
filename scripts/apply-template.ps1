<#
.SYNOPSIS
  Copies a harness template into a project without overwriting anything that already exists.

.DESCRIPTION
  - Stops if the harness or the project has uncommitted changes, or if the project is on
    main/master (the copy goes on a branch so it can be reviewed in a PR).
  - Copies every file of templates/<Template>, then every file of templates/base (the layer all
    templates share) that the template does not have itself, as long as it does not exist in
    the project. Files that already exist are listed and left untouched: merge them by hand or
    with Claude Code.
  - Writes .claude/template.json with the template name and the harness commit it came from
    (template-changes.ps1 uses it later to show what changed).
  - Appends missing lines to .gitignore and .prettierignore (never removes or rewrites lines).
  - Lists the steps that must be done by hand (per template, plus OpenSpec and anvil).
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
if ($Template -eq 'base') { Stop-WithError "'base' is the layer every template shares, not a template: pick one of the others" }
$sourceRel = Join-Path 'templates' $Template
if (-not (Test-Path -LiteralPath (Join-Path $root $sourceRel) -PathType Container)) {
  Stop-WithError "template '$Template' not found in $root\templates"
}
$source = (Resolve-Path -LiteralPath (Join-Path $root $sourceRel)).Path
$base = (Resolve-Path -LiteralPath (Join-Path $root 'templates\base')).Path

# What differs between templates: extra ignore lines, tools the edit hook needs, manual steps.
$settings = @{
  'web-angular' = @{
    Ignore = @(
      @{ File = '.gitignore'; Lines = @('.playwright-mcp/', '.impeccable/'); Comment = 'Output of browser and design tools (machine paths, screenshots)' },
      @{ File = '.prettierignore'; Lines = @('.playwright-mcp/', '.impeccable/'); Comment = 'Output of browser and design tools' }
    )
    Tools = @('prettier', 'eslint', 'stylelint')
    Steps = @(
      'Official plugins at project scope: claude plugin install <name>@claude-plugins-official --scope project (typescript-lsp, security-guidance, frontend-design).'
    )
    Knip = $true
  }
  'node-tooling' = @{
    Ignore = @()
    Tools = @('prettier')
    Steps = @(
      'Fill in package.json (name, description, bin, repository) and choose a licence with the user: LICENSE file and "license" in package.json. The template fixes none.',
      'In an existing project, delete the starter files you do not need (bin/tool.ts, src/cli.ts, test/cli.test.ts): the template is meant for new tools.',
      'npm install, so package-lock.json is created with the pinned dev dependencies (install scripts stay off through .npmrc), then npm run hooks to activate .githooks.',
      'Official plugins at project scope: claude plugin install <name>@claude-plugins-official --scope project (typescript-lsp, security-guidance).'
    )
    Knip = $false
  }
}
if (-not $settings.ContainsKey($Template)) { Stop-WithError "apply-template.ps1 has no settings for '$Template': add an entry to `$settings" }
$own = $settings[$Template]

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
$seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($layer in @($source, $base)) {
  Get-ChildItem -LiteralPath $layer -Recurse -File -Force | Sort-Object FullName | ForEach-Object {
    $rel = $_.FullName.Substring($layer.Length).TrimStart('\', '/')
    # A file the template has itself wins over the same path in the base layer.
    if (-not $seen.Add($rel)) { return }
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

$ignoreNotes = New-Object System.Collections.Generic.List[string]
$ignoreNotes.Add((Add-Lines '.gitignore' @('.claude/settings.local.json', 'CLAUDE.local.md') 'Claude Code: personal settings and instructions'))
$ignoreNotes.Add((Add-Lines '.gitignore' @('graphify-out/') 'Graphify code graph: rebuilt locally (.claude/rules/code-graph.md)'))
$ignoreNotes.Add((Add-Lines '.prettierignore' @('.claude/', '.mcp.json', 'openspec/') 'Claude Code and OpenSpec: files their own tools write'))
foreach ($entry in $own.Ignore) { $ignoreNotes.Add((Add-Lines $entry.File $entry.Lines $entry.Comment)) }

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
if ($own.Knip -and $knip) {
  $todo.Add("In $($knip -join ', '): add `"ignoreFiles`": [`".claude/hooks/*.mjs`"] (knip also scans dot folders and would report the hook as an unused file).")
}
foreach ($tool in $own.Tools) {
  if (-not (Test-Path -LiteralPath (Join-Path $Target "node_modules\$tool\package.json"))) {
    $todo.Add("node_modules\$tool is missing: the edit hook skips it until the dependencies are installed.")
  }
}
$todo.Add('Fill in CLAUDE.md (everything between <angle brackets>) and review .claude/rules/.')
foreach ($step in $own.Steps) { $todo.Add($step) }
$todo.Add('OpenSpec: openspec init --tools claude (in the project root). It keeps openspec/config.yaml: fill in its context.')
$todo.Add('anvil plugin, if this PC does not have it yet: claude plugin marketplace add modular-forge/anvil-hq, then claude plugin install anvil@anvil-hq.')
$todo.Add('anvil: run anvil project link in the project root, so the session briefing finds the project. Without it the anvil part of the workflow in CLAUDE.md does nothing.')
$todo.Add('Code graph, for medium and large projects (small ones can skip it): once per PC uv tool install graphifyy==0.9.129, then graphify update . in the project root. Never graphify install or graphify hook install (they write machine paths into committed files).')
$todo.Add('Review the result with git status and git diff before committing.')

Write-Host 'Manual steps:' -ForegroundColor Cyan
$todo | ForEach-Object { Write-Host "  - $_" }
if ($DryRun) { Write-Host ''; Write-Host '== DRY RUN finished: run again without -DryRun to apply ==' -ForegroundColor Yellow }
