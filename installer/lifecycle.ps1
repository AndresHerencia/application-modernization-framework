[CmdletBinding()]
param(
  [ValidateSet('Install','Update','Validate','Doctor','Uninstall','Version')]
  [string]$Action = 'Install',
  [string]$Package,
  [string]$RootOverride,
  [switch]$SkipPath,
  [switch]$AllowPathInTest,
  [switch]$Force
)


if (-not ('AmfPathUtil' -as [type])) {
  Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class AmfPathUtil {
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
  public static extern uint GetLongPathName(string shortPath, StringBuilder longPath, uint bufferLength);
}
'@
}
function Get-NormalizedPath([string]$Path) {
  $full = [IO.Path]::GetFullPath($Path.Trim().Trim('"'))
  $buffer = New-Object System.Text.StringBuilder 4096
  $length = [AmfPathUtil]::GetLongPathName($full,$buffer,[uint32]$buffer.Capacity)
  if ($length -gt 0 -and $length -lt $buffer.Capacity) { $full = $buffer.ToString() }
  return $full.TrimEnd('\')
}

$ErrorActionPreference = 'Stop'
$Root = if ($RootOverride) { [IO.Path]::GetFullPath($RootOverride) } elseif ($env:AMF_ROOT) { [IO.Path]::GetFullPath($env:AMF_ROOT) } else { $env:USERPROFILE }
if (-not $Root) { throw 'Unable to determine the user profile.' }
$Root = Get-NormalizedPath $Root
$Amf = Join-Path $Root '.amf'
$Bin = Join-Path $Amf 'bin'
$ManifestPath = Join-Path $Amf 'manifest.json'
$VersionPath = Join-Path $Amf 'version.txt'
$FlagPath = Join-Path $Amf 'installed.flag'
$LegacyManifestPath = Join-Path $Amf 'manifest.txt'
$Repo = 'AndresHerencia/application-modernization-framework'
$Base = "https://github.com/$Repo/releases/latest/download"

function Get-Hash([string]$Path) {
  return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToUpperInvariant()
}
function Test-PathInsideRoot([string]$Path) {
  $full = [IO.Path]::GetFullPath($Path)
  $prefix = $Root.TrimEnd('\') + '\'
  return $full.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)
}
function Read-Manifest {
  if (Test-Path -LiteralPath $ManifestPath -PathType Leaf) {
    try {
      $m = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
      if ($m.schema -ne 2 -or $null -eq $m.files -or -not $m.version) { throw 'Unsupported manifest schema.' }
      foreach ($f in $m.files) {
        if (-not $f.path -or -not $f.hash -or $f.hash -notmatch '^[A-Fa-f0-9]{64}
      }
      return $m
    } catch {
      throw "The existing AMF manifest is invalid. Nothing was changed. $($_.Exception.Message)"
    }
  }
  if (Test-Path -LiteralPath $LegacyManifestPath -PathType Leaf) {
    $lines = @(Get-Content -LiteralPath $LegacyManifestPath)
    if ($lines.Count -lt 2 -or $lines[0].Trim() -ne 'AMF-MANIFEST-V1') { throw 'Legacy AMF manifest is malformed.' }
    $files = @()
    foreach ($line in ($lines | Select-Object -Skip 1)) {
      if (-not $line) { continue }
      $parts = $line -split '\|', 2
      if ($parts.Count -ne 2 -or $parts[1] -notmatch '^[A-Fa-f0-9]{64}
    }
    if (-not $files.Count) { throw 'Legacy AMF manifest has no managed files.' }
    $v = '0.0.0'
    if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { $v = (Get-Content -LiteralPath $VersionPath -Raw).Trim() }
    return [pscustomobject]@{ schema=1; version=$v; files=$files; legacy=$true }
  }
  return $null
}
function Get-PackageFiles([string]$Source) {
  $items = @()
  $roots = @(
    @{ From=(Join-Path $Source '.copilot\agents'); To=(Join-Path $Root '.copilot\agents') },
    @{ From=(Join-Path $Source '.copilot\context'); To=(Join-Path $Root '.copilot\context') },
    @{ From=(Join-Path $Source '.agents\skills'); To=(Join-Path $Root '.agents\skills') },
    @{ From=(Join-Path $Source '.github\copilot-instructions.md'); To=(Join-Path $Root '.copilot\copilot-instructions.md') }
  )
  foreach ($r in $roots) {
    if (-not (Test-Path -LiteralPath $r.From)) { throw "Package entry missing: $($r.From)" }
    if ((Get-Item -LiteralPath $r.From).PSIsContainer) {
      Get-ChildItem -LiteralPath $r.From -File -Recurse | ForEach-Object {
        $relative = $_.FullName.Substring($r.From.TrimEnd('\').Length).TrimStart('\')
        $items += [pscustomobject]@{ source=$_.FullName; target=(Join-Path $r.To $relative); hash=(Get-Hash $_.FullName) }
      }
    } else {
      $items += [pscustomobject]@{ source=$r.From; target=$r.To; hash=(Get-Hash $r.From) }
    }
  }
  $management = @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')
  foreach ($name in $management) {
    $src = if ($name -eq 'amf.cmd') { Join-Path $Source 'installer\cli\amf.cmd' } else { Join-Path $Source "installer\$name" }
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Management file missing: $src" }
    $items += [pscustomobject]@{ source=$src; target=(Join-Path $Bin $name); hash=(Get-Hash $src) }
  }
  if (-not $items.Count) { throw 'Package contains no managed files.' }
  return $items
}
function Set-UserPath([bool]$Add) {
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) {
    Write-Host '[PATH] Skipped (isolated profile mode).'
    return
  }
  $current = [Environment]::GetEnvironmentVariable('Path','User')
  $parts = @()
  if ($current) { $parts = @($current -split ';' | Where-Object { $_.Trim() }) }
  $normalized = Get-NormalizedPath $Bin
  $found = @($parts | Where-Object {
    try { (Get-NormalizedPath $_) -ieq $normalized } catch { $false }
  }).Count -gt 0
  if ($Add -and -not $found) {
    $parts += $Bin
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI registered in user PATH. Open a new terminal to use it.'
  } elseif (-not $Add -and $found) {
    $parts = @($parts | Where-Object {
      try { (Get-NormalizedPath $_) -ine $normalized } catch { $true }
    })
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI entry removed from user PATH.'
  } elseif ($Add) { Write-Host '[PATH] AMF CLI already registered.' }
}
function Get-VersionNumber([string]$Value) {
  if ($Value -notmatch '^(\d+)\.(\d+)\.(\d+)') { throw "Invalid version value: $Value" }
  return [version]("$($Matches[1]).$($Matches[2]).$($Matches[3])")
}
function Invoke-Install([string]$Source) {
  $versionFile = Join-Path $Source 'VERSION'
  if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf)) { throw 'Package VERSION file is missing.' }
  $newVersion = (Get-Content -LiteralPath $versionFile -Raw).Trim()
  $newVersionNumber = Get-VersionNumber $newVersion
  $old = Read-Manifest
  if (-not $old) {
    foreach ($reserved in @($ManifestPath,$VersionPath,$FlagPath)) {
      if (Test-Path -LiteralPath $reserved) {
        throw "An unrecognized AMF metadata file already exists at '$reserved'. It will not be overwritten."
      }
    }
  }
  if ($old -and (Get-VersionNumber $old.version) -gt $newVersionNumber) {
    throw "Refusing downgrade from $($old.version) to $newVersion."
  }

  $incoming = @(Get-PackageFiles $Source)
  $oldMap = @{}
  if ($old) { foreach ($f in $old.files) { $oldMap[[string]$f.path] = [string]$f.hash } }
  $conflicts = @()
  $changes = @()
  foreach ($f in $incoming) {
    if (Test-Path -LiteralPath $f.target) {
      if ((Test-Path -LiteralPath $f.target -PathType Leaf) -and $oldMap.ContainsKey($f.target)) {
        $currentHash = Get-Hash $f.target
        if ($currentHash -ne $oldMap[$f.target] -and $currentHash -ne $f.hash) { $conflicts += $f.target; continue }
        if ($currentHash -eq $f.hash) { continue }
      } elseif ($old -and $old.schema -eq 1 -and $f.target.StartsWith($Bin,[StringComparison]::OrdinalIgnoreCase) -and (Split-Path $f.target -Leaf) -in @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')) {
        # Known management filenames from the legacy installer may be upgraded during migration.
      } else { $conflicts += $f.target; continue }
    }
    $changes += $f
  }

  $managementConflicts = @($conflicts | Where-Object { $_.StartsWith($Bin + '\',[StringComparison]::OrdinalIgnoreCase) })
  if ($managementConflicts.Count) {
    throw ("AMF management files already exist but are not owned by a recognized AMF installation. Nothing was changed: " + ($managementConflicts -join '; '))
  }
  $newMap = @{}
  foreach ($f in $incoming) {
    if ($conflicts -contains $f.target) {
      if ($oldMap.ContainsKey($f.target)) { $newMap[$f.target] = $oldMap[$f.target] }
    } else { $newMap[$f.target] = $f.hash }
  }
  # Keep ownership records for files from older releases that are no longer shipped.
  if ($old) {
    foreach ($f in $old.files) {
      if (-not $newMap.ContainsKey([string]$f.path)) { $newMap[[string]$f.path] = [string]$f.hash }
    }
  }

  if ($old -and $old.version -eq $newVersion -and $changes.Count -eq 0) {
    Write-Host "AMF $newVersion is already installed. No files needed updating."
    Set-UserPath $true
    return
  }

  $transaction = Join-Path $env:TEMP ("amf-transaction-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $transaction -Force | Out-Null
  $backups = @{}
  $created = @()
  $metadata = @($ManifestPath,$VersionPath,$FlagPath,$LegacyManifestPath)
  foreach ($path in $metadata) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
      Copy-Item -LiteralPath $path -Destination $backup
      $backups[$path] = $backup
    }
  }
  $oldUserPath = [Environment]::GetEnvironmentVariable('Path','User')
  try {
    foreach ($f in $changes) {
      New-Item -ItemType Directory -Path (Split-Path -Parent $f.target) -Force | Out-Null
      if (Test-Path -LiteralPath $f.target -PathType Leaf) {
        if (-not $backups.ContainsKey($f.target)) {
          $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
          Copy-Item -LiteralPath $f.target -Destination $backup
          $backups[$f.target] = $backup
        }
      } else { $created += $f.target }
      Copy-Item -LiteralPath $f.source -Destination $f.target -Force
      if ((Get-Hash $f.target) -ne $f.hash) { throw "Post-copy hash mismatch: $($f.target)" }
    }

    $manifest = [ordered]@{ schema=2; product='Application Modernization Framework'; version=$newVersion; installedAt=(Get-Date).ToString('o'); files=@() }
    foreach ($path in ($newMap.Keys | Sort-Object)) { $manifest.files += [ordered]@{ path=$path; hash=$newMap[$path] } }
    $manifestTemp = Join-Path $transaction 'manifest.json'
    $manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestTemp -Encoding UTF8
    New-Item -ItemType Directory -Path $Amf -Force | Out-Null
    Move-Item -LiteralPath $manifestTemp -Destination $ManifestPath -Force
    Set-Content -LiteralPath $VersionPath -Value $newVersion -Encoding ASCII
    Set-Content -LiteralPath $FlagPath -Value 'AMF installed' -Encoding ASCII
    if (Test-Path -LiteralPath $LegacyManifestPath) { Remove-Item -LiteralPath $LegacyManifestPath -Force }
    Set-UserPath $true
    Write-Host "AMF $newVersion installed successfully."
    if ($conflicts.Count) {
      Write-Host 'Files preserved due to conflicts:'
      $conflicts | ForEach-Object { Write-Host "  [PRESERVED] $_" }
    }
  } catch {
    foreach ($target in $created) { if (Test-Path -LiteralPath $target -PathType Leaf) { Remove-Item -LiteralPath $target -Force } }
    foreach ($target in $backups.Keys) {
      if ($metadata -contains $target) { continue }
      New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
      Copy-Item -LiteralPath $backups[$target] -Destination $target -Force
    }
    foreach ($path in $metadata) {
      if ($backups.ContainsKey($path)) { Copy-Item -LiteralPath $backups[$path] -Destination $path -Force }
      elseif (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path -Force }
    }
    if (-not ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest))) {
      [Environment]::SetEnvironmentVariable('Path',$oldUserPath,'User')
    }
    throw "Installation failed; managed files and installation metadata were rolled back. $($_.Exception.Message)"
  } finally {
    Remove-Item -LiteralPath $transaction -Recurse -Force -ErrorAction SilentlyContinue
  }
}
function Invoke-DownloadUpdate {
  $work = Join-Path $env:TEMP ("amf-update-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work -Force | Out-Null
  try {
    $zip = Join-Path $work 'package.zip'
    $sum = Join-Path $work 'package.zip.sha256'
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip" -OutFile $zip -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip.sha256" -OutFile $sum -UseBasicParsing
    $expected = ((Get-Content -LiteralPath $sum -Raw).Trim() -split '\s+')[0].ToUpperInvariant()
    if ($expected -notmatch '^[A-F0-9]{64}$' -or (Get-Hash $zip) -ne $expected) { throw 'Release ZIP SHA-256 verification failed.' }
    $extract = Join-Path $work 'package'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    $source = Get-ChildItem -LiteralPath $extract -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'VERSION') } | Select-Object -First 1
    if (-not $source) { throw 'Downloaded release has an unexpected package structure.' }
    Invoke-Install $source.FullName
  } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
function Invoke-Validate {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found.' }
  $bad = 0
  foreach ($f in $m.files) {
    if (-not (Test-Path -LiteralPath $f.path -PathType Leaf)) { Write-Host "[MISSING] $($f.path)"; $bad++; continue }
    if ((Get-Hash $f.path) -ne $f.hash) { Write-Host "[MODIFIED] $($f.path)"; $bad++ } else { Write-Host "[OK] $($f.path)" }
  }
  if ($bad) { throw "Validation failed: $bad managed file(s) missing or modified." }
  Write-Host "AMF validation successful: $($m.files.Count) managed files verified. Version $($m.version)."
}
function Invoke-Doctor {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation not found or manifest is invalid.' }
  Write-Host "AMF version: $($m.version)"
  Invoke-Validate
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) { Write-Host '[INFO] PATH check skipped in isolated profile mode.' }
  else {
    $path = [Environment]::GetEnvironmentVariable('Path','User')
    $present = @($path -split ';' | Where-Object { (Get-NormalizedPath $_) -ieq (Get-NormalizedPath $Bin) }).Count -gt 0
    if ($present) { Write-Host '[OK] User PATH contains AMF bin.' } else { Write-Host '[WARNING] User PATH does not contain AMF bin.' }
  }
  foreach ($name in @('amf.cmd','update.cmd','validate.cmd','uninstall.cmd','lifecycle.ps1')) {
    if (Test-Path -LiteralPath (Join-Path $Bin $name)) { Write-Host "[OK] $name" } else { Write-Host "[MISSING] $name" }
  }
}
function Invoke-Uninstall {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found. Nothing was removed.' }
  if (-not $Force) {
    $answer = Read-Host "Uninstall AMF $($m.version) and remove unchanged managed files? (Y/N)"
    if ($answer -notmatch '^(Y|YES)$') { Write-Host 'Uninstall cancelled.'; return }
  }
  foreach ($f in $m.files) {
    if (Test-Path -LiteralPath $f.path -PathType Leaf) {
      if ((Get-Hash $f.path) -eq $f.hash) { Remove-Item -LiteralPath $f.path -Force; Write-Host "[REMOVED] $($f.path)" }
      else { Write-Host "[PRESERVED] Modified file: $($f.path)" }
    }
  }
  Remove-Item -LiteralPath $ManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $LegacyManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $VersionPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $FlagPath -Force -ErrorAction SilentlyContinue
  Set-UserPath $false
  foreach ($d in @(
    (Join-Path $Root '.copilot\agents'),
    (Join-Path $Root '.copilot\context'),
    (Join-Path $Root '.copilot'),
    (Join-Path $Root '.agents\skills'),
    (Join-Path $Root '.agents')
  )) {
    if ((Test-Path -LiteralPath $d -PathType Container) -and -not (Get-ChildItem -LiteralPath $d -Force | Select-Object -First 1)) {
      Remove-Item -LiteralPath $d -Force
    }
  }
  if ((Test-Path -LiteralPath $Bin -PathType Container) -and -not (Get-ChildItem -LiteralPath $Bin -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Bin -Force }
  if ((Test-Path -LiteralPath $Amf -PathType Container) -and -not (Get-ChildItem -LiteralPath $Amf -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Amf -Force }
  Write-Host 'AMF uninstall completed. Modified and unrelated files were preserved.'
}
try {
  switch ($Action) {
    'Install' { if (-not $Package) { throw 'Package directory is required.' }; Invoke-Install $Package }
    'Update' { if (-not (Read-Manifest)) { throw 'AMF is not installed. Run the installer first.' }; Invoke-DownloadUpdate }
    'Validate' { Invoke-Validate }
    'Doctor' { Invoke-Doctor }
    'Uninstall' { Invoke-Uninstall }
    'Version' { if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { Get-Content -LiteralPath $VersionPath } else { throw 'AMF is not installed.' } }
  }
  exit 0
} catch {
  Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
) {
          throw ("Manifest contains an invalid file entry. Path='$($f.path)' Hash='$($f.hash)'.")
        }
        $f.path = Get-NormalizedPath $f.path
        if (-not (Test-PathInsideRoot $f.path)) {
          throw ("Manifest contains an out-of-profile file entry. Path='$($f.path)' Root='$Root'.")
        }
      }
      return $m
    } catch {
      throw "The existing AMF manifest is invalid. Nothing was changed. $($_.Exception.Message)"
    }
  }
  if (Test-Path -LiteralPath $LegacyManifestPath -PathType Leaf) {
    $lines = @(Get-Content -LiteralPath $LegacyManifestPath)
    if ($lines.Count -lt 2 -or $lines[0].Trim() -ne 'AMF-MANIFEST-V1') { throw 'Legacy AMF manifest is malformed.' }
    $files = @()
    foreach ($line in ($lines | Select-Object -Skip 1)) {
      if (-not $line) { continue }
      $parts = $line -split '\|', 2
      if ($parts.Count -ne 2 -or $parts[1] -notmatch '^[A-Fa-f0-9]{64}$' -or -not (Test-PathInsideRoot $parts[0])) {
        throw 'Legacy AMF manifest contains an invalid entry.'
      }
      $files += [pscustomobject]@{ path=$parts[0]; hash=$parts[1].ToUpperInvariant() }
    }
    if (-not $files.Count) { throw 'Legacy AMF manifest has no managed files.' }
    $v = '0.0.0'
    if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { $v = (Get-Content -LiteralPath $VersionPath -Raw).Trim() }
    return [pscustomobject]@{ schema=1; version=$v; files=$files; legacy=$true }
  }
  return $null
}
function Get-PackageFiles([string]$Source) {
  $items = @()
  $roots = @(
    @{ From=(Join-Path $Source '.copilot\agents'); To=(Join-Path $Root '.copilot\agents') },
    @{ From=(Join-Path $Source '.copilot\context'); To=(Join-Path $Root '.copilot\context') },
    @{ From=(Join-Path $Source '.agents\skills'); To=(Join-Path $Root '.agents\skills') },
    @{ From=(Join-Path $Source '.github\copilot-instructions.md'); To=(Join-Path $Root '.copilot\copilot-instructions.md') }
  )
  foreach ($r in $roots) {
    if (-not (Test-Path -LiteralPath $r.From)) { throw "Package entry missing: $($r.From)" }
    if ((Get-Item -LiteralPath $r.From).PSIsContainer) {
      Get-ChildItem -LiteralPath $r.From -File -Recurse | ForEach-Object {
        $relative = $_.FullName.Substring($r.From.TrimEnd('\').Length).TrimStart('\')
        $items += [pscustomobject]@{ source=$_.FullName; target=(Join-Path $r.To $relative); hash=(Get-Hash $_.FullName) }
      }
    } else {
      $items += [pscustomobject]@{ source=$r.From; target=$r.To; hash=(Get-Hash $r.From) }
    }
  }
  $management = @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')
  foreach ($name in $management) {
    $src = if ($name -eq 'amf.cmd') { Join-Path $Source 'installer\cli\amf.cmd' } else { Join-Path $Source "installer\$name" }
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Management file missing: $src" }
    $items += [pscustomobject]@{ source=$src; target=(Join-Path $Bin $name); hash=(Get-Hash $src) }
  }
  if (-not $items.Count) { throw 'Package contains no managed files.' }
  return $items
}
function Set-UserPath([bool]$Add) {
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) {
    Write-Host '[PATH] Skipped (isolated profile mode).'
    return
  }
  $current = [Environment]::GetEnvironmentVariable('Path','User')
  $parts = @()
  if ($current) { $parts = @($current -split ';' | Where-Object { $_.Trim() }) }
  $normalized = Get-NormalizedPath $Bin
  $found = @($parts | Where-Object {
    try { (Get-NormalizedPath $_) -ieq $normalized } catch { $false }
  }).Count -gt 0
  if ($Add -and -not $found) {
    $parts += $Bin
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI registered in user PATH. Open a new terminal to use it.'
  } elseif (-not $Add -and $found) {
    $parts = @($parts | Where-Object {
      try { (Get-NormalizedPath $_) -ine $normalized } catch { $true }
    })
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI entry removed from user PATH.'
  } elseif ($Add) { Write-Host '[PATH] AMF CLI already registered.' }
}
function Get-VersionNumber([string]$Value) {
  if ($Value -notmatch '^(\d+)\.(\d+)\.(\d+)') { throw "Invalid version value: $Value" }
  return [version]("$($Matches[1]).$($Matches[2]).$($Matches[3])")
}
function Invoke-Install([string]$Source) {
  $versionFile = Join-Path $Source 'VERSION'
  if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf)) { throw 'Package VERSION file is missing.' }
  $newVersion = (Get-Content -LiteralPath $versionFile -Raw).Trim()
  $newVersionNumber = Get-VersionNumber $newVersion
  $old = Read-Manifest
  if (-not $old) {
    foreach ($reserved in @($ManifestPath,$VersionPath,$FlagPath)) {
      if (Test-Path -LiteralPath $reserved) {
        throw "An unrecognized AMF metadata file already exists at '$reserved'. It will not be overwritten."
      }
    }
  }
  if ($old -and (Get-VersionNumber $old.version) -gt $newVersionNumber) {
    throw "Refusing downgrade from $($old.version) to $newVersion."
  }

  $incoming = @(Get-PackageFiles $Source)
  $oldMap = @{}
  if ($old) { foreach ($f in $old.files) { $oldMap[[string]$f.path] = [string]$f.hash } }
  $conflicts = @()
  $changes = @()
  foreach ($f in $incoming) {
    if (Test-Path -LiteralPath $f.target) {
      if ((Test-Path -LiteralPath $f.target -PathType Leaf) -and $oldMap.ContainsKey($f.target)) {
        $currentHash = Get-Hash $f.target
        if ($currentHash -ne $oldMap[$f.target] -and $currentHash -ne $f.hash) { $conflicts += $f.target; continue }
        if ($currentHash -eq $f.hash) { continue }
      } elseif ($old -and $old.schema -eq 1 -and $f.target.StartsWith($Bin,[StringComparison]::OrdinalIgnoreCase) -and (Split-Path $f.target -Leaf) -in @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')) {
        # Known management filenames from the legacy installer may be upgraded during migration.
      } else { $conflicts += $f.target; continue }
    }
    $changes += $f
  }

  $managementConflicts = @($conflicts | Where-Object { $_.StartsWith($Bin + '\',[StringComparison]::OrdinalIgnoreCase) })
  if ($managementConflicts.Count) {
    throw ("AMF management files already exist but are not owned by a recognized AMF installation. Nothing was changed: " + ($managementConflicts -join '; '))
  }
  $newMap = @{}
  foreach ($f in $incoming) {
    if ($conflicts -contains $f.target) {
      if ($oldMap.ContainsKey($f.target)) { $newMap[$f.target] = $oldMap[$f.target] }
    } else { $newMap[$f.target] = $f.hash }
  }
  # Keep ownership records for files from older releases that are no longer shipped.
  if ($old) {
    foreach ($f in $old.files) {
      if (-not $newMap.ContainsKey([string]$f.path)) { $newMap[[string]$f.path] = [string]$f.hash }
    }
  }

  if ($old -and $old.version -eq $newVersion -and $changes.Count -eq 0) {
    Write-Host "AMF $newVersion is already installed. No files needed updating."
    Set-UserPath $true
    return
  }

  $transaction = Join-Path $env:TEMP ("amf-transaction-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $transaction -Force | Out-Null
  $backups = @{}
  $created = @()
  $metadata = @($ManifestPath,$VersionPath,$FlagPath,$LegacyManifestPath)
  foreach ($path in $metadata) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
      Copy-Item -LiteralPath $path -Destination $backup
      $backups[$path] = $backup
    }
  }
  $oldUserPath = [Environment]::GetEnvironmentVariable('Path','User')
  try {
    foreach ($f in $changes) {
      New-Item -ItemType Directory -Path (Split-Path -Parent $f.target) -Force | Out-Null
      if (Test-Path -LiteralPath $f.target -PathType Leaf) {
        if (-not $backups.ContainsKey($f.target)) {
          $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
          Copy-Item -LiteralPath $f.target -Destination $backup
          $backups[$f.target] = $backup
        }
      } else { $created += $f.target }
      Copy-Item -LiteralPath $f.source -Destination $f.target -Force
      if ((Get-Hash $f.target) -ne $f.hash) { throw "Post-copy hash mismatch: $($f.target)" }
    }

    $manifest = [ordered]@{ schema=2; product='Application Modernization Framework'; version=$newVersion; installedAt=(Get-Date).ToString('o'); files=@() }
    foreach ($path in ($newMap.Keys | Sort-Object)) { $manifest.files += [ordered]@{ path=$path; hash=$newMap[$path] } }
    $manifestTemp = Join-Path $transaction 'manifest.json'
    $manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestTemp -Encoding UTF8
    New-Item -ItemType Directory -Path $Amf -Force | Out-Null
    Move-Item -LiteralPath $manifestTemp -Destination $ManifestPath -Force
    Set-Content -LiteralPath $VersionPath -Value $newVersion -Encoding ASCII
    Set-Content -LiteralPath $FlagPath -Value 'AMF installed' -Encoding ASCII
    if (Test-Path -LiteralPath $LegacyManifestPath) { Remove-Item -LiteralPath $LegacyManifestPath -Force }
    Set-UserPath $true
    Write-Host "AMF $newVersion installed successfully."
    if ($conflicts.Count) {
      Write-Host 'Files preserved due to conflicts:'
      $conflicts | ForEach-Object { Write-Host "  [PRESERVED] $_" }
    }
  } catch {
    foreach ($target in $created) { if (Test-Path -LiteralPath $target -PathType Leaf) { Remove-Item -LiteralPath $target -Force } }
    foreach ($target in $backups.Keys) {
      if ($metadata -contains $target) { continue }
      New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
      Copy-Item -LiteralPath $backups[$target] -Destination $target -Force
    }
    foreach ($path in $metadata) {
      if ($backups.ContainsKey($path)) { Copy-Item -LiteralPath $backups[$path] -Destination $path -Force }
      elseif (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path -Force }
    }
    if (-not ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest))) {
      [Environment]::SetEnvironmentVariable('Path',$oldUserPath,'User')
    }
    throw "Installation failed; managed files and installation metadata were rolled back. $($_.Exception.Message)"
  } finally {
    Remove-Item -LiteralPath $transaction -Recurse -Force -ErrorAction SilentlyContinue
  }
}
function Invoke-DownloadUpdate {
  $work = Join-Path $env:TEMP ("amf-update-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work -Force | Out-Null
  try {
    $zip = Join-Path $work 'package.zip'
    $sum = Join-Path $work 'package.zip.sha256'
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip" -OutFile $zip -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip.sha256" -OutFile $sum -UseBasicParsing
    $expected = ((Get-Content -LiteralPath $sum -Raw).Trim() -split '\s+')[0].ToUpperInvariant()
    if ($expected -notmatch '^[A-F0-9]{64}$' -or (Get-Hash $zip) -ne $expected) { throw 'Release ZIP SHA-256 verification failed.' }
    $extract = Join-Path $work 'package'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    $source = Get-ChildItem -LiteralPath $extract -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'VERSION') } | Select-Object -First 1
    if (-not $source) { throw 'Downloaded release has an unexpected package structure.' }
    Invoke-Install $source.FullName
  } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
function Invoke-Validate {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found.' }
  $bad = 0
  foreach ($f in $m.files) {
    if (-not (Test-Path -LiteralPath $f.path -PathType Leaf)) { Write-Host "[MISSING] $($f.path)"; $bad++; continue }
    if ((Get-Hash $f.path) -ne $f.hash) { Write-Host "[MODIFIED] $($f.path)"; $bad++ } else { Write-Host "[OK] $($f.path)" }
  }
  if ($bad) { throw "Validation failed: $bad managed file(s) missing or modified." }
  Write-Host "AMF validation successful: $($m.files.Count) managed files verified. Version $($m.version)."
}
function Invoke-Doctor {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation not found or manifest is invalid.' }
  Write-Host "AMF version: $($m.version)"
  Invoke-Validate
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) { Write-Host '[INFO] PATH check skipped in isolated profile mode.' }
  else {
    $path = [Environment]::GetEnvironmentVariable('Path','User')
    $present = @($path -split ';' | Where-Object { (Get-NormalizedPath $_) -ieq (Get-NormalizedPath $Bin) }).Count -gt 0
    if ($present) { Write-Host '[OK] User PATH contains AMF bin.' } else { Write-Host '[WARNING] User PATH does not contain AMF bin.' }
  }
  foreach ($name in @('amf.cmd','update.cmd','validate.cmd','uninstall.cmd','lifecycle.ps1')) {
    if (Test-Path -LiteralPath (Join-Path $Bin $name)) { Write-Host "[OK] $name" } else { Write-Host "[MISSING] $name" }
  }
}
function Invoke-Uninstall {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found. Nothing was removed.' }
  if (-not $Force) {
    $answer = Read-Host "Uninstall AMF $($m.version) and remove unchanged managed files? (Y/N)"
    if ($answer -notmatch '^(Y|YES)$') { Write-Host 'Uninstall cancelled.'; return }
  }
  foreach ($f in $m.files) {
    if (Test-Path -LiteralPath $f.path -PathType Leaf) {
      if ((Get-Hash $f.path) -eq $f.hash) { Remove-Item -LiteralPath $f.path -Force; Write-Host "[REMOVED] $($f.path)" }
      else { Write-Host "[PRESERVED] Modified file: $($f.path)" }
    }
  }
  Remove-Item -LiteralPath $ManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $LegacyManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $VersionPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $FlagPath -Force -ErrorAction SilentlyContinue
  Set-UserPath $false
  foreach ($d in @(
    (Join-Path $Root '.copilot\agents'),
    (Join-Path $Root '.copilot\context'),
    (Join-Path $Root '.copilot'),
    (Join-Path $Root '.agents\skills'),
    (Join-Path $Root '.agents')
  )) {
    if ((Test-Path -LiteralPath $d -PathType Container) -and -not (Get-ChildItem -LiteralPath $d -Force | Select-Object -First 1)) {
      Remove-Item -LiteralPath $d -Force
    }
  }
  if ((Test-Path -LiteralPath $Bin -PathType Container) -and -not (Get-ChildItem -LiteralPath $Bin -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Bin -Force }
  if ((Test-Path -LiteralPath $Amf -PathType Container) -and -not (Get-ChildItem -LiteralPath $Amf -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Amf -Force }
  Write-Host 'AMF uninstall completed. Modified and unrelated files were preserved.'
}
try {
  switch ($Action) {
    'Install' { if (-not $Package) { throw 'Package directory is required.' }; Invoke-Install $Package }
    'Update' { if (-not (Read-Manifest)) { throw 'AMF is not installed. Run the installer first.' }; Invoke-DownloadUpdate }
    'Validate' { Invoke-Validate }
    'Doctor' { Invoke-Doctor }
    'Uninstall' { Invoke-Uninstall }
    'Version' { if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { Get-Content -LiteralPath $VersionPath } else { throw 'AMF is not installed.' } }
  }
  exit 0
} catch {
  Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
) {
        throw 'Legacy AMF manifest contains an invalid entry.'
      }
      $legacyFilePath = Get-NormalizedPath $parts[0]
      if (-not (Test-PathInsideRoot $legacyFilePath)) { throw 'Legacy AMF manifest contains an out-of-profile entry.' }
      $files += [pscustomobject]@{ path=$legacyFilePath; hash=$parts[1].ToUpperInvariant() }
    }
    if (-not $files.Count) { throw 'Legacy AMF manifest has no managed files.' }
    $v = '0.0.0'
    if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { $v = (Get-Content -LiteralPath $VersionPath -Raw).Trim() }
    return [pscustomobject]@{ schema=1; version=$v; files=$files; legacy=$true }
  }
  return $null
}
function Get-PackageFiles([string]$Source) {
  $items = @()
  $roots = @(
    @{ From=(Join-Path $Source '.copilot\agents'); To=(Join-Path $Root '.copilot\agents') },
    @{ From=(Join-Path $Source '.copilot\context'); To=(Join-Path $Root '.copilot\context') },
    @{ From=(Join-Path $Source '.agents\skills'); To=(Join-Path $Root '.agents\skills') },
    @{ From=(Join-Path $Source '.github\copilot-instructions.md'); To=(Join-Path $Root '.copilot\copilot-instructions.md') }
  )
  foreach ($r in $roots) {
    if (-not (Test-Path -LiteralPath $r.From)) { throw "Package entry missing: $($r.From)" }
    if ((Get-Item -LiteralPath $r.From).PSIsContainer) {
      Get-ChildItem -LiteralPath $r.From -File -Recurse | ForEach-Object {
        $relative = $_.FullName.Substring($r.From.TrimEnd('\').Length).TrimStart('\')
        $items += [pscustomobject]@{ source=$_.FullName; target=(Join-Path $r.To $relative); hash=(Get-Hash $_.FullName) }
      }
    } else {
      $items += [pscustomobject]@{ source=$r.From; target=$r.To; hash=(Get-Hash $r.From) }
    }
  }
  $management = @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')
  foreach ($name in $management) {
    $src = if ($name -eq 'amf.cmd') { Join-Path $Source 'installer\cli\amf.cmd' } else { Join-Path $Source "installer\$name" }
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Management file missing: $src" }
    $items += [pscustomobject]@{ source=$src; target=(Join-Path $Bin $name); hash=(Get-Hash $src) }
  }
  if (-not $items.Count) { throw 'Package contains no managed files.' }
  return $items
}
function Set-UserPath([bool]$Add) {
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) {
    Write-Host '[PATH] Skipped (isolated profile mode).'
    return
  }
  $current = [Environment]::GetEnvironmentVariable('Path','User')
  $parts = @()
  if ($current) { $parts = @($current -split ';' | Where-Object { $_.Trim() }) }
  $normalized = Get-NormalizedPath $Bin
  $found = @($parts | Where-Object {
    try { (Get-NormalizedPath $_) -ieq $normalized } catch { $false }
  }).Count -gt 0
  if ($Add -and -not $found) {
    $parts += $Bin
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI registered in user PATH. Open a new terminal to use it.'
  } elseif (-not $Add -and $found) {
    $parts = @($parts | Where-Object {
      try { (Get-NormalizedPath $_) -ine $normalized } catch { $true }
    })
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI entry removed from user PATH.'
  } elseif ($Add) { Write-Host '[PATH] AMF CLI already registered.' }
}
function Get-VersionNumber([string]$Value) {
  if ($Value -notmatch '^(\d+)\.(\d+)\.(\d+)') { throw "Invalid version value: $Value" }
  return [version]("$($Matches[1]).$($Matches[2]).$($Matches[3])")
}
function Invoke-Install([string]$Source) {
  $versionFile = Join-Path $Source 'VERSION'
  if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf)) { throw 'Package VERSION file is missing.' }
  $newVersion = (Get-Content -LiteralPath $versionFile -Raw).Trim()
  $newVersionNumber = Get-VersionNumber $newVersion
  $old = Read-Manifest
  if (-not $old) {
    foreach ($reserved in @($ManifestPath,$VersionPath,$FlagPath)) {
      if (Test-Path -LiteralPath $reserved) {
        throw "An unrecognized AMF metadata file already exists at '$reserved'. It will not be overwritten."
      }
    }
  }
  if ($old -and (Get-VersionNumber $old.version) -gt $newVersionNumber) {
    throw "Refusing downgrade from $($old.version) to $newVersion."
  }

  $incoming = @(Get-PackageFiles $Source)
  $oldMap = @{}
  if ($old) { foreach ($f in $old.files) { $oldMap[[string]$f.path] = [string]$f.hash } }
  $conflicts = @()
  $changes = @()
  foreach ($f in $incoming) {
    if (Test-Path -LiteralPath $f.target) {
      if ((Test-Path -LiteralPath $f.target -PathType Leaf) -and $oldMap.ContainsKey($f.target)) {
        $currentHash = Get-Hash $f.target
        if ($currentHash -ne $oldMap[$f.target] -and $currentHash -ne $f.hash) { $conflicts += $f.target; continue }
        if ($currentHash -eq $f.hash) { continue }
      } elseif ($old -and $old.schema -eq 1 -and $f.target.StartsWith($Bin,[StringComparison]::OrdinalIgnoreCase) -and (Split-Path $f.target -Leaf) -in @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')) {
        # Known management filenames from the legacy installer may be upgraded during migration.
      } else { $conflicts += $f.target; continue }
    }
    $changes += $f
  }

  $managementConflicts = @($conflicts | Where-Object { $_.StartsWith($Bin + '\',[StringComparison]::OrdinalIgnoreCase) })
  if ($managementConflicts.Count) {
    throw ("AMF management files already exist but are not owned by a recognized AMF installation. Nothing was changed: " + ($managementConflicts -join '; '))
  }
  $newMap = @{}
  foreach ($f in $incoming) {
    if ($conflicts -contains $f.target) {
      if ($oldMap.ContainsKey($f.target)) { $newMap[$f.target] = $oldMap[$f.target] }
    } else { $newMap[$f.target] = $f.hash }
  }
  # Keep ownership records for files from older releases that are no longer shipped.
  if ($old) {
    foreach ($f in $old.files) {
      if (-not $newMap.ContainsKey([string]$f.path)) { $newMap[[string]$f.path] = [string]$f.hash }
    }
  }

  if ($old -and $old.version -eq $newVersion -and $changes.Count -eq 0) {
    Write-Host "AMF $newVersion is already installed. No files needed updating."
    Set-UserPath $true
    return
  }

  $transaction = Join-Path $env:TEMP ("amf-transaction-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $transaction -Force | Out-Null
  $backups = @{}
  $created = @()
  $metadata = @($ManifestPath,$VersionPath,$FlagPath,$LegacyManifestPath)
  foreach ($path in $metadata) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
      Copy-Item -LiteralPath $path -Destination $backup
      $backups[$path] = $backup
    }
  }
  $oldUserPath = [Environment]::GetEnvironmentVariable('Path','User')
  try {
    foreach ($f in $changes) {
      New-Item -ItemType Directory -Path (Split-Path -Parent $f.target) -Force | Out-Null
      if (Test-Path -LiteralPath $f.target -PathType Leaf) {
        if (-not $backups.ContainsKey($f.target)) {
          $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
          Copy-Item -LiteralPath $f.target -Destination $backup
          $backups[$f.target] = $backup
        }
      } else { $created += $f.target }
      Copy-Item -LiteralPath $f.source -Destination $f.target -Force
      if ((Get-Hash $f.target) -ne $f.hash) { throw "Post-copy hash mismatch: $($f.target)" }
    }

    $manifest = [ordered]@{ schema=2; product='Application Modernization Framework'; version=$newVersion; installedAt=(Get-Date).ToString('o'); files=@() }
    foreach ($path in ($newMap.Keys | Sort-Object)) { $manifest.files += [ordered]@{ path=$path; hash=$newMap[$path] } }
    $manifestTemp = Join-Path $transaction 'manifest.json'
    $manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestTemp -Encoding UTF8
    New-Item -ItemType Directory -Path $Amf -Force | Out-Null
    Move-Item -LiteralPath $manifestTemp -Destination $ManifestPath -Force
    Set-Content -LiteralPath $VersionPath -Value $newVersion -Encoding ASCII
    Set-Content -LiteralPath $FlagPath -Value 'AMF installed' -Encoding ASCII
    if (Test-Path -LiteralPath $LegacyManifestPath) { Remove-Item -LiteralPath $LegacyManifestPath -Force }
    Set-UserPath $true
    Write-Host "AMF $newVersion installed successfully."
    if ($conflicts.Count) {
      Write-Host 'Files preserved due to conflicts:'
      $conflicts | ForEach-Object { Write-Host "  [PRESERVED] $_" }
    }
  } catch {
    foreach ($target in $created) { if (Test-Path -LiteralPath $target -PathType Leaf) { Remove-Item -LiteralPath $target -Force } }
    foreach ($target in $backups.Keys) {
      if ($metadata -contains $target) { continue }
      New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
      Copy-Item -LiteralPath $backups[$target] -Destination $target -Force
    }
    foreach ($path in $metadata) {
      if ($backups.ContainsKey($path)) { Copy-Item -LiteralPath $backups[$path] -Destination $path -Force }
      elseif (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path -Force }
    }
    if (-not ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest))) {
      [Environment]::SetEnvironmentVariable('Path',$oldUserPath,'User')
    }
    throw "Installation failed; managed files and installation metadata were rolled back. $($_.Exception.Message)"
  } finally {
    Remove-Item -LiteralPath $transaction -Recurse -Force -ErrorAction SilentlyContinue
  }
}
function Invoke-DownloadUpdate {
  $work = Join-Path $env:TEMP ("amf-update-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work -Force | Out-Null
  try {
    $zip = Join-Path $work 'package.zip'
    $sum = Join-Path $work 'package.zip.sha256'
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip" -OutFile $zip -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip.sha256" -OutFile $sum -UseBasicParsing
    $expected = ((Get-Content -LiteralPath $sum -Raw).Trim() -split '\s+')[0].ToUpperInvariant()
    if ($expected -notmatch '^[A-F0-9]{64}$' -or (Get-Hash $zip) -ne $expected) { throw 'Release ZIP SHA-256 verification failed.' }
    $extract = Join-Path $work 'package'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    $source = Get-ChildItem -LiteralPath $extract -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'VERSION') } | Select-Object -First 1
    if (-not $source) { throw 'Downloaded release has an unexpected package structure.' }
    Invoke-Install $source.FullName
  } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
function Invoke-Validate {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found.' }
  $bad = 0
  foreach ($f in $m.files) {
    if (-not (Test-Path -LiteralPath $f.path -PathType Leaf)) { Write-Host "[MISSING] $($f.path)"; $bad++; continue }
    if ((Get-Hash $f.path) -ne $f.hash) { Write-Host "[MODIFIED] $($f.path)"; $bad++ } else { Write-Host "[OK] $($f.path)" }
  }
  if ($bad) { throw "Validation failed: $bad managed file(s) missing or modified." }
  Write-Host "AMF validation successful: $($m.files.Count) managed files verified. Version $($m.version)."
}
function Invoke-Doctor {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation not found or manifest is invalid.' }
  Write-Host "AMF version: $($m.version)"
  Invoke-Validate
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) { Write-Host '[INFO] PATH check skipped in isolated profile mode.' }
  else {
    $path = [Environment]::GetEnvironmentVariable('Path','User')
    $present = @($path -split ';' | Where-Object { (Get-NormalizedPath $_) -ieq (Get-NormalizedPath $Bin) }).Count -gt 0
    if ($present) { Write-Host '[OK] User PATH contains AMF bin.' } else { Write-Host '[WARNING] User PATH does not contain AMF bin.' }
  }
  foreach ($name in @('amf.cmd','update.cmd','validate.cmd','uninstall.cmd','lifecycle.ps1')) {
    if (Test-Path -LiteralPath (Join-Path $Bin $name)) { Write-Host "[OK] $name" } else { Write-Host "[MISSING] $name" }
  }
}
function Invoke-Uninstall {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found. Nothing was removed.' }
  if (-not $Force) {
    $answer = Read-Host "Uninstall AMF $($m.version) and remove unchanged managed files? (Y/N)"
    if ($answer -notmatch '^(Y|YES)$') { Write-Host 'Uninstall cancelled.'; return }
  }
  foreach ($f in $m.files) {
    if (Test-Path -LiteralPath $f.path -PathType Leaf) {
      if ((Get-Hash $f.path) -eq $f.hash) { Remove-Item -LiteralPath $f.path -Force; Write-Host "[REMOVED] $($f.path)" }
      else { Write-Host "[PRESERVED] Modified file: $($f.path)" }
    }
  }
  Remove-Item -LiteralPath $ManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $LegacyManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $VersionPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $FlagPath -Force -ErrorAction SilentlyContinue
  Set-UserPath $false
  foreach ($d in @(
    (Join-Path $Root '.copilot\agents'),
    (Join-Path $Root '.copilot\context'),
    (Join-Path $Root '.copilot'),
    (Join-Path $Root '.agents\skills'),
    (Join-Path $Root '.agents')
  )) {
    if ((Test-Path -LiteralPath $d -PathType Container) -and -not (Get-ChildItem -LiteralPath $d -Force | Select-Object -First 1)) {
      Remove-Item -LiteralPath $d -Force
    }
  }
  if ((Test-Path -LiteralPath $Bin -PathType Container) -and -not (Get-ChildItem -LiteralPath $Bin -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Bin -Force }
  if ((Test-Path -LiteralPath $Amf -PathType Container) -and -not (Get-ChildItem -LiteralPath $Amf -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Amf -Force }
  Write-Host 'AMF uninstall completed. Modified and unrelated files were preserved.'
}
try {
  switch ($Action) {
    'Install' { if (-not $Package) { throw 'Package directory is required.' }; Invoke-Install $Package }
    'Update' { if (-not (Read-Manifest)) { throw 'AMF is not installed. Run the installer first.' }; Invoke-DownloadUpdate }
    'Validate' { Invoke-Validate }
    'Doctor' { Invoke-Doctor }
    'Uninstall' { Invoke-Uninstall }
    'Version' { if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { Get-Content -LiteralPath $VersionPath } else { throw 'AMF is not installed.' } }
  }
  exit 0
} catch {
  Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
) {
          throw ("Manifest contains an invalid file entry. Path='$($f.path)' Hash='$($f.hash)'.")
        }
        $f.path = Get-NormalizedPath $f.path
        if (-not (Test-PathInsideRoot $f.path)) {
          throw ("Manifest contains an out-of-profile file entry. Path='$($f.path)' Root='$Root'.")
        }
      }
      return $m
    } catch {
      throw "The existing AMF manifest is invalid. Nothing was changed. $($_.Exception.Message)"
    }
  }
  if (Test-Path -LiteralPath $LegacyManifestPath -PathType Leaf) {
    $lines = @(Get-Content -LiteralPath $LegacyManifestPath)
    if ($lines.Count -lt 2 -or $lines[0].Trim() -ne 'AMF-MANIFEST-V1') { throw 'Legacy AMF manifest is malformed.' }
    $files = @()
    foreach ($line in ($lines | Select-Object -Skip 1)) {
      if (-not $line) { continue }
      $parts = $line -split '\|', 2
      if ($parts.Count -ne 2 -or $parts[1] -notmatch '^[A-Fa-f0-9]{64}$' -or -not (Test-PathInsideRoot $parts[0])) {
        throw 'Legacy AMF manifest contains an invalid entry.'
      }
      $files += [pscustomobject]@{ path=$parts[0]; hash=$parts[1].ToUpperInvariant() }
    }
    if (-not $files.Count) { throw 'Legacy AMF manifest has no managed files.' }
    $v = '0.0.0'
    if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { $v = (Get-Content -LiteralPath $VersionPath -Raw).Trim() }
    return [pscustomobject]@{ schema=1; version=$v; files=$files; legacy=$true }
  }
  return $null
}
function Get-PackageFiles([string]$Source) {
  $items = @()
  $roots = @(
    @{ From=(Join-Path $Source '.copilot\agents'); To=(Join-Path $Root '.copilot\agents') },
    @{ From=(Join-Path $Source '.copilot\context'); To=(Join-Path $Root '.copilot\context') },
    @{ From=(Join-Path $Source '.agents\skills'); To=(Join-Path $Root '.agents\skills') },
    @{ From=(Join-Path $Source '.github\copilot-instructions.md'); To=(Join-Path $Root '.copilot\copilot-instructions.md') }
  )
  foreach ($r in $roots) {
    if (-not (Test-Path -LiteralPath $r.From)) { throw "Package entry missing: $($r.From)" }
    if ((Get-Item -LiteralPath $r.From).PSIsContainer) {
      Get-ChildItem -LiteralPath $r.From -File -Recurse | ForEach-Object {
        $relative = $_.FullName.Substring($r.From.TrimEnd('\').Length).TrimStart('\')
        $items += [pscustomobject]@{ source=$_.FullName; target=(Join-Path $r.To $relative); hash=(Get-Hash $_.FullName) }
      }
    } else {
      $items += [pscustomobject]@{ source=$r.From; target=$r.To; hash=(Get-Hash $r.From) }
    }
  }
  $management = @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')
  foreach ($name in $management) {
    $src = if ($name -eq 'amf.cmd') { Join-Path $Source 'installer\cli\amf.cmd' } else { Join-Path $Source "installer\$name" }
    if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Management file missing: $src" }
    $items += [pscustomobject]@{ source=$src; target=(Join-Path $Bin $name); hash=(Get-Hash $src) }
  }
  if (-not $items.Count) { throw 'Package contains no managed files.' }
  return $items
}
function Set-UserPath([bool]$Add) {
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) {
    Write-Host '[PATH] Skipped (isolated profile mode).'
    return
  }
  $current = [Environment]::GetEnvironmentVariable('Path','User')
  $parts = @()
  if ($current) { $parts = @($current -split ';' | Where-Object { $_.Trim() }) }
  $normalized = Get-NormalizedPath $Bin
  $found = @($parts | Where-Object {
    try { (Get-NormalizedPath $_) -ieq $normalized } catch { $false }
  }).Count -gt 0
  if ($Add -and -not $found) {
    $parts += $Bin
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI registered in user PATH. Open a new terminal to use it.'
  } elseif (-not $Add -and $found) {
    $parts = @($parts | Where-Object {
      try { (Get-NormalizedPath $_) -ine $normalized } catch { $true }
    })
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI entry removed from user PATH.'
  } elseif ($Add) { Write-Host '[PATH] AMF CLI already registered.' }
}
function Get-VersionNumber([string]$Value) {
  if ($Value -notmatch '^(\d+)\.(\d+)\.(\d+)') { throw "Invalid version value: $Value" }
  return [version]("$($Matches[1]).$($Matches[2]).$($Matches[3])")
}
function Invoke-Install([string]$Source) {
  $versionFile = Join-Path $Source 'VERSION'
  if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf)) { throw 'Package VERSION file is missing.' }
  $newVersion = (Get-Content -LiteralPath $versionFile -Raw).Trim()
  $newVersionNumber = Get-VersionNumber $newVersion
  $old = Read-Manifest
  if (-not $old) {
    foreach ($reserved in @($ManifestPath,$VersionPath,$FlagPath)) {
      if (Test-Path -LiteralPath $reserved) {
        throw "An unrecognized AMF metadata file already exists at '$reserved'. It will not be overwritten."
      }
    }
  }
  if ($old -and (Get-VersionNumber $old.version) -gt $newVersionNumber) {
    throw "Refusing downgrade from $($old.version) to $newVersion."
  }

  $incoming = @(Get-PackageFiles $Source)
  $oldMap = @{}
  if ($old) { foreach ($f in $old.files) { $oldMap[[string]$f.path] = [string]$f.hash } }
  $conflicts = @()
  $changes = @()
  foreach ($f in $incoming) {
    if (Test-Path -LiteralPath $f.target) {
      if ((Test-Path -LiteralPath $f.target -PathType Leaf) -and $oldMap.ContainsKey($f.target)) {
        $currentHash = Get-Hash $f.target
        if ($currentHash -ne $oldMap[$f.target] -and $currentHash -ne $f.hash) { $conflicts += $f.target; continue }
        if ($currentHash -eq $f.hash) { continue }
      } elseif ($old -and $old.schema -eq 1 -and $f.target.StartsWith($Bin,[StringComparison]::OrdinalIgnoreCase) -and (Split-Path $f.target -Leaf) -in @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')) {
        # Known management filenames from the legacy installer may be upgraded during migration.
      } else { $conflicts += $f.target; continue }
    }
    $changes += $f
  }

  $managementConflicts = @($conflicts | Where-Object { $_.StartsWith($Bin + '\',[StringComparison]::OrdinalIgnoreCase) })
  if ($managementConflicts.Count) {
    throw ("AMF management files already exist but are not owned by a recognized AMF installation. Nothing was changed: " + ($managementConflicts -join '; '))
  }
  $newMap = @{}
  foreach ($f in $incoming) {
    if ($conflicts -contains $f.target) {
      if ($oldMap.ContainsKey($f.target)) { $newMap[$f.target] = $oldMap[$f.target] }
    } else { $newMap[$f.target] = $f.hash }
  }
  # Keep ownership records for files from older releases that are no longer shipped.
  if ($old) {
    foreach ($f in $old.files) {
      if (-not $newMap.ContainsKey([string]$f.path)) { $newMap[[string]$f.path] = [string]$f.hash }
    }
  }

  if ($old -and $old.version -eq $newVersion -and $changes.Count -eq 0) {
    Write-Host "AMF $newVersion is already installed. No files needed updating."
    Set-UserPath $true
    return
  }

  $transaction = Join-Path $env:TEMP ("amf-transaction-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $transaction -Force | Out-Null
  $backups = @{}
  $created = @()
  $metadata = @($ManifestPath,$VersionPath,$FlagPath,$LegacyManifestPath)
  foreach ($path in $metadata) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
      Copy-Item -LiteralPath $path -Destination $backup
      $backups[$path] = $backup
    }
  }
  $oldUserPath = [Environment]::GetEnvironmentVariable('Path','User')
  try {
    foreach ($f in $changes) {
      New-Item -ItemType Directory -Path (Split-Path -Parent $f.target) -Force | Out-Null
      if (Test-Path -LiteralPath $f.target -PathType Leaf) {
        if (-not $backups.ContainsKey($f.target)) {
          $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
          Copy-Item -LiteralPath $f.target -Destination $backup
          $backups[$f.target] = $backup
        }
      } else { $created += $f.target }
      Copy-Item -LiteralPath $f.source -Destination $f.target -Force
      if ((Get-Hash $f.target) -ne $f.hash) { throw "Post-copy hash mismatch: $($f.target)" }
    }

    $manifest = [ordered]@{ schema=2; product='Application Modernization Framework'; version=$newVersion; installedAt=(Get-Date).ToString('o'); files=@() }
    foreach ($path in ($newMap.Keys | Sort-Object)) { $manifest.files += [ordered]@{ path=$path; hash=$newMap[$path] } }
    $manifestTemp = Join-Path $transaction 'manifest.json'
    $manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestTemp -Encoding UTF8
    New-Item -ItemType Directory -Path $Amf -Force | Out-Null
    Move-Item -LiteralPath $manifestTemp -Destination $ManifestPath -Force
    Set-Content -LiteralPath $VersionPath -Value $newVersion -Encoding ASCII
    Set-Content -LiteralPath $FlagPath -Value 'AMF installed' -Encoding ASCII
    if (Test-Path -LiteralPath $LegacyManifestPath) { Remove-Item -LiteralPath $LegacyManifestPath -Force }
    Set-UserPath $true
    Write-Host "AMF $newVersion installed successfully."
    if ($conflicts.Count) {
      Write-Host 'Files preserved due to conflicts:'
      $conflicts | ForEach-Object { Write-Host "  [PRESERVED] $_" }
    }
  } catch {
    foreach ($target in $created) { if (Test-Path -LiteralPath $target -PathType Leaf) { Remove-Item -LiteralPath $target -Force } }
    foreach ($target in $backups.Keys) {
      if ($metadata -contains $target) { continue }
      New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
      Copy-Item -LiteralPath $backups[$target] -Destination $target -Force
    }
    foreach ($path in $metadata) {
      if ($backups.ContainsKey($path)) { Copy-Item -LiteralPath $backups[$path] -Destination $path -Force }
      elseif (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path -Force }
    }
    if (-not ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest))) {
      [Environment]::SetEnvironmentVariable('Path',$oldUserPath,'User')
    }
    throw "Installation failed; managed files and installation metadata were rolled back. $($_.Exception.Message)"
  } finally {
    Remove-Item -LiteralPath $transaction -Recurse -Force -ErrorAction SilentlyContinue
  }
}
function Invoke-DownloadUpdate {
  $work = Join-Path $env:TEMP ("amf-update-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work -Force | Out-Null
  try {
    $zip = Join-Path $work 'package.zip'
    $sum = Join-Path $work 'package.zip.sha256'
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip" -OutFile $zip -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip.sha256" -OutFile $sum -UseBasicParsing
    $expected = ((Get-Content -LiteralPath $sum -Raw).Trim() -split '\s+')[0].ToUpperInvariant()
    if ($expected -notmatch '^[A-F0-9]{64}$' -or (Get-Hash $zip) -ne $expected) { throw 'Release ZIP SHA-256 verification failed.' }
    $extract = Join-Path $work 'package'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    $source = Get-ChildItem -LiteralPath $extract -Directory | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'VERSION') } | Select-Object -First 1
    if (-not $source) { throw 'Downloaded release has an unexpected package structure.' }
    Invoke-Install $source.FullName
  } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
function Invoke-Validate {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found.' }
  $bad = 0
  foreach ($f in $m.files) {
    if (-not (Test-Path -LiteralPath $f.path -PathType Leaf)) { Write-Host "[MISSING] $($f.path)"; $bad++; continue }
    if ((Get-Hash $f.path) -ne $f.hash) { Write-Host "[MODIFIED] $($f.path)"; $bad++ } else { Write-Host "[OK] $($f.path)" }
  }
  if ($bad) { throw "Validation failed: $bad managed file(s) missing or modified." }
  Write-Host "AMF validation successful: $($m.files.Count) managed files verified. Version $($m.version)."
}
function Invoke-Doctor {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation not found or manifest is invalid.' }
  Write-Host "AMF version: $($m.version)"
  Invoke-Validate
  if ($SkipPath -or (($RootOverride -or $env:AMF_ROOT) -and -not $AllowPathInTest)) { Write-Host '[INFO] PATH check skipped in isolated profile mode.' }
  else {
    $path = [Environment]::GetEnvironmentVariable('Path','User')
    $present = @($path -split ';' | Where-Object { (Get-NormalizedPath $_) -ieq (Get-NormalizedPath $Bin) }).Count -gt 0
    if ($present) { Write-Host '[OK] User PATH contains AMF bin.' } else { Write-Host '[WARNING] User PATH does not contain AMF bin.' }
  }
  foreach ($name in @('amf.cmd','update.cmd','validate.cmd','uninstall.cmd','lifecycle.ps1')) {
    if (Test-Path -LiteralPath (Join-Path $Bin $name)) { Write-Host "[OK] $name" } else { Write-Host "[MISSING] $name" }
  }
}
function Invoke-Uninstall {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found. Nothing was removed.' }
  if (-not $Force) {
    $answer = Read-Host "Uninstall AMF $($m.version) and remove unchanged managed files? (Y/N)"
    if ($answer -notmatch '^(Y|YES)$') { Write-Host 'Uninstall cancelled.'; return }
  }
  foreach ($f in $m.files) {
    if (Test-Path -LiteralPath $f.path -PathType Leaf) {
      if ((Get-Hash $f.path) -eq $f.hash) { Remove-Item -LiteralPath $f.path -Force; Write-Host "[REMOVED] $($f.path)" }
      else { Write-Host "[PRESERVED] Modified file: $($f.path)" }
    }
  }
  Remove-Item -LiteralPath $ManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $LegacyManifestPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $VersionPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $FlagPath -Force -ErrorAction SilentlyContinue
  Set-UserPath $false
  foreach ($d in @(
    (Join-Path $Root '.copilot\agents'),
    (Join-Path $Root '.copilot\context'),
    (Join-Path $Root '.copilot'),
    (Join-Path $Root '.agents\skills'),
    (Join-Path $Root '.agents')
  )) {
    if ((Test-Path -LiteralPath $d -PathType Container) -and -not (Get-ChildItem -LiteralPath $d -Force | Select-Object -First 1)) {
      Remove-Item -LiteralPath $d -Force
    }
  }
  if ((Test-Path -LiteralPath $Bin -PathType Container) -and -not (Get-ChildItem -LiteralPath $Bin -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Bin -Force }
  if ((Test-Path -LiteralPath $Amf -PathType Container) -and -not (Get-ChildItem -LiteralPath $Amf -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Amf -Force }
  Write-Host 'AMF uninstall completed. Modified and unrelated files were preserved.'
}
try {
  switch ($Action) {
    'Install' { if (-not $Package) { throw 'Package directory is required.' }; Invoke-Install $Package }
    'Update' { if (-not (Read-Manifest)) { throw 'AMF is not installed. Run the installer first.' }; Invoke-DownloadUpdate }
    'Validate' { Invoke-Validate }
    'Doctor' { Invoke-Doctor }
    'Uninstall' { Invoke-Uninstall }
    'Version' { if (Test-Path -LiteralPath $VersionPath -PathType Leaf) { Get-Content -LiteralPath $VersionPath } else { throw 'AMF is not installed.' } }
  }
  exit 0
} catch {
  Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
