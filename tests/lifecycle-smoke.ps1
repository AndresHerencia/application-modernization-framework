$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$lifecycle = Join-Path $repoRoot 'installer\lifecycle.ps1'
# Constrained-language compatibility guard: launchers must invoke scripts with
# the call operator through -Command, not -File (which can dot-source trusted
# scripts into a ConstrainedLanguage host).
foreach ($launcher in @('install.cmd','update.cmd','validate.cmd','uninstall.cmd','cli\amf.cmd')) {
  $launcherPath = Join-Path $repoRoot ('installer\' + $launcher)
  $launcherText = Get-Content -LiteralPath $launcherPath -Raw
  if ($launcherText -match '(?i)\s-File\s') { throw "Launcher still uses -File: $launcher" }
  if ($launcherText -notmatch '(?i)-Command') { throw "Launcher does not use -Command: $launcher" }
}
if ((Get-Content -LiteralPath $lifecycle -Raw) -match '(?im)^\s*Add-Type\b') {
  throw 'Lifecycle script must not use Add-Type in ConstrainedLanguage-compatible mode.'
}
$tokens = $null
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($lifecycle,[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw ("PowerShell parse errors: " + (($errors | ForEach-Object { 'Line ' + $_.Extent.StartLineNumber + ': ' + $_.Message + ' [' + $_.Extent.Text + ']' }) -join '; ')) }

$profile = Join-Path $env:TEMP ("amf ci-" + [guid]::NewGuid().ToString('N'))
$foreignProfile = Join-Path $env:TEMP ("amf-ci-foreign-" + [guid]::NewGuid().ToString('N'))
try {
  New-Item -ItemType Directory -Path $profile -Force | Out-Null
  $installCmd = Join-Path $repoRoot 'installer\install.cmd'
  $installCommand = 'call "' + $installCmd + '" "' + $repoRoot + '" "' + $profile + '" true'
  & cmd.exe /d /c $installCommand
  if ($LASTEXITCODE -ne 0) { throw 'First installation through install.cmd failed.' }

  $manifestPath = Join-Path $profile '.amf\manifest.json'
  if (-not (Test-Path $manifestPath)) { throw 'Manifest was not created.' }
  $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
  if ($manifest.schema -ne 2 -or $manifest.files.Count -lt 6) { throw 'Manifest schema or managed file count is incorrect.' }

  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Validate -RootOverride $profile -SkipPath
  if ($LASTEXITCODE -ne 0) { throw 'Validation failed after install.' }

  # Run lifecycle validation in an explicitly constrained session to catch
  # unsupported .NET and language-mode operations on Windows PowerShell.
  $clmCommand = '$ExecutionContext.SessionState.LanguageMode = ''ConstrainedLanguage''; & ''' + $lifecycle + ''' -Action Validate -RootOverride ''' + $profile + ''' -SkipPath'
  $clmEncoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($clmCommand))
  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand $clmEncoded
  if ($LASTEXITCODE -ne 0) { throw 'Lifecycle validation failed in ConstrainedLanguage mode.' }

  # Exercise install, validate, and uninstall while the PowerShell session is
  # explicitly running in ConstrainedLanguage mode.
  $clmProfile = Join-Path $env:TEMP ("amf-ci-clm-" + [guid]::NewGuid().ToString('N'))
  try {
    $clmInstall = '$ExecutionContext.SessionState.LanguageMode = ''ConstrainedLanguage''; & ''' + $lifecycle + ''' -Action Install -Package ''' + $repoRoot + ''' -RootOverride ''' + $clmProfile + ''' -SkipPath'
    $clmEncoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($clmInstall))
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand $clmEncoded
    if ($LASTEXITCODE -ne 0) { throw 'Install failed in ConstrainedLanguage mode.' }

    $clmValidate = '$ExecutionContext.SessionState.LanguageMode = ''ConstrainedLanguage''; & ''' + $lifecycle + ''' -Action Validate -RootOverride ''' + $clmProfile + ''' -SkipPath'
    $clmEncoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($clmValidate))
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand $clmEncoded
    if ($LASTEXITCODE -ne 0) { throw 'Validation failed in ConstrainedLanguage mode.' }

    $clmDoctor = '$ExecutionContext.SessionState.LanguageMode = ''ConstrainedLanguage''; & ''' + $lifecycle + ''' -Action Doctor -RootOverride ''' + $clmProfile + ''' -SkipPath'
    $clmEncoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($clmDoctor))
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand $clmEncoded
    if ($LASTEXITCODE -ne 0) { throw 'Doctor failed in ConstrainedLanguage mode.' }

    $clmUninstall = '$ExecutionContext.SessionState.LanguageMode = ''ConstrainedLanguage''; & ''' + $lifecycle + ''' -Action Uninstall -RootOverride ''' + $clmProfile + ''' -SkipPath -Force'
    $clmEncoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($clmUninstall))
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand $clmEncoded
    if ($LASTEXITCODE -ne 0) { throw 'Uninstall failed in ConstrainedLanguage mode.' }

    # The detached CMD helper must wait until the launcher chain has exited,
    # then remove all empty AMF-owned directories. Use scalar Test-Path checks
    # rather than collection enumeration so this assertion is CLM-safe.
    Start-Sleep -Seconds 12
    if (Test-Path -LiteralPath (Join-Path $clmProfile '.amf')) { throw 'Deferred cleanup left the .amf directory behind.' }
    if (Test-Path -LiteralPath (Join-Path $clmProfile '.agents')) { throw 'Deferred cleanup left the empty .agents directory behind.' }
    if (Test-Path -LiteralPath (Join-Path $clmProfile '.copilot')) { throw 'Deferred cleanup left the empty .copilot directory behind.' }
  }
  finally {
    Remove-Item -LiteralPath $clmProfile -Recurse -Force -ErrorAction SilentlyContinue
  }

  $env:AMF_ROOT = $profile
  $cliCommand = '"' + (Join-Path $profile '.amf\bin\amf.cmd') + '" version'
  $cliOutput = & cmd.exe /c $cliCommand
  if ($LASTEXITCODE -ne 0 -or ($cliOutput -join '').Trim() -ne (Get-Content (Join-Path $profile '.amf\version.txt') -Raw).Trim()) {
    throw 'AMF CLI version command failed in isolated profile.'
  }
  Remove-Item Env:\AMF_ROOT

  $foreign = Join-Path $profile '.copilot\agents\user-owned-ci-file.txt'
  Set-Content -LiteralPath $foreign -Value 'must remain'
  $foreignSkill = Join-Path $profile '.agents\skills\user-owned-skill\notes.txt'
  New-Item -ItemType Directory -Path (Split-Path -Parent $foreignSkill) -Force | Out-Null
  Set-Content -LiteralPath $foreignSkill -Value 'must remain'
  & cmd.exe /d /c $installCommand
  if ($LASTEXITCODE -ne 0) { throw 'Repeated installation through install.cmd failed.' }
  if ((Get-Content -LiteralPath $foreign -Raw).Trim() -ne 'must remain') { throw 'Installer changed a user-owned file.' }

  $managed = $manifest.files | Where-Object { $_.path -like '*\.copilot\agents\*' } | Select-Object -First 1
  if (-not $managed) { throw 'No managed agent file found for modification test.' }
  Add-Content -LiteralPath $managed.path -Value '# local customization'
  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Validate -RootOverride $profile -SkipPath
  if ($LASTEXITCODE -eq 0) { throw 'Validation should detect a locally modified managed file.' }

  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Uninstall -RootOverride $profile -SkipPath -Force
  if ($LASTEXITCODE -ne 0) { throw 'Isolated uninstall failed.' }
  if (-not (Test-Path -LiteralPath $managed.path)) { throw 'Uninstaller deleted a locally modified managed file.' }
  if (-not (Test-Path -LiteralPath $foreign)) { throw 'Uninstaller deleted an unrelated user-owned file.' }
  if (-not (Test-Path -LiteralPath $foreignSkill)) { throw 'Uninstaller deleted unrelated content nested under .agents.' }

  New-Item -ItemType Directory -Path (Join-Path $foreignProfile '.amf') -Force | Out-Null
  Set-Content -LiteralPath (Join-Path $foreignProfile '.amf\keep.txt') -Value 'foreign'
  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Install -Package $repoRoot -RootOverride $foreignProfile -SkipPath
  if ($LASTEXITCODE -ne 0) { throw 'Installer should coexist with unrelated files in an existing .amf directory.' }
  if ((Get-Content (Join-Path $foreignProfile '.amf\keep.txt') -Raw).Trim() -ne 'foreign') { throw 'Installer changed an unrelated .amf file.' }

  $reservedProfile = Join-Path $env:TEMP ("amf-ci-reserved-" + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path (Join-Path $reservedProfile '.amf') -Force | Out-Null
  Set-Content -LiteralPath (Join-Path $reservedProfile '.amf\version.txt') -Value 'not AMF'
  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Install -Package $repoRoot -RootOverride $reservedProfile -SkipPath
  if ($LASTEXITCODE -eq 0) { throw 'Installer should reject an unrecognized reserved metadata file.' }
  if ((Get-Content (Join-Path $reservedProfile '.amf\version.txt') -Raw).Trim() -ne 'not AMF') { throw 'Installer overwrote unrelated reserved metadata.' }
  Remove-Item -LiteralPath $reservedProfile -Recurse -Force -ErrorAction SilentlyContinue

  # Migrate an installation using the v1 text manifest format.
  $legacyProfile = Join-Path $env:TEMP ("amf-ci-legacy-" + [guid]::NewGuid().ToString('N'))
  try {
    $legacyTargets = @(
      @{ source=(Join-Path $repoRoot '.copilot\agents'); target=(Join-Path $legacyProfile '.copilot\agents') },
      @{ source=(Join-Path $repoRoot '.copilot\context'); target=(Join-Path $legacyProfile '.copilot\context') },
      @{ source=(Join-Path $repoRoot '.agents\skills'); target=(Join-Path $legacyProfile '.agents\skills') },
      @{ source=(Join-Path $repoRoot '.github\copilot-instructions.md'); target=(Join-Path $legacyProfile '.copilot\copilot-instructions.md') }
    )
    $legacyLines = @('AMF-MANIFEST-V1')
    foreach ($mapping in $legacyTargets) {
      if ((Get-Item -LiteralPath $mapping.source).PSIsContainer) {
        Get-ChildItem -LiteralPath $mapping.source -File -Recurse | ForEach-Object {
          $relative = $_.FullName.Substring($mapping.source.TrimEnd('\').Length).TrimStart('\')
          $target = Join-Path $mapping.target $relative
          New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
          Copy-Item -LiteralPath $_.FullName -Destination $target
          $hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
          $legacyLines += ($target + '|' + $hash)
        }
      } else {
        New-Item -ItemType Directory -Path (Split-Path -Parent $mapping.target) -Force | Out-Null
        Copy-Item -LiteralPath $mapping.source -Destination $mapping.target
        $hash = (Get-FileHash -LiteralPath $mapping.target -Algorithm SHA256).Hash
        $legacyLines += ($mapping.target + '|' + $hash)
      }
    }
    $legacyAmf = Join-Path $legacyProfile '.amf'
    New-Item -ItemType Directory -Path $legacyAmf -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $legacyAmf 'manifest.txt') -Value $legacyLines
    Set-Content -LiteralPath (Join-Path $legacyAmf 'version.txt') -Value '9.0.3'
    Set-Content -LiteralPath (Join-Path $legacyAmf 'installed.flag') -Value 'AMF installed'
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Install -Package $repoRoot -RootOverride $legacyProfile -SkipPath
    if ($LASTEXITCODE -ne 0) { throw 'Legacy manifest migration failed.' }
    if (-not (Test-Path (Join-Path $legacyAmf 'manifest.json'))) { throw 'Legacy migration did not create manifest.json.' }
    if (Test-Path (Join-Path $legacyAmf 'manifest.txt')) { throw 'Legacy manifest was not retired after migration.' }
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Validate -RootOverride $legacyProfile -SkipPath
    if ($LASTEXITCODE -ne 0) { throw 'Migrated legacy installation did not validate.' }
  }
  finally {
    Remove-Item -LiteralPath $legacyProfile -Recurse -Force -ErrorAction SilentlyContinue
  }

  # Exercise the stable-release updater against the currently published release.
  $updateProfile = Join-Path $env:TEMP ("amf-ci-update-" + [guid]::NewGuid().ToString('N'))
  try {
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Install -Package $repoRoot -RootOverride $updateProfile -SkipPath
    if ($LASTEXITCODE -ne 0) { throw 'Update test initial installation failed.' }
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Update -RootOverride $updateProfile -SkipPath
    if ($LASTEXITCODE -ne 0) { throw 'Stable release update failed.' }
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Validate -RootOverride $updateProfile -SkipPath
    if ($LASTEXITCODE -ne 0) { throw 'Installation did not validate after stable release update.' }
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Uninstall -RootOverride $updateProfile -SkipPath -Force
    if ($LASTEXITCODE -ne 0) { throw 'Update test uninstall failed.' }
  }
  finally {
    Remove-Item -LiteralPath $updateProfile -Recurse -Force -ErrorAction SilentlyContinue
  }

  # Exercise real HKCU PATH registration on the disposable GitHub Actions runner.
  $pathProfile = Join-Path $env:TEMP ("amf-ci-path-" + [guid]::NewGuid().ToString('N'))
  $savedUserPath = [Environment]::GetEnvironmentVariable('Path','User')
  $expectedSuffix = '\' + (Split-Path $pathProfile -Leaf) + '\.amf\bin'
  try {
    New-Item -ItemType Directory -Path $pathProfile -Force | Out-Null
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Install -Package $repoRoot -RootOverride $pathProfile -AllowPathInTest
    if ($LASTEXITCODE -ne 0) { throw 'PATH test installation failed.' }
    $userPathValue = [Environment]::GetEnvironmentVariable('Path','User')
    $pathEntries = @($userPathValue -split ';' | Where-Object { $_.Trim().TrimEnd('\').EndsWith($expectedSuffix,[StringComparison]::OrdinalIgnoreCase) })
    if ($pathEntries.Count -ne 1) { throw "Installer did not register exactly one AMF PATH entry. Count=$($pathEntries.Count)" }

    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Install -Package $repoRoot -RootOverride $pathProfile -AllowPathInTest
    if ($LASTEXITCODE -ne 0) { throw 'Repeated PATH test installation failed.' }
    $userPathValue = [Environment]::GetEnvironmentVariable('Path','User')
    $pathEntries = @($userPathValue -split ';' | Where-Object { $_.Trim().TrimEnd('\').EndsWith($expectedSuffix,[StringComparison]::OrdinalIgnoreCase) })
    if ($pathEntries.Count -ne 1) { throw 'Repeated install duplicated the AMF PATH entry.' }

    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Uninstall -RootOverride $pathProfile -AllowPathInTest -Force
    if ($LASTEXITCODE -ne 0) { throw 'PATH test uninstall failed.' }
    $userPathValue = [Environment]::GetEnvironmentVariable('Path','User')
    $pathEntries = @($userPathValue -split ';' | Where-Object { $_.Trim().TrimEnd('\').EndsWith($expectedSuffix,[StringComparison]::OrdinalIgnoreCase) })
    if ($pathEntries.Count -ne 0) { throw 'Uninstaller did not remove the AMF PATH entry.' }
  }
  finally {
    [Environment]::SetEnvironmentVariable('Path',$savedUserPath,'User')
    Remove-Item -LiteralPath $pathProfile -Recurse -Force -ErrorAction SilentlyContinue
  }

  Write-Host 'AMF lifecycle smoke tests passed.'
}
finally {
  Remove-Item Env:\AMF_ROOT -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $profile -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $foreignProfile -Recurse -Force -ErrorAction SilentlyContinue
}
exit 0
