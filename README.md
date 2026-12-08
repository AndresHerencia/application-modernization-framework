# Application Modernization Framework (AMF)

AMF provides reusable AI-assisted application modernization assets, including agents, skills, context, and GitHub Copilot instructions.

## Install on Windows

Open **CMD** and run this single command:

```bat
curl.exe -fsSL https://raw.githubusercontent.com/AndresHerencia/application-modernization-framework/main/installer/bootstrap.cmd -o "%TEMP%\amf-install.cmd" && call "%TEMP%\amf-install.cmd"
```

The bootstrap script downloads the latest stable GitHub Release assets over HTTPS without Git, GitHub CLI, or GitHub authentication. It verifies the package against the published SHA-256 checksum, extracts it, and invokes `installer\install.cmd`.

**Requirements:** Windows 10/11 with `curl.exe`, `tar.exe`, `powershell.exe`, `robocopy.exe`, and `reg.exe` available. Installation is per-user and does not require administrator privileges.

## Installation scope

Assets are installed into:

- `%USERPROFILE%\.copilot\agents`
- `%USERPROFILE%\.copilot\context`
- `%USERPROFILE%\.agents\skills`
- `%USERPROFILE%\.copilot\copilot-instructions.md`
- `%USERPROFILE%\.amf` (version, manifest, and management commands)

The installer does not overwrite existing agent/context files, skill folders, or a global `copilot-instructions.md`. It also stops if `%USERPROFILE%\.amf` already exists, avoiding a mix of management files from different installations. Review any reported conflict before proceeding; do not delete the entire `.agents` or `.copilot` directory.

## Installed commands

- `amf version`
- `amf validate`
- `amf uninstall`

Open a new CMD window after installation if `amf` is not recognized. The `amf update` command is intentionally disabled in this build; updates are performed by installing a new release after the existing installation has been safely handled.

See [Distribution and installation details](distribution/README-DISTRIBUTION.md).
