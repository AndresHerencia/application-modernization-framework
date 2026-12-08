[CmdletBinding()]
param(
    [string]$PackagePath,
    [string]$InstallRoot = $HOME
)

$ErrorActionPreference = "Stop"
$registryPath = Join-Path $InstallRoot ".amf\manifest.json"
$installScript = Join-Path $PSScriptRoot "install.ps1"

if (!(Test-Path -LiteralPath $registryPath)) {
    throw "AMF is not installed under $InstallRoot. Run install.ps1 first."
}
if (!(Test-Path -LiteralPath $installScript)) {
    throw "install.ps1 not found: $installScript"
}

if ($PackagePath) {
    & $installScript -PackagePath $PackagePath -InstallRoot $InstallRoot -UpdateExisting
} else {
    & $installScript -InstallRoot $InstallRoot -UpdateExisting
}
