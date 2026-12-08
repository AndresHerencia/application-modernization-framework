[CmdletBinding()]
param(
    [string]$InstallRoot = $HOME,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$amfDir = Join-Path $InstallRoot ".amf"
$registryPath = Join-Path $amfDir "manifest.json"
if (!(Test-Path -LiteralPath $registryPath)) { throw "AMF registry not found: $registryPath" }

$registry = Get-Content -LiteralPath $registryPath -Raw | ConvertFrom-Json
if (!$Force) {
    $answer = Read-Host "Uninstall AMF $($registry.installed_version) from $InstallRoot? (Y/N)"
    if ($answer -notmatch '^(Y|y)$') { Write-Host "Cancelled."; return }
}

foreach ($file in $registry.files) {
    if (!(Test-Path -LiteralPath $file.destination)) { continue }
    $hash = (Get-FileHash -LiteralPath $file.destination -Algorithm SHA256).Hash
    if ($hash -eq $file.sha256) {
        Remove-Item -LiteralPath $file.destination -Force
        Write-Host "[REMOVED] $($file.destination)"
    } else {
        Write-Host "[PRESERVED] Modified file: $($file.destination)"
    }
}

$instructions = $registry.instructions
if ($instructions -and (Test-Path -LiteralPath $instructions.destination)) {
    $content = Get-Content -LiteralPath $instructions.destination -Raw
    $match = [regex]::Match($content, '(?s)<!-- AMF:BEGIN -->.*?<!-- AMF:END -->')
    if ($match.Success) {
        $temp = Join-Path $env:TEMP ("amf-uninstall-" + [guid]::NewGuid().ToString("N") + ".txt")
        Set-Content -LiteralPath $temp -Value $match.Value -Encoding UTF8 -NoNewline
        try { $blockHash = (Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash }
        finally { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }

        if ($blockHash -eq $instructions.sha256) {
            $clean = [regex]::Replace($content, '(?s)\s*<!-- AMF:BEGIN -->.*?<!-- AMF:END -->\s*', "`r`n")
            Set-Content -LiteralPath $instructions.destination -Value $clean -Encoding UTF8
            Write-Host "[REMOVED] AMF instruction block"
        } else {
            Write-Host "[PRESERVED] AMF instruction block was modified."
        }
    }
}

Remove-Item -LiteralPath $registryPath -Force
Write-Host "AMF uninstallation completed."
Write-Host "Backups, if any, remain in $amfDir\backups."
