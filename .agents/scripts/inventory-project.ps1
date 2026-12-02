[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,

    [string]$OutputPath,

    [string]$ApplicationId,

    [string]$ApplicationName
)

$ErrorActionPreference = "Stop"

function Get-RelativePath {
    param([string]$BasePath, [string]$FullPath)

    $base = $BasePath.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    if ($FullPath.StartsWith($base, [StringComparison]::OrdinalIgnoreCase)) {
        return $FullPath.Substring($base.Length).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar).Replace("\", "/")
    }
    return $FullPath.Replace("\", "/")
}

function Get-XmlLocalText {
    param(
        [xml]$Xml,
        [string]$LocalName
    )

    $node = $Xml.SelectSingleNode("//*[local-name()='$LocalName']")
    if ($null -ne $node -and -not [string]::IsNullOrWhiteSpace($node.InnerText)) {
        return $node.InnerText.Trim()
    }
    return $null
}

function Add-Evidence {
    param(
        [string]$Source,
        [string]$Description,
        [string]$Location
    )

    $id = "E-{0:D4}" -f ($script:evidence.Count + 1)
    $script:evidence += [PSCustomObject]@{
        id          = $id
        source      = $Source
        location    = $Location
        description = $Description
    }
    return $id
}

function Add-Technology {
    param(
        [string]$Name,
        [string]$Category,
        [string]$Version,
        [string]$EvidenceId,
        [string]$Observation
    )

    $script:technologies += [PSCustomObject]@{
        name            = $Name
        category        = $Category
        detectedVersion = $Version
        confidence      = "high"
        evidence        = @($EvidenceId)
        observations    = @($Observation | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    }
}

# Resolve and validate repository path.
if (-not (Test-Path -LiteralPath $ProjectPath -PathType Container)) {
    throw "Project directory does not exist: $ProjectPath"
}
$ProjectPath = (Resolve-Path -LiteralPath $ProjectPath).Path

# Keep inventory read-only. Exclude generated/vendor directories from discovery.
$excludedDirectoryPattern = '[\\/](\.git|\.svn|\.hg|target|build|out|node_modules|\.gradle|\.idea|\.vscode|vendor|bin|obj)[\\/]'
$allFiles = @(Get-ChildItem -LiteralPath $ProjectPath -Recurse -File -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch $excludedDirectoryPattern })

$relevantNames = @(
    "pom.xml", "build.gradle", "build.gradle.kts",
    "settings.gradle", "settings.gradle.kts",
    "gradle.properties", "gradle-wrapper.properties",
    "weblogic.xml", "weblogic-application.xml",
    "application.xml", "web.xml", "MANIFEST.MF",
    "persistence.xml", "beans.xml"
)

$relevantFiles = @($allFiles | Where-Object {
    $_.Name -in $relevantNames -or
    $_.Extension -in @(".properties", ".yml", ".yaml")