# AMF distribution rebuild

## One-command bootstrap from GitHub

Prerequisites: Windows 11, GitHub CLI installed, and `gh auth login` completed for the private repository.

From PowerShell, run this command. It uses `cmd.exe` for raw byte redirection, avoiding PowerShell text re-encoding of the downloaded CMD file:

```powershell
cmd.exe /d /c 'gh api repos/AndresHerencia/application-modernization-framework/contents/installer/bootstrap.cmd?ref=main -H "Accept: application/vnd.github.raw" > "%TEMP%\\amf-bootstrap.cmd" && call "%TEMP%\\amf-bootstrap.cmd"'
```

The bootstrap CMD downloads the latest stable release ZIP, extracts it, and runs the installer contained in that package. No remote PowerShell script is evaluated.

## Package creation

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\\distribution\\package.ps1
```

## Scope and compatibility

- PowerShell installer avoids explicit `[pscustomobject]`, `[guid]`, `[IO.File]`, `[Convert]`, `[Environment]`, and `[regex]` method calls.
- File operations and hashing use PowerShell cmdlets; user PATH is updated through `reg.exe` while preserving the existing value.
- `amf` initially supports `version`, `validate`, and `uninstall`. Update is intentionally withheld until the target endpoint accepts the base install.
- This is a compatibility-oriented redesign, not certified under corporate ConstrainedLanguage until the single end-to-end acceptance test succeeds.
