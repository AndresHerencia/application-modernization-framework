[CmdletBinding()]
param(
    [Parameter(Position=0)]
    [ValidateSet("install","update","validate","version","uninstall","help")]
    [string]$Command = "help",
    [string]$Repository = "AndresHerencia/application-modernization-framework"
)

$ErrorActionPreference = "Stop"
$AmfHome = Join-Path $HOME ".amf"
$Bin = Join-Path $AmfHome "bin"
$Registry = Join-Path $AmfHome "manifest.json"

function Assert-Gh {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        throw "GitHub CLI is required. Install from https://cli.github.com/."
    }
    & gh auth status *> $null
    if ($LASTEXITCODE -ne 0) { throw "Not authenticated. Run 'gh auth login'." }
}

function Get-ReleasePackage {
    Assert-Gh
    $json = & gh api "repos/$Repository/releases/latest"
    if ($LASTEXITCODE -ne 0) { throw "Cannot query latest stable AMF release." }
    $release = ($json -join "`n") | ConvertFrom-Json
    $asset = @($release.assets | Where-Object {
        $_.name -like "application-modernization-framework-*.zip"
    } | Select-Object -First 1)
    if (-not $asset) { throw "Release $($release.tag_name) has no AMF ZIP asset." }

    $temp = Join-Path ([IO.Path]::GetTempPath()) ("amf-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $temp -Force | Out-Null
    & gh release download $release.tag_name --repo $Repository --pattern $asset[0].name --dir $temp
    if ($LASTEXITCODE -ne 0) {
        Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue
        throw "Failed to download $($asset[0].name)."
    }
    return [pscustomobject]@{
        Tag = $release.tag_name
        Version = ([string]$release.tag_name -replace '^v','')
        Package = Join-Path $temp $asset[0].name
        Temp = $temp
    }
}

function Get-InstalledVersion {
    if (-not (Test-Path $Registry)) { return $null }
    try {
        $m = Get-Content $Registry -Raw | ConvertFrom-Json
        return [string]$m.version
    } catch { return $null }
}

try {
    switch ($Command) {
        "help" {
            Write-Host "AMF commands:"
            Write-Host "  amf install    Install latest stable AMF"
            Write-Host "  amf update     Update AMF to latest stable release"
            Write-Host "  amf validate   Validate installed AMF files"
            Write-Host "  amf version    Show installed AMF version"
            Write-Host "  amf uninstall Remove AMF-managed files"
            break
        }
        "version" {
            $v = Get-InstalledVersion
            if ($v) { Write-Host "AMF $v" } else { Write-Host "AMF is not installed." }
            break
        }
        "validate" {
            if (-not (Test-Path $Registry)) { throw "AMF is not installed. Run 'amf install'." }
            $r = Get-ReleasePackage
            try {
                $expanded = Join-Path $r.Temp "package"
                Expand-Archive -LiteralPath $r.Package -DestinationPath $expanded -Force
                & (Join-Path $expanded "installer\validate.ps1")
                if ($LASTEXITCODE -ne 0) { throw "AMF validation failed." }
            } finally { Remove-Item $r.Temp -Recurse -Force -ErrorAction SilentlyContinue }
            break
        }
        "install" {
            if (Test-Path $Registry) {
                Write-Host "AMF is already installed. Use 'amf update' to upgrade."
                break
            }
            $r = Get-ReleasePackage
            try {
                $expanded = Join-Path $r.Temp "package"
                Expand-Archive -LiteralPath $r.Package -DestinationPath $expanded -Force
                & (Join-Path $expanded "installer\install.ps1") -PackagePath $r.Package
                if ($LASTEXITCODE -ne 0) { throw "AMF installation failed." }
            } finally { Remove-Item $r.Temp -Recurse -Force -ErrorAction SilentlyContinue }
            break
        }
        "update" {
            $current = Get-InstalledVersion
            if (-not $current) { throw "AMF is not installed. Run 'amf install'." }
            $r = Get-ReleasePackage
            try {
                if ([version]$r.Version -le [version]$current) {
                    Write-Host "AMF $current is already current (latest: $($r.Version))."
                    break
                }
                $expanded = Join-Path $r.Temp "package"
                Expand-Archive -LiteralPath $r.Package -DestinationPath $expanded -Force
                & (Join-Path $expanded "installer\update.ps1") -PackagePath $r.Package
                if ($LASTEXITCODE -ne 0) { throw "AMF update failed." }
                $cliSource = Join-Path $expanded "installer\cli"
                Copy-Item (Join-Path $cliSource "amf.ps1") (Join-Path $Bin "amf.ps1") -Force
                Copy-Item (Join-Path $cliSource "amf.cmd") (Join-Path $Bin "amf.cmd") -Force
            } finally { Remove-Item $r.Temp -Recurse -Force -ErrorAction SilentlyContinue }
            break
        }
        "uninstall" {
            if (-not (Test-Path $Registry)) { Write-Host "AMF is not installed."; break }
            $r = Get-ReleasePackage
            try {
                $expanded = Join-Path $r.Temp "package"
                Expand-Archive -LiteralPath $r.Package -DestinationPath $expanded -Force
                & (Join-Path $expanded "installer\uninstall.ps1")
                if ($LASTEXITCODE -ne 0) { throw "AMF uninstall failed." }
            } finally { Remove-Item $r.Temp -Recurse -Force -ErrorAction SilentlyContinue }
            break
        }
    }
}
catch {
    Write-Error $_
    exit 1
}
