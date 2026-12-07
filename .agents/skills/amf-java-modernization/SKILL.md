---
name: amf-java-modernization
description: Plan and implement approved Java runtime, language, build and dependency modernization with compatibility and behavior-preservation controls.
---

# Java Modernization

Use this skill for Java modernization changes represented by an approved OpenSpec change.

## Operating rules

- Read the active OpenSpec change proposal, design, specs and tasks before editing.
- Confirm target Java/runtime and dependency versions from an explicit requirement or approved decision; never guess.
- Inspect build descriptors, toolchains, plugins, framework and application-server compatibility.
- Make the smallest coherent change set and preserve existing behavior.
- Do not modify authentication, database schemas, infrastructure or deployment architecture unless explicitly in scope.
- Execute only authorized build/test commands; report commands and actual results.
- Update OpenSpec tasks/specs when implementation reveals a material deviation.
- Do not commit, push, merge or deploy without explicit authorization.


## Reused technical procedures

### Consolidated source capability: `java-version-upgrade`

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

---

### Consolidated source capability: `dependency-upgrade`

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
