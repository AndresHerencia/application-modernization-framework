param(
  [ValidateSet('Install','Update','Validate','Doctor','Uninstall','Version')]
  [string]$Action = 'Install',
  [string]$Package,
  [string]$RootOverride,
  [switch]$SkipPath
)
$ErrorActionPreference = 'Stop'
if ($RootOverride) {
  $Root = [IO.Path]::GetFullPath($RootOverride)
} else {
  $Root = $env:USERPROFILE
}
if (-not $Root) { throw 'Unable to determine the user profile.' }
$Amf = Join-Path $Root '.amf'
$Bin = Join-Path $Amf 'bin'
$ManifestPath = Join-Path $Amf 'manifest.json'
$VersionPath = Join-Path $Amf 'version.txt'
$Repo = 'AndresHerencia/application-modernization-framework'
$Base = "https://github.com/$Repo/releases/latest/download"

function Get-Hash([string]$Path) {
  (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToUpperInvariant()
}
function Read-Manifest {
  if (Test-Path -LiteralPath $ManifestPath -PathType Leaf) {
    try {
      $m = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
      if ($m.schema -ne 2 -or $null -eq $m.files) { throw 'Unsupported manifest schema.' }
      return $m
    } catch {
      throw "The existing AMF manifest is invalid. Nothing was changed. $($_.Exception.Message)"
    }
  }
  $legacyPath = Join-Path $Amf 'manifest.txt'
  if (Test-Path -LiteralPath $legacyPath -PathType Leaf) {
    $lines = @(Get-Content -LiteralPath $legacyPath)
    if ($lines.Count -lt 2 -or $lines[0].Trim() -ne 'AMF-MANIFEST-V1') { throw 'Legacy AMF manifest is malformed.' }
    $files = @()
    foreach ($line in ($lines | Select-Object -Skip 1)) {
      if (-not $line) { continue }
      $parts = $line -split '\|',2
      if ($parts.Count -ne 2 -or $parts[1] -notmatch '^[A-Fa-f0-9]{64}$') { throw 'Legacy AMF manifest contains an invalid entry.' }
      $files += [pscustomobject]@{ path=$parts[0]; hash=$parts[1].ToUpperInvariant() }
    }
    if (-not $files.Count) { throw 'Legacy AMF manifest has no managed files.' }
    $v = '0.0.0'
    if (Test-Path -LiteralPath $VersionPath) { $v = (Get-Content -LiteralPath $VersionPath -Raw).Trim() }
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
  if ($items.Count -eq 0) { throw 'Package contains no managed files.' }
  return $items
}
function Set-UserPath([bool]$Add) {
  if ($SkipPath -or $RootOverride) {
    Write-Host '[PATH] Skipped (isolated test mode).'
    return
  }
  $current = [Environment]::GetEnvironmentVariable('Path','User')
  $parts = @()
  if ($current) { $parts = @($current -split ';' | Where-Object { $_.Trim() }) }
  $normalized = [IO.Path]::GetFullPath($Bin).TrimEnd('\')
  $found = @($parts | Where-Object { try { [IO.Path]::GetFullPath($_.Trim().Trim('"')).TrimEnd('\') -ieq $normalized } catch { $false } }).Count -gt 0
  if ($Add -and -not $found) {
    $parts += $Bin
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI registered in user PATH.'
  } elseif (-not $Add -and $found) {
    $parts = @($parts | Where-Object { try { [IO.Path]::GetFullPath($_.Trim().Trim('"')).TrimEnd('\') -ine $normalized } catch { $true } })
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI entry removed from user PATH.'
  } elseif ($Add) { Write-Host '[PATH] AMF CLI already registered.' }
}
function Invoke-Install([string]$Source) {
  $versionFile = Join-Path $Source 'VERSION'
  if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf)) { throw 'Package VERSION file is missing.' }
  $newVersion = (Get-Content -LiteralPath $versionFile -Raw).Trim()
  if ($newVersion -notmatch '^\d+\.\d+\.\d+([-.][0-9A-Za-z.-]+)?$') { throw "Invalid package version: $newVersion" }
  $old = Read-Manifest
  if ((Test-Path -LiteralPath $Amf) -and -not $old) {
    throw "An existing unrecognized directory was found at '$Amf'. It will not be overwritten."
  }
  if ($old -and [version]$old.version.Split('-')[0] -gt [version]$newVersion.Split('-')[0]) { throw "Refusing downgrade from $($old.version) to $newVersion." }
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
      } else { $conflicts += $f.target; continue }
    }
    $changes += $f
  }
  if ($old -and $old.version -eq $newVersion -and $changes.Count -eq 0) {
    Write-Host "AMF $newVersion is already installed. No files needed updating."
    Set-UserPath $true
    return
  }
  $newMap = @{}
  foreach ($f in $incoming) {
    if ($conflicts -contains $f.target) {
      if ($oldMap.ContainsKey($f.target)) { $newMap[$f.target] = $oldMap[$f.target] }
    } else { $newMap[$f.target] = $f.hash }
  }
  $transaction = Join-Path $env:TEMP ("amf-transaction-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $transaction -Force | Out-Null
  $backups = @{}
  $created = @()
  $manifestBackup = $null
  try {
    foreach ($f in $changes) {
      New-Item -ItemType Directory -Path (Split-Path -Parent $f.target) -Force | Out-Null
      if (Test-Path -LiteralPath $f.target -PathType Leaf) {
        $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
        Copy-Item -LiteralPath $f.target -Destination $backup
        $backups[$f.target] = $backup
      } else { $created += $f.target }
      Copy-Item -LiteralPath $f.source -Destination $f.target -Force
      if ((Get-Hash $f.target) -ne $f.hash) { throw "Post-copy hash mismatch: $($f.target)" }
    }
    New-Item -ItemType Directory -Path $Bin -Force | Out-Null
    $management = @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')
    foreach ($name in $management) {
      $src = if ($name -eq 'amf.cmd') { Join-Path $Source 'installer\cli\amf.cmd' } else { Join-Path $Source "installer\$name" }
      if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Management file missing: $src" }
      $dst = Join-Path $Bin $name
      if (Test-Path -LiteralPath $dst -PathType Leaf) {
        $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
        Copy-Item -LiteralPath $dst -Destination $backup
        $backups[$dst] = $backup
      } else { $created += $dst }
      Copy-Item -LiteralPath $src -Destination $dst -Force
    }
    $manifest = [ordered]@{ schema=2; product='Application Modernization Framework'; version=$newVersion; installedAt=(Get-Date).ToString('o'); files=@() }
    foreach ($path in ($newMap.Keys | Sort-Object)) { $manifest.files += [ordered]@{ path=$path; hash=$newMap[$path] } }
    $manifestTemp = Join-Path $transaction 'manifest.json'
    $manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestTemp -Encoding UTF8
    if (Test-Path -LiteralPath $ManifestPath -PathType Leaf) {
      $manifestBackup = Join-Path $transaction 'old-manifest.json'
      Copy-Item -LiteralPath $ManifestPath -Destination $manifestBackup
    }
    Move-Item -LiteralPath $manifestTemp -Destination $ManifestPath -Force
    Set-Content -LiteralPath $VersionPath -Value $newVersion -Encoding ASCII
    Set-Content -LiteralPath (Join-Path $Amf 'installed.flag') -Value 'AMF installed' -Encoding ASCII
    Set-UserPath $true
    Write-Host "AMF $newVersion installed successfully."
    if ($conflicts.Count) {
      Write-Host 'Files preserved due to conflicts:'
      $conflicts | ForEach-Object { Write-Host "  [PRESERVED] $_" }
    }
  } catch {
    foreach ($target in $created) { if (Test-Path -LiteralPath $target -PathType Leaf) { Remove-Item -LiteralPath $target -Force } }
    foreach ($target in $backups.Keys) { Copy-Item -LiteralPath $backups[$target] -Destination $target -Force }
    if ($manifestBackup -and (Test-Path -LiteralPath $manifestBackup)) { Copy-Item -LiteralPath $manifestBackup -Destination $ManifestPath -Force }
    throw "Installation failed; managed file changes were rolled back. $($_.Exception.Message)"
  } finally {
    Remove-Item -LiteralPath $transaction -Recurse -Force -ErrorAction SilentlyContinue
  }
}
function Invoke-DownloadUpdate {
  $work = Join-Path $env:TEMP ("amf-update-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work | Out-Null
  try {
    $zip = Join-Path $work 'package.zip'
    $sum = Join-Path $work 'package.zip.sha256'
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip" -OutFile $zip -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip.sha256" -OutFile $sum -UseBasicParsing
    $expected = ((Get-Content -LiteralPath $sum -Raw).Trim() -split '\s+')[0].ToUpperInvariant()
    if ($expected -notmatch '^[A-F0-9]{64}$' -or (Get-Hash $zip) -ne $expected) { throw 'Release ZIP SHA-256 verification failed.' }
    $extract = Join-Path $work 'package'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    Invoke-Install $extract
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
  if ($SkipPath -or $RootOverride) { Write-Host '[INFO] PATH check skipped in isolated test mode.' }
  else {
    $path = [Environment]::GetEnvironmentVariable('Path','User')
    $present = @($path -split ';' | Where-Object { $_.Trim().TrimEnd('\') -ieq $Bin.TrimEnd('\') }).Count -gt 0
    if ($present) { Write-Host '[OK] User PATH contains AMF bin.' } else { Write-Host '[WARNING] User PATH does not contain AMF bin.' }
  }
  foreach ($name in @('amf.cmd','update.cmd','validate.cmd','uninstall.cmd','lifecycle.ps1')) {
    if (Test-Path -LiteralPath (Join-Path $Bin $name)) { Write-Host "[OK] $name" } else { Write-Host "[MISSING] $name" }
  }
}
function Invoke-Uninstall {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found. Nothing was removed.' }
  $answer = Read-Host "Uninstall AMF $($m.version) and remove unchanged managed files? (Y/N)"
  if ($answer -notmatch '^(Y|YES)$') { Write-Host 'Uninstall cancelled.'; return }
  foreach ($f in $m.files) {
    if (Test-Path -LiteralPath $f.path -PathType Leaf) {
      if ((Get-Hash $f.path) -eq $f.hash) { Remove-Item -LiteralPath $f.path -Force; Write-Host "[REMOVED] $($f.path)" }
      else { Write-Host "[PRESERVED] Modified file: $($f.path)" }
    }
  }
  Remove-Item -LiteralPath $ManifestPath -Force
  Remove-Item -LiteralPath $VersionPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath (Join-Path $Amf 'installed.flag') -Force -ErrorAction SilentlyContinue
  Set-UserPath $false
  foreach ($d in @((Join-Path $Root '.copilot\agents'),(Join-Path $Root '.copilot\context'),(Join-Path $Root '.copilot'),(Join-Path $Root '.agents\skills'),(Join-Path $Root '.agents'))) {
    if ((Test-Path -LiteralPath $d -PathType Container) -and -not (Get-ChildItem -LiteralPath $d -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $d -Force }
  }
  if (Test-Path -LiteralPath $Bin -PathType Container) {
    Get-ChildItem -LiteralPath $Bin -File | Where-Object { $_.Name -in @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1') } | Remove-Item -Force
    if (-not (Get-ChildItem -LiteralPath $Bin -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Bin -Force }
  }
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
    'Version' { if (Test-Path -LiteralPath $VersionPath) { Get-Content -LiteralPath $VersionPath } else { throw 'AMF is not installed.' } }
  }
  exit 0
} catch {
  Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
) { throw 'Legacy AMF manifest contains an invalid entry.' }
      $files += [pscustomobject]@{ path=$parts[0]; hash=$parts[1].ToUpperInvariant() }
    }
    if (-not $files.Count) { throw 'Legacy AMF manifest has no managed files.' }
    $v = '0.0.0'
    if (Test-Path -LiteralPath $VersionPath) { $v = (Get-Content -LiteralPath $VersionPath -Raw).Trim() }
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
  if ($items.Count -eq 0) { throw 'Package contains no managed files.' }
  return $items
}
function Set-UserPath([bool]$Add) {
  if ($SkipPath -or $RootOverride) {
    Write-Host '[PATH] Skipped (isolated test mode).'
    return
  }
  $current = [Environment]::GetEnvironmentVariable('Path','User')
  $parts = @()
  if ($current) { $parts = @($current -split ';' | Where-Object { $_.Trim() }) }
  $normalized = [IO.Path]::GetFullPath($Bin).TrimEnd('\')
  $found = @($parts | Where-Object { try { [IO.Path]::GetFullPath($_.Trim().Trim('"')).TrimEnd('\') -ieq $normalized } catch { $false } }).Count -gt 0
  if ($Add -and -not $found) {
    $parts += $Bin
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI registered in user PATH.'
  } elseif (-not $Add -and $found) {
    $parts = @($parts | Where-Object { try { [IO.Path]::GetFullPath($_.Trim().Trim('"')).TrimEnd('\') -ine $normalized } catch { $true } })
    [Environment]::SetEnvironmentVariable('Path',($parts -join ';'),'User')
    Write-Host '[PATH] AMF CLI entry removed from user PATH.'
  } elseif ($Add) { Write-Host '[PATH] AMF CLI already registered.' }
}
function Invoke-Install([string]$Source) {
  $versionFile = Join-Path $Source 'VERSION'
  if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf)) { throw 'Package VERSION file is missing.' }
  $newVersion = (Get-Content -LiteralPath $versionFile -Raw).Trim()
  if ($newVersion -notmatch '^\d+\.\d+\.\d+([-.][0-9A-Za-z.-]+)?$') { throw "Invalid package version: $newVersion" }
  $old = Read-Manifest
  if ((Test-Path -LiteralPath $Amf) -and -not $old) {
    throw "An existing unrecognized directory was found at '$Amf'. It will not be overwritten."
  }
  if ($old -and [version]$old.version.Split('-')[0] -gt [version]$newVersion.Split('-')[0]) { throw "Refusing downgrade from $($old.version) to $newVersion." }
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
      } else { $conflicts += $f.target; continue }
    }
    $changes += $f
  }
  if ($old -and $old.version -eq $newVersion -and $changes.Count -eq 0) {
    Write-Host "AMF $newVersion is already installed. No files needed updating."
    Set-UserPath $true
    return
  }
  $newMap = @{}
  foreach ($f in $incoming) {
    if ($conflicts -contains $f.target) {
      if ($oldMap.ContainsKey($f.target)) { $newMap[$f.target] = $oldMap[$f.target] }
    } else { $newMap[$f.target] = $f.hash }
  }
  $transaction = Join-Path $env:TEMP ("amf-transaction-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $transaction -Force | Out-Null
  $backups = @{}
  $created = @()
  $manifestBackup = $null
  try {
    foreach ($f in $changes) {
      New-Item -ItemType Directory -Path (Split-Path -Parent $f.target) -Force | Out-Null
      if (Test-Path -LiteralPath $f.target -PathType Leaf) {
        $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
        Copy-Item -LiteralPath $f.target -Destination $backup
        $backups[$f.target] = $backup
      } else { $created += $f.target }
      Copy-Item -LiteralPath $f.source -Destination $f.target -Force
      if ((Get-Hash $f.target) -ne $f.hash) { throw "Post-copy hash mismatch: $($f.target)" }
    }
    New-Item -ItemType Directory -Path $Bin -Force | Out-Null
    $management = @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1')
    foreach ($name in $management) {
      $src = if ($name -eq 'amf.cmd') { Join-Path $Source 'installer\cli\amf.cmd' } else { Join-Path $Source "installer\$name" }
      if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "Management file missing: $src" }
      $dst = Join-Path $Bin $name
      if (Test-Path -LiteralPath $dst -PathType Leaf) {
        $backup = Join-Path $transaction ([guid]::NewGuid().ToString('N'))
        Copy-Item -LiteralPath $dst -Destination $backup
        $backups[$dst] = $backup
      } else { $created += $dst }
      Copy-Item -LiteralPath $src -Destination $dst -Force
    }
    $manifest = [ordered]@{ schema=2; product='Application Modernization Framework'; version=$newVersion; installedAt=(Get-Date).ToString('o'); files=@() }
    foreach ($path in ($newMap.Keys | Sort-Object)) { $manifest.files += [ordered]@{ path=$path; hash=$newMap[$path] } }
    $manifestTemp = Join-Path $transaction 'manifest.json'
    $manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestTemp -Encoding UTF8
    if (Test-Path -LiteralPath $ManifestPath -PathType Leaf) {
      $manifestBackup = Join-Path $transaction 'old-manifest.json'
      Copy-Item -LiteralPath $ManifestPath -Destination $manifestBackup
    }
    Move-Item -LiteralPath $manifestTemp -Destination $ManifestPath -Force
    Set-Content -LiteralPath $VersionPath -Value $newVersion -Encoding ASCII
    Set-Content -LiteralPath (Join-Path $Amf 'installed.flag') -Value 'AMF installed' -Encoding ASCII
    Set-UserPath $true
    Write-Host "AMF $newVersion installed successfully."
    if ($conflicts.Count) {
      Write-Host 'Files preserved due to conflicts:'
      $conflicts | ForEach-Object { Write-Host "  [PRESERVED] $_" }
    }
  } catch {
    foreach ($target in $created) { if (Test-Path -LiteralPath $target -PathType Leaf) { Remove-Item -LiteralPath $target -Force } }
    foreach ($target in $backups.Keys) { Copy-Item -LiteralPath $backups[$target] -Destination $target -Force }
    if ($manifestBackup -and (Test-Path -LiteralPath $manifestBackup)) { Copy-Item -LiteralPath $manifestBackup -Destination $ManifestPath -Force }
    throw "Installation failed; managed file changes were rolled back. $($_.Exception.Message)"
  } finally {
    Remove-Item -LiteralPath $transaction -Recurse -Force -ErrorAction SilentlyContinue
  }
}
function Invoke-DownloadUpdate {
  $work = Join-Path $env:TEMP ("amf-update-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work | Out-Null
  try {
    $zip = Join-Path $work 'package.zip'
    $sum = Join-Path $work 'package.zip.sha256'
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip" -OutFile $zip -UseBasicParsing
    Invoke-WebRequest -Uri "$Base/application-modernization-framework.zip.sha256" -OutFile $sum -UseBasicParsing
    $expected = ((Get-Content -LiteralPath $sum -Raw).Trim() -split '\s+')[0].ToUpperInvariant()
    if ($expected -notmatch '^[A-F0-9]{64}$' -or (Get-Hash $zip) -ne $expected) { throw 'Release ZIP SHA-256 verification failed.' }
    $extract = Join-Path $work 'package'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    Invoke-Install $extract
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
  if ($SkipPath -or $RootOverride) { Write-Host '[INFO] PATH check skipped in isolated test mode.' }
  else {
    $path = [Environment]::GetEnvironmentVariable('Path','User')
    $present = @($path -split ';' | Where-Object { $_.Trim().TrimEnd('\') -ieq $Bin.TrimEnd('\') }).Count -gt 0
    if ($present) { Write-Host '[OK] User PATH contains AMF bin.' } else { Write-Host '[WARNING] User PATH does not contain AMF bin.' }
  }
  foreach ($name in @('amf.cmd','update.cmd','validate.cmd','uninstall.cmd','lifecycle.ps1')) {
    if (Test-Path -LiteralPath (Join-Path $Bin $name)) { Write-Host "[OK] $name" } else { Write-Host "[MISSING] $name" }
  }
}
function Invoke-Uninstall {
  $m = Read-Manifest
  if (-not $m) { throw 'AMF installation manifest not found. Nothing was removed.' }
  $answer = Read-Host "Uninstall AMF $($m.version) and remove unchanged managed files? (Y/N)"
  if ($answer -notmatch '^(Y|YES)$') { Write-Host 'Uninstall cancelled.'; return }
  foreach ($f in $m.files) {
    if (Test-Path -LiteralPath $f.path -PathType Leaf) {
      if ((Get-Hash $f.path) -eq $f.hash) { Remove-Item -LiteralPath $f.path -Force; Write-Host "[REMOVED] $($f.path)" }
      else { Write-Host "[PRESERVED] Modified file: $($f.path)" }
    }
  }
  Remove-Item -LiteralPath $ManifestPath -Force
  Remove-Item -LiteralPath $VersionPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath (Join-Path $Amf 'installed.flag') -Force -ErrorAction SilentlyContinue
  Set-UserPath $false
  foreach ($d in @((Join-Path $Root '.copilot\agents'),(Join-Path $Root '.copilot\context'),(Join-Path $Root '.copilot'),(Join-Path $Root '.agents\skills'),(Join-Path $Root '.agents'))) {
    if ((Test-Path -LiteralPath $d -PathType Container) -and -not (Get-ChildItem -LiteralPath $d -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $d -Force }
  }
  if (Test-Path -LiteralPath $Bin -PathType Container) {
    Get-ChildItem -LiteralPath $Bin -File | Where-Object { $_.Name -in @('install.cmd','validate.cmd','uninstall.cmd','update.cmd','amf.cmd','lifecycle.ps1') } | Remove-Item -Force
    if (-not (Get-ChildItem -LiteralPath $Bin -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $Bin -Force }
  }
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
    'Version' { if (Test-Path -LiteralPath $VersionPath) { Get-Content -LiteralPath $VersionPath } else { throw 'AMF is not installed.' } }
  }
  exit 0
} catch {
  Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
