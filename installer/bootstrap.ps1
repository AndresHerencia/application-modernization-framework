[CmdletBinding()]
param(
    [string]$Repository = "AndresHerencia/application-modernization-framework",
    [switch]$SkipFrameworkInstall
)

$ErrorActionPreference = "Stop"
$temp = $null

function Assert-GitHubCli {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        throw "GitHub CLI (gh) is required. Install it from https://cli.github.com/ and run 'gh auth login'."
    }
    & gh auth status *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "GitHub CLI is not authenticated. Run 'gh auth login' and retry."
    }
}

function Get-LatestRelease {
    $json = & gh api "repos/$Repository/releases/latest"
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to read the latest release from $Repository."
    }

    $release = ($json -join "`n") | ConvertFrom-Json

    if ($release.draft -or $release.prerelease) {
        throw "The latest GitHub release is not a stable release."
    }

    $assetName = $null
    foreach ($item in $release.assets) {
        if ($item.name -like "application-modernization-framework-*.zip") {
            $assetName = $item.name
            break
        }
    }

    if (-not $assetName) {
        throw "Release $($release.tag_name) has no AMF ZIP asset. Publish the package as a release asset first."
    }

    return @{
        Tag = $release.tag_name
        Asset = $assetName
    }
}

try {
    Assert-GitHubCli
    $release = Get-LatestRelease
    $temp = Join-Path ([IO.Path]::GetTempPath()) ("amf-bootstrap-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $temp -Force | Out-Null

    Write-Host "AMF bootstrap: downloading $($release.Tag)..." -ForegroundColor Cyan
    & gh release download $release.Tag --repo $Repository --pattern $release.Asset --dir $temp
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to download release asset $($release.Asset)."
    }

    $package = Join-Path $temp $release.Asset
    $expanded = Join-Path $temp "package"
    Expand-Archive -LiteralPath $package -DestinationPath $expanded -Force

    $cliSource = Join-Path $expanded "installer\cli"
    $installerSource = Join-Path $expanded "installer"
    if (-not (Test-Path (Join-Path $cliSource "amf.ps1")) -or
        -not (Test-Path (Join-Path $installerSource "install.ps1"))) {
        throw "The release package is incomplete: expected installer/cli/amf.ps1 and installer/install.ps1."
    }

    $amfHome = Join-Path $HOME ".amf"
    $bin = Join-Path $amfHome "bin"
    New-Item -ItemType Directory -Path $bin -Force | Out-Null

    Copy-Item (Join-Path $cliSource "amf.ps1") (Join-Path $bin "amf.ps1") -Force
    Copy-Item (Join-Path $cliSource "amf.cmd") (Join-Path $bin "amf.cmd") -Force

    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $pathEntries = @($userPath -split ";" | Where-Object { $_ })
    if ($pathEntries -notcontains $bin) {
        $newPath = (@($pathEntries) + $bin) -join ";"
        [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
        $env:Path = "$bin;$env:Path"
    }

    if (-not $SkipFrameworkInstall) {
        Write-Host "Installing AMF framework..." -ForegroundColor Cyan
        & (Join-Path $installerSource "install.ps1") -PackagePath $package
        if ($LASTEXITCODE -ne 0) {
            throw "AMF framework installation failed."
        }
    }

    Write-Host ""
    Write-Host "AMF CLI bootstrap completed." -ForegroundColor Green
    Write-Host "Open a new terminal, then run: amf version"
    Write-Host "Repository: $Repository"
}
catch {
    Write-Host "AMF bootstrap failed:" -ForegroundColor Red
    Write-Host $_.ToString() -ForegroundColor Red
    exit 1
}
finally {
    if ($temp -and (Test-Path $temp)) {
        Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
