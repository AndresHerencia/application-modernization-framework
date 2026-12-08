[CmdletBinding()]
param(
    [string]$PackagePath,
    [string]$InstallRoot = $HOME,
    [switch]$UpdateExisting
)

$ErrorActionPreference = "Stop"
$Repo = "AndresHerencia/application-modernization-framework"
$AmfDir = Join-Path $InstallRoot ".amf"
$RegistryPath = Join-Path $AmfDir "manifest.json"
$BackupDir = Join-Path $AmfDir "backups"
$WorkDir = Join-Path $env:TEMP ("amf-install-" + [guid]::NewGuid().ToString("N"))
$ExtractDir = Join-Path $WorkDir "package"

function Get-TextHash([string]$Text) {
    $temp = Join-Path $env:TEMP ("amf-hash-" + [guid]::NewGuid().ToString("N") + ".txt")
    Set-Content -LiteralPath $temp -Value $Text -Encoding UTF8 -NoNewline
    try { return (Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash }
    finally { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
}

function Get-FileHashValue([string]$Path) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

$Registry = $null
if (Test-Path -LiteralPath $RegistryPath) {
    $Registry = Get-Content -LiteralPath $RegistryPath -Raw | ConvertFrom-Json
}

if ($Registry -and !$UpdateExisting) {
    $answer = Read-Host "AMF $($Registry.installed_version) is already installed. Update it? (Y/N)"
    if ($answer -notmatch '^(Y|y)$') { Write-Host "Cancelled."; return }
    $UpdateExisting = $true
}

try {
    if (!$PackagePath) {
        if (!(Get-Command gh -ErrorAction SilentlyContinue)) { throw "GitHub CLI (gh) is required." }
        gh auth status
        if ($LASTEXITCODE -ne 0) { throw "GitHub CLI is not authenticated. Run gh auth login." }

        $releaseJson = gh api "repos/$Repo/releases/latest"
        if ($LASTEXITCODE -ne 0) { throw "Unable to retrieve latest stable release." }
        $release = $releaseJson | ConvertFrom-Json
        if (!$release.tag_name) { throw "Latest stable release tag was not returned." }

        $version = $release.tag_name -replace '^v', ''
        $assetName = "application-modernization-framework-v$version.zip"
        New-Item -ItemType Directory -Path $WorkDir -Force | Out-Null
        gh release download $release.tag_name --repo $Repo --pattern $assetName --dir $WorkDir
        if ($LASTEXITCODE -ne 0) { throw "Unable to download $assetName." }
        $PackagePath = Join-Path $WorkDir $assetName
    }

    if (!(Test-Path -LiteralPath $PackagePath)) { throw "Package not found: $PackagePath" }
    New-Item -ItemType Directory -Path $ExtractDir -Force | Out-Null
    Expand-Archive -LiteralPath $PackagePath -DestinationPath $ExtractDir -Force

    $versionFile = Join-Path $ExtractDir "VERSION"
    if (!(Test-Path -LiteralPath $versionFile)) { throw "Invalid package: VERSION is missing." }
    $Version = (Get-Content -LiteralPath $versionFile -Raw).Trim()
    if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "Invalid package version: $Version" }

    if ($Registry -and $Registry.installed_version -eq $Version) {
        Write-Host "AMF $Version is already installed."
        return
    }
    if ($Registry -and !$UpdateExisting) { throw "Existing AMF installation detected. Use update.ps1." }

    $targets = @(
        @{ Source = ".copilot\agents"; Destination = ".copilot\agents"; Type = "agent" },
        @{ Source = ".copilot\context"; Destination = ".copilot\context"; Type = "context" },
        @{ Source = ".agents\skills"; Destination = ".agents\skills"; Type = "skill" }
    )

    $planned = @()
    foreach ($target in $targets) {
        $sourceDir = Join-Path $ExtractDir $target.Source
        if (!(Test-Path -LiteralPath $sourceDir)) { throw "Package directory missing: $($target.Source)" }

        $sourceFiles = Get-ChildItem -LiteralPath $sourceDir -File -Recurse
        foreach ($sourceFile in $sourceFiles) {
            if ($target.Type -eq "agent" -and $sourceFile.Name -notlike "*.agent.md") { continue }
            if ($target.Type -eq "context" -and $sourceFile.Extension -ne ".md") { continue }
            if ($target.Type -eq "skill" -and $sourceFile.Name -ne "SKILL.md") { continue }

            # Build the relative path from normalized absolute paths.
            # This avoids retaining the final character of the source directory
            # (for example, "s\\..." or "t\\...") on Windows PowerShell.
            $sourceDirPrefix = [System.IO.Path]::GetFullPath($sourceDir).TrimEnd('\') + '\'
            $sourceFileFull = [System.IO.Path]::GetFullPath($sourceFile.FullName)
            if (!$sourceFileFull.StartsWith($sourceDirPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                throw "Source file is outside its expected package directory: $sourceFileFull"
            }
            $relative = $sourceFileFull.Substring($sourceDirPrefix.Length)
            $destination = Join-Path (Join-Path $InstallRoot $target.Destination) $relative
            $previous = $null
            if ($Registry) {
                $previous = $Registry.files | Where-Object { $_.destination -eq $destination } | Select-Object -First 1
            }

            if (Test-Path -LiteralPath $destination) {
                if (!$previous) { throw "Conflict: file exists but is not managed by AMF: $destination" }
                if ((Get-FileHashValue $destination) -ne $previous.sha256) {
                    throw "Conflict: AMF file was manually modified: $destination"
                }
            }

            $planned += [PSCustomObject]@{
                source = $sourceFile.FullName
                destination = $destination
                source_relative = $sourceFile.FullName.Substring($ExtractDir.Length).TrimStart('\','/')
                type = $target.Type
            }
        }
    }

    $instructionsSource = Join-Path $ExtractDir ".github\copilot-instructions.md"
    if (!(Test-Path -LiteralPath $instructionsSource)) { throw "Copilot instructions missing from package." }
    $instructionsDestination = Join-Path $InstallRoot ".copilot\copilot-instructions.md"
    $start = "<!-- AMF:BEGIN -->"
    $end = "<!-- AMF:END -->"
    $body = (Get-Content -LiteralPath $instructionsSource -Raw).Trim()
    $block = "$start`r`n$body`r`n$end"
    $existing = ""
    if (Test-Path -LiteralPath $instructionsDestination) { $existing = Get-Content -LiteralPath $instructionsDestination -Raw }

    $hasStart = $existing.Contains($start)
    $hasEnd = $existing.Contains($end)
    if ($hasStart -ne $hasEnd) { throw "Incomplete AMF instruction markers; manual repair required." }

    if ($hasStart) {
        if (!$Registry -or !$Registry.instructions) { throw "Unregistered AMF instruction block already exists; manual review required." }
        $match = [regex]::Match($existing, '(?s)<!-- AMF:BEGIN -->.*?<!-- AMF:END -->')
        if (!$match.Success -or (Get-TextHash $match.Value) -ne $Registry.instructions.sha256) {
            throw "AMF instruction block was modified manually; manual review required."
        }
        $newInstructions = [regex]::Replace($existing, '(?s)<!-- AMF:BEGIN -->.*?<!-- AMF:END -->', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block }, 1)
    } else {
        if ($Registry -and $Registry.instructions) { throw "Registered AMF instruction block is missing." }
        $newInstructions = $existing.TrimEnd()
        if ($newInstructions) { $newInstructions += "`r`n`r`n" }
        $newInstructions += $block + "`r`n"
    }

    New-Item -ItemType Directory -Path $AmfDir -Force | Out-Null
    New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null

    $newFiles = @()
    foreach ($item in $planned) {
        $parent = Split-Path -Parent $item.destination
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
        if (Test-Path -LiteralPath $item.destination) {
            $backup = Join-Path $BackupDir ([guid]::NewGuid().ToString("N") + ".bak")
            Copy-Item -LiteralPath $item.destination -Destination $backup
        }
        Copy-Item -LiteralPath $item.source -Destination $item.destination -Force
        $newFiles += [PSCustomObject]@{
            source = $item.source_relative
            destination = $item.destination
            type = $item.type
            sha256 = Get-FileHashValue $item.destination
        }
    }

    New-Item -ItemType Directory -Path (Split-Path -Parent $instructionsDestination) -Force | Out-Null
    if (Test-Path -LiteralPath $instructionsDestination) {
        $backup = Join-Path $BackupDir ([guid]::NewGuid().ToString("N") + ".instructions.bak")
        Copy-Item -LiteralPath $instructionsDestination -Destination $backup
    }
    Set-Content -LiteralPath $instructionsDestination -Value $newInstructions -Encoding UTF8

    $managedMatch = [regex]::Match($newInstructions, '(?s)<!-- AMF:BEGIN -->.*?<!-- AMF:END -->')
    $newRegistry = [PSCustomObject]@{
        framework = "application-modernization-framework"
        installed_version = $Version
        repository = $Repo
        release_tag = "v$Version"
        installed_at = (Get-Date).ToUniversalTime().ToString("o")
        install_root = $InstallRoot
        files = $newFiles
        instructions = [PSCustomObject]@{
            destination = $instructionsDestination
            start_marker = $start
            end_marker = $end
            sha256 = Get-TextHash $managedMatch.Value
        }
    }
    $newRegistry | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $RegistryPath -Encoding UTF8

    Write-Host "AMF $Version installed successfully."
    Write-Host "Registry: $RegistryPath"
    Write-Host "Installed files: $($newFiles.Count)"
}
finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
