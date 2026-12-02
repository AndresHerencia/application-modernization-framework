---
name: dependency-upgrade
description: Plan and apply approved dependency upgrades with compatibility and regression controls.
---

# Dependency Upgrade

## Preconditions
Require explicit authorization, named dependencies or approved upgrade scope, target versions/policy, baseline and permitted files.

## Instructions
- Trace dependency management, transitive paths and compatibility constraints.
- Verify target versions from approved sources or supplied policy; do not fabricate latest versions.
- Prefer minimal, incremental changes.
- Review release notes/security advisories when available.
- Execute authorized build/tests and inspect API or behavior changes.
- Record dependencies deliberately not upgraded and why.

## Output
Before/after versions, rationale, dependency path, files changed, validation evidence and residual risks.
