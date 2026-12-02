---
name: java-version-upgrade
description: Assess and execute an explicitly approved Java version upgrade with build and test evidence.
---

# Java Version Upgrade

## Preconditions
Require explicit authorization, current Java version, target Java version, permitted file scope, branch/worktree baseline and approved validation commands. If the target is unknown, stop and ask.

## Instructions
- Inspect compiler release/source/target, toolchain, Maven/Gradle plugins, framework compatibility and dependencies.
- Identify source/API incompatibilities and build-tool requirements.
- Propose a minimal change plan before editing.
- Apply only approved version-related changes.
- Run approved compilation and tests; compare against baseline.
- Review complete diff and report residual risks.

## Guardrails
No target-version guessing, unrelated dependency upgrades, semantic changes, external service calls, commits or pushes without separate approval.
