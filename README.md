# AMF installer/distribution replacement

Replace only the repository folders `installer/` and `distribution/` with the folders in this archive. Do not replace `.agents/`, `.copilot/`, `.github/`, `VERSION`, or application assets.

Bootstrap from a local clone:
`installer\bootstrap.cmd`

Package from a Windows machine:
`distribution\package.cmd`

The target installer is CMD-only. It does not execute PowerShell. Existing global Copilot instructions are treated as a conflict and are not modified. `update` is deliberately disabled in this build; do not advertise it as supported.

Important limitation: this is a design-level CMD implementation and has not been run against the user's corporate endpoint. Validate once in the target environment before creating a new GitHub Release.
