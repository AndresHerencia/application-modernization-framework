$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$lifecycle = Join-Path $repoRoot 'installer\lifecycle.ps1'
$tokens = $null
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($lifecycle,[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw ("PowerShell parse errors: " + (($errors | ForEach-Object Message) -join '; ')) }

$profile = Join-Path $env:TEMP ("amf-ci-" + [guid]::NewGuid().ToString('N'))
$foreignProfile = Join-Path $env:TEMP ("amf-ci-foreign-" + [guid]::NewGuid().ToString('N'))
try {
  New-Item -ItemType Directory -Path $profile -Force | Out-Null
  $installArgs = @('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass','-File',$lifecycle,'-Action','Install','-Package',$repoRoot,'-RootOverride',$profile,'-SkipPath')
  & powershell.exe @installArgs
  if ($LASTEXITCODE -ne 0) { throw 'First installation failed.' }

  $manifestPath = Join-Path $profile '.amf\manifest.json'
  if (-not (Test-Path $manifestPath)) { throw 'Manifest was not created.' }
  $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
  if ($manifest.schema -ne 2 -or $manifest.files.Count -lt 6) { throw 'Manifest schema or managed file count is incorrect.' }

  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Validate -RootOverride $profile -SkipPath
  if ($LASTEXITCODE -ne 0) { throw 'Validation failed after install.' }

  $env:AMF_ROOT = $profile
  $cliCommand = '"' + (Join-Path $profile '.amf\bin\amf.cmd') + '" version'
  $cliOutput = & cmd.exe /c $cliCommand
  if ($LASTEXITCODE -ne 0 -or ($cliOutput -join '').Trim() -ne (Get-Content (Join-Path $profile '.amf\version.txt') -Raw).Trim()) {
    throw 'AMF CLI version command failed in isolated profile.'
  }
  Remove-Item Env:\AMF_ROOT

  $foreign = Join-Path $profile '.copilot\agents\user-owned-ci-file.txt'
  Set-Content -LiteralPath $foreign -Value 'must remain'
  & powershell.exe @installArgs
  if ($LASTEXITCODE -ne 0) { throw 'Repeated installation failed.' }
  if ((Get-Content -LiteralPath $foreign -Raw).Trim() -ne 'must remain') { throw 'Installer changed a user-owned file.' }

  $managed = $manifest.files | Where-Object { $_.path -like '*\.copilot\agents\*' } | Select-Object -First 1
  if (-not $managed) { throw 'No managed agent file found for modification test.' }
  Add-Content -LiteralPath $managed.path -Value '# local customization'
  & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $lifecycle -Action Validate -RootOverride $profile -SkipPath
  if ($LASTEXITCODE -eq 0) { throw 'Validation should detect a locally modified managed file.' }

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

  Write-Host 'AMF lifecycle smoke tests passed.'
}
finally {
  Remove-Item Env:\AMF_ROOT -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $profile -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $foreignProfile -Recurse -Force -ErrorAction SilentlyContinue
}
