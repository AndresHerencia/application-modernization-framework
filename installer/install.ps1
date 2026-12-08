[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$PackagePath,
    [string]$InstallRoot = $HOME
)
$ErrorActionPreference = "Stop"

if (!(Test-Path -LiteralPath $PackagePath)) { throw "Package not found: $PackagePath" }
$work = Join-Path $env:TEMP ("amf-install-" + $PID)
if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
New-Item -ItemType Directory -Path $work -Force | Out-Null
try {
    Expand-Archive -LiteralPath $PackagePath -DestinationPath $work -Force
    $versionFile = Join-Path $work "VERSION"
    if (!(Test-Path -LiteralPath $versionFile)) { throw "Invalid package: VERSION is missing." }
    $version = (Get-Content -LiteralPath $versionFile -Raw).Trim()
    $registryDir = Join-Path $InstallRoot ".amf"
    $registryPath = Join-Path $registryDir "manifest.json"
    if (Test-Path -LiteralPath $registryPath) {
        throw "AMF is already registered. Use the update workflow instead of reinstalling."
    }

    $installed = @()
    $targets = @(
        @{ Source = ".copilot\agents"; Destination = ".copilot\agents"; Pattern = "*.agent.md" },
        @{ Source = ".copilot\context"; Destination = ".copilot\context"; Pattern = "*.md" }
    )
    foreach ($target in $targets) {
        $sourceDir = Join-Path $work $target.Source
        if (!(Test-Path -LiteralPath $sourceDir)) { throw "Package folder missing: $($target.Source)" }
        $destinationDir = Join-Path $InstallRoot $target.Destination
        New-Item -ItemType Directory -Path $destinationDir -Force | Out-Null
        foreach ($sourceFile in Get-ChildItem -LiteralPath $sourceDir -File -Filter $target.Pattern) {
            $destination = Join-Path $destinationDir $sourceFile.Name
            if (Test-Path -LiteralPath $destination) { throw "Install conflict: $destination already exists." }
            Copy-Item -LiteralPath $sourceFile.FullName -Destination $destination
            $hash = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash
            $installed += @{ destination = $destination; sha256 = $hash }
        }
    }

    $skillsSource = Join-Path $work ".agents\skills"
    if (!(Test-Path -LiteralPath $skillsSource)) { throw "Package folder missing: .agents\skills" }
    $skillsDestination = Join-Path $InstallRoot ".agents\skills"
    New-Item -ItemType Directory -Path $skillsDestination -Force | Out-Null
    foreach ($skill in Get-ChildItem -LiteralPath $skillsSource -Directory) {
        $destinationDir = Join-Path $skillsDestination $skill.Name
        if (Test-Path -LiteralPath $destinationDir) { throw "Install conflict: $destinationDir already exists." }
        Copy-Item -LiteralPath $skill.FullName -Destination $destinationDir -Recurse
        foreach ($installedFile in Get-ChildItem -LiteralPath $destinationDir -File -Recurse) {
            $hash = (Get-FileHash -LiteralPath $installedFile.FullName -Algorithm SHA256).Hash
            $installed += @{ destination = $installedFile.FullName; sha256 = $hash }
        }
    }

    $sourceInstructions = Join-Path $work ".github\copilot-instructions.md"
    if (!(Test-Path -LiteralPath $sourceInstructions)) { throw "Package instructions missing." }
    $instructionsDestination = Join-Path $InstallRoot ".copilot\copilot-instructions.md"
    $instructionsDir = Split-Path -Parent $instructionsDestination
    New-Item -ItemType Directory -Path $instructionsDir -Force | Out-Null
    $sourceContent = Get-Content -LiteralPath $sourceInstructions -Raw
    $begin = "<!-- AMF:BEGIN -->"
    $end = "<!-- AMF:END -->"
    $block = "$begin`r`n$sourceContent`r`n$end"
    if (Test-Path -LiteralPath $instructionsDestination) {
        $existing = Get-Content -LiteralPath $instructionsDestination -Raw
        if ($existing -like "*$begin*" -or $existing -like "*$end*") {
            throw "AMF instruction markers already exist. Resolve the existing block before installing."
        }
        $newContent = $existing.TrimEnd() + "`r`n`r`n" + $block + "`r`n"
    } else {
        $newContent = $block + "`r`n"
    }
    Set-Content -LiteralPath $instructionsDestination -Value $newContent -Encoding UTF8
    $blockFile = Join-Path $work "amf-instructions-block.tmp"
    Set-Content -LiteralPath $blockFile -Value $block -Encoding UTF8
    $blockHash = (Get-FileHash -LiteralPath $blockFile -Algorithm SHA256).Hash

    # Install local management scripts and the command shim.
    $bin = Join-Path $registryDir "bin"
    New-Item -ItemType Directory -Path $bin -Force | Out-Null
    Copy-Item (Join-Path $work "installer\cli\amf.ps1") (Join-Path $bin "amf.ps1") -Force
    Copy-Item (Join-Path $work "installer\cli\amf.cmd") (Join-Path $bin "amf.cmd") -Force
    Copy-Item (Join-Path $work "installer\validate.ps1") (Join-Path $bin "validate.ps1") -Force
    Copy-Item (Join-Path $work "installer\uninstall.ps1") (Join-Path $bin "uninstall.ps1") -Force

    $registry = @{
        installed_version = $version
        files = $installed
        instructions = @{ destination = $instructionsDestination; sha256 = $blockHash }
    }
    New-Item -ItemType Directory -Path $registryDir -Force | Out-Null
    $registry | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $registryPath -Encoding UTF8

    # Append to the existing user PATH without overwriting it or using .NET Environment APIs.
    $userPath = ""
    $regOutput = & reg.exe query "HKCU\Environment" /v Path 2>$null
    foreach ($line in $regOutput) {
        if ($line -match '^\s*Path\s+REG_(?:EXPAND_SZ|SZ)\s+(.*)$') {
            $userPath = $matches[1]
        }
    }
    if ($userPath -notlike "*$bin*") {
        if ($userPath) { $newUserPath = "$userPath;$bin" } else { $newUserPath = $bin }
        & reg.exe add "HKCU\Environment" /v Path /t REG_EXPAND_SZ /d $newUserPath /f | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Warning "Could not add AMF to user PATH. Add this directory manually: $bin" }
    }
    Write-Host "AMF $version installed. Registered framework files: $($installed.Count)"
}
finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
