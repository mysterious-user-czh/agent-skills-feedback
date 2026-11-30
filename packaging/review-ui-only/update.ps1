[CmdletBinding()]
param(
    [string]$InstallRoot = 'D:\KimiData\agent-feedback'
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$source = Join-Path $PSScriptRoot 'review-ui'
$target = Join-Path ([IO.Path]::GetFullPath($InstallRoot)) 'review-ui'
foreach ($name in @('index.html', 'styles.css', 'src\main.js')) {
    if (-not (Test-Path (Join-Path $source $name))) { throw "Bundled review UI file is missing: $name" }
}
if (-not (Test-Path $target)) {
    throw "Existing review UI not found: $target. No MCP, collector, Skill, database, or configuration was changed."
}
$backup = "$target.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-Item $target $backup -Recurse -Force
try {
    Copy-Item "$source\*" $target -Recurse -Force
    foreach ($name in @('index.html', 'styles.css', 'src\main.js')) {
        if (-not (Test-Path (Join-Path $target $name))) { throw "Updated review UI file is missing: $name" }
    }
} catch {
    Remove-Item $target -Recurse -Force -ErrorAction SilentlyContinue
    Copy-Item $backup $target -Recurse -Force
    throw
}
Write-Host 'Agent Skills Feedback review UI 0.12.1 updated.' -ForegroundColor Green
Write-Host "Backup: $backup"
Write-Host 'MCP, collector, Skill, database, and Hermes configuration were not changed.'
Write-Host 'Refresh the review page; restart only the review UI if it is not already running.'
