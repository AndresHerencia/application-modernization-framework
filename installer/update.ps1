[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$PackagePath, [string]$InstallRoot = $HOME)
$ErrorActionPreference = "Stop"
$registryPath = Join-Path (Join-Path $InstallRoot ".amf") "manifest.json"
if (!(Test-Path -LiteralPath $registryPath)) { throw "AMF is not installed. Use install first." }
$registry = Get-Content -LiteralPath $registryPath -Raw | ConvertFrom-Json
$backupRoot = Join-Path (Join-Path $InstallRoot ".amf") "backups"
New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
foreach ($file in $registry.files) {
    if (Test-Path -LiteralPath $file.destination) {
        $actual = (Get-FileHash -LiteralPath $file.destination -Algorithm SHA256).Hash
        if ($actual -ne $file.sha256) { throw "Modified managed file blocks update: $($file.destination)" }
        $backupName = Split-Path -Leaf $file.destination
        Copy-Item -LiteralPath $file.destination -Destination (Join-Path $backupRoot $backupName) -Force
    }
}
Write-Host "Pre-update checks passed. Reinstalling managed assets..."
& (Join-Path $PSScriptRoot "uninstall.ps1") -InstallRoot $InstallRoot -Force
if ($LASTEXITCODE -ne 0) { throw "Could not remove previous AMF installation." }
& (Join-Path $PSScriptRoot "install.ps1") -PackagePath $PackagePath -InstallRoot $InstallRoot
if ($LASTEXITCODE -ne 0) { throw "AMF update failed. Backups are in $backupRoot." }
