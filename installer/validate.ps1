[CmdletBinding()]
param([string]$InstallRoot = $HOME)

$ErrorActionPreference = "Stop"
$registryPath = Join-Path $InstallRoot ".amf\manifest.json"
if (!(Test-Path -LiteralPath $registryPath)) { throw "AMF registry not found: $registryPath" }

$registry = Get-Content -LiteralPath $registryPath -Raw | ConvertFrom-Json
$errors = 0
Write-Host "AMF version: $($registry.installed_version)"
Write-Host "Install root: $InstallRoot"

foreach ($file in $registry.files) {
    if (!(Test-Path -LiteralPath $file.destination)) {
        Write-Host "[MISSING] $($file.destination)"
        $errors++
        continue
    }
    $hash = (Get-FileHash -LiteralPath $file.destination -Algorithm SHA256).Hash
    if ($hash -ne $file.sha256) {
        Write-Host "[MODIFIED] $($file.destination)"
        $errors++
    } else {
        Write-Host "[OK] $($file.destination)"
    }
}

$instructions = $registry.instructions
if ($instructions) {
    if (!(Test-Path -LiteralPath $instructions.destination)) {
        Write-Host "[MISSING] Copilot instructions"
        $errors++
    } else {
        $content = Get-Content -LiteralPath $instructions.destination -Raw
        $match = [regex]::Match($content, '(?s)<!-- AMF:BEGIN -->.*?<!-- AMF:END -->')
        if (!$match.Success) {
            Write-Host "[MISSING] AMF instruction block"
            $errors++
        } else {
            $temp = Join-Path $env:TEMP ("amf-validate-" + [guid]::NewGuid().ToString("N") + ".txt")
            Set-Content -LiteralPath $temp -Value $match.Value -Encoding UTF8 -NoNewline
            try { $hash = (Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash }
            finally { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
            if ($hash -ne $instructions.sha256) {
                Write-Host "[MODIFIED] AMF instruction block"
                $errors++
            } else {
                Write-Host "[OK] AMF instruction block"
            }
        }
    }
}

if ($errors) { Write-Host "Validation failed: $errors issue(s)."; exit 1 }
Write-Host "AMF validation successful."
