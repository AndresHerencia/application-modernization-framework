[CmdletBinding()]
param(
    [Parameter(Position=0)][ValidateSet("version","validate","uninstall","help")][string]$Command = "help"
)
$ErrorActionPreference = "Stop"
$amfRoot = Join-Path $HOME ".amf"
$registryPath = Join-Path $amfRoot "manifest.json"
switch ($Command) {
    "version" {
        if (!(Test-Path -LiteralPath $registryPath)) { Write-Host "AMF is not installed."; exit 1 }
        $registry = Get-Content -LiteralPath $registryPath -Raw | ConvertFrom-Json
        Write-Host "AMF $($registry.installed_version)"
    }
    "validate" {
        & (Join-Path $amfRoot "bin\validate.ps1")
    }
    "uninstall" {
        & (Join-Path $amfRoot "bin\uninstall.ps1")
    }
    default {
        Write-Host "AMF commands: version, validate, uninstall"
    }
}
