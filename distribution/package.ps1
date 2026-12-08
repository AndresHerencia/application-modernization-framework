[CmdletBinding()]
param()
$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$version = (Get-Content -LiteralPath (Join-Path $repoRoot "VERSION") -Raw).Trim()
$artifactDir = Join-Path $PSScriptRoot "artifacts"
New-Item -ItemType Directory -Path $artifactDir -Force | Out-Null
$stage = Join-Path $env:TEMP ("amf-package-" + $PID)
if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
New-Item -ItemType Directory -Path $stage -Force | Out-Null
try {
    foreach ($folder in @(".agents",".copilot",".github","installer")) {
        $source = Join-Path $repoRoot $folder
        if (!(Test-Path -LiteralPath $source)) { throw "Required folder missing: $folder" }
        Copy-Item -LiteralPath $source -Destination (Join-Path $stage $folder) -Recurse
    }
    Copy-Item -LiteralPath (Join-Path $repoRoot "VERSION") -Destination (Join-Path $stage "VERSION")
    $zip = Join-Path $artifactDir "application-modernization-framework-v$version.zip"
    if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }
    Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $zip -CompressionLevel Optimal
    Write-Host "AMF package generated: $zip"
}
finally {
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue }
}
