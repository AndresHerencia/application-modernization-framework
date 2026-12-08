# AMF distribution (CMD-only target runtime)

## Prerequisites
- Windows 11
- GitHub CLI (`gh`) installed
- `gh auth login` completed for the private repository
- Windows `tar.exe`, `robocopy.exe`, `certutil.exe`, and `reg.exe` (included with supported Windows versions)

## Bootstrap
Run `installer\bootstrap.cmd`. It downloads the latest stable GitHub Release ZIP and invokes the package's `install.cmd`. No PowerShell script is run on the target endpoint.

## Package creation
Run `distribution\package.cmd` from a Windows command prompt or PowerShell.

## Commands after installation
- `amf version`
- `amf validate`
- `amf uninstall`
- `amf update` (intentionally disabled in this build)

## Safety boundaries
- Existing agent/context files and skill directories cause a conflict; they are not overwritten.
- Existing global `copilot-instructions.md` causes a conflict; it is not merged or overwritten.
- The manifest records each installed file path and SHA-256 hash.
- Uninstall removes only unchanged registered files and preserves modified files.
- Update is deliberately disabled rather than implementing an unsafe overwrite/rollback path.

This package is designed to remove the PowerShell execution dependency from installation. It has not been executed on the target corporate endpoint; one end-to-end acceptance run is still required before publishing a new stable Release.
