[CmdletBinding()]
param([string]$InstallRoot = $HOME)
$ErrorActionPreference = "Stop"
$registryPath = Join-Path (Join-Path $InstallRoot ".amf") "manifest.json"
if (!(Test-Path -LiteralPath $registryPath)) { throw "AMF registry not found." }
$registry = Get-Content -LiteralPath $registryPath -Raw | ConvertFrom-Json
$failed = 0
foreach ($file in $registry.files) {
    if (!(Test-Path -LiteralPath $file.destination)) {
        Write-Host "[MISSING] $($file.destination)"
        $failed++
        continue
    }
    $actual = (Get-FileHash -LiteralPath $file.destination -Algorithm SHA256).Hash
    if ($actual -eq $file.sha256) { Write-Host "[OK] $($file.destination)" }
    else { Write-Host "[MODIFIED] $($file.destination)"; $failed++ }
}
if ($registry.instructions -and (Test-Path -LiteralPath $registry.instructions.destination)) {
    Write-Host "[OK] AMF instruction file exists"
} else {
    Write-Host "[MISSING] AMF instruction file"
    $failed++
}
if ($failed -gt 0) { throw "AMF validation failed: $failed issue(s)." }
Write-Host "AMF validation successful. Version: $($registry.installed_version)"
