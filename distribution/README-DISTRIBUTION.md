# AMF distribution and release procedure

## Runtime prerequisites

The end-user installation target is Windows 10/11. The following built-in utilities must be available on `PATH`:

- `curl.exe` — downloads the public release assets over HTTPS
- `tar.exe` — extracts the ZIP package
- `powershell.exe` — calculates SHA-256 hashes using `Get-FileHash`
- `robocopy.exe` — copies skill directories
- `reg.exe` — adds the per-user AMF command directory to the user PATH

Git, GitHub CLI, Git installation, administrator privileges, and GitHub authentication are not required for end-user installation.

## Bootstrap flow

The documented one-line command downloads `installer/bootstrap.cmd` from the public `main` branch. Bootstrap then:

1. Downloads `application-modernization-framework.zip` and `application-modernization-framework.zip.sha256` from the latest GitHub Release.
2. Verifies the ZIP's SHA-256 checksum before extraction.
3. Extracts the package with Windows `tar.exe`.
4. Checks for the required package entry points and calls `installer/install.cmd`.
5. Removes its temporary working directory and returns the installer's exit code.

The latest GitHub Release must contain these exact asset names:

- `application-modernization-framework.zip`
- `application-modernization-framework.zip.sha256`

The checksum file contains the 64-character SHA-256 value as its first token.

## Build release assets

From a Windows CMD session at the repository root, run:

```bat
distribution\package.cmd
```

The script stages `.agents`, `.copilot`, `.github`, `installer`, and `VERSION`, then creates three files under `distribution\artifacts`:

- `application-modernization-framework-v{VERSION}.zip` — versioned archive for traceability
- `application-modernization-framework.zip` — stable asset consumed by bootstrap
- `application-modernization-framework.zip.sha256` — checksum consumed by bootstrap

For each GitHub Release, upload the stable ZIP and its checksum file. The versioned ZIP may also be uploaded as a traceable release asset. Publish the release only after verifying the generated ZIP and checksum and completing an end-to-end installation test.

## Installation scope and safety

Installation is per Windows user and does not require administrator privileges. Assets are installed under `%USERPROFILE%\.copilot`, `%USERPROFILE%\.agents`, and `%USERPROFILE%\.amf`.

- Existing agent/context files, skill directories, or global Copilot instructions cause a conflict; they are not overwritten or merged.
- An existing `%USERPROFILE%\.amf` management directory also causes the installer to stop rather than mix installation metadata.
- The manifest records each managed file path and SHA-256 hash.
- Validation checks all registered files against their recorded hashes.
- Uninstall removes only unchanged registered files and preserves modified files.
- `amf update` remains intentionally disabled; no in-place update or overwrite behavior is advertised.

## Acceptance evidence

The Windows acceptance test for package version 9.0.3 passed: package checksum, extraction, isolated installation, version reporting, validation of all nine managed files (including all three skills), duplicate-install protection, and safe uninstall behavior. The test preserved modified files and did not change the real user profile or user PATH.
