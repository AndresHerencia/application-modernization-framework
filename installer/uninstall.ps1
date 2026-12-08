[CmdletBinding()]
param([string]$InstallRoot = $HOME, [switch]$Force)
$ErrorActionPreference = "Stop"
$registryPath = Join-Path (Join-Path $InstallRoot ".amf") "manifest.json"
if (!(Test-Path -LiteralPath $registryPath)) { throw "AMF registry not found: $registryPath" }
$registry = Get-Content -LiteralPath $registryPath -Raw | ConvertFrom-Json
if (!$Force) {
    $answer = Read-Host "Uninstall AMF $($registry.installed_version)? (Y/N)"
    if ($answer -notmatch '^(Y|y)$') { Write-Host "Cancelled."; return }
}
foreach ($file in $registry.files) {
    if (!(Test-Path -LiteralPath $file.destination)) { continue }
    $actual = (Get-FileHash -LiteralPath $file.destination -Algorithm SHA256).Hash
    if ($actual -eq $file.sha256) {
        Remove-Item -LiteralPath $file.destination -Force
        Write-Host "[REMOVED] $($file.destination)"
    } else {
        Write-Host "[PRESERVED] Modified file: $($file.destination)"
    }
}
$instructions = $registry.instructions
if ($instructions -and (Test-Path -LiteralPath $instructions.destination)) {
    $content = Get-Content -LiteralPath $instructions.destination -Raw
    $begin = "<!-- AMF:BEGIN -->"
    $end = "<!-- AMF:END -->"
    $pattern = "(?s)\s*$begin.*?$end\s*"
    if ($content -match $pattern) {
        $block = $matches[0].Trim()
        $tempBlock = Join-Path $env:TEMP ("amf-block-" + $PID + ".tmp")
        Set-Content -LiteralPath $tempBlock -Value $block -Encoding UTF8
        $actualBlockHash = (Get-FileHash -LiteralPath $tempBlock -Algorithm SHA256).Hash
        Remove-Item -LiteralPath $tempBlock -Force
        if ($actualBlockHash -eq $instructions.sha256) {
            $clean = $content -replace $pattern, "`r`n"
            Set-Content -LiteralPath $instructions.destination -Value $clean -Encoding UTF8
            Write-Host "[REMOVED] AMF instruction block"
        } else { Write-Host "[PRESERVED] AMF instruction block was modified." }
    }
}
Remove-Item -LiteralPath $registryPath -Force
Write-Host "AMF uninstallation completed. Backups, if any, remain under .amf."
