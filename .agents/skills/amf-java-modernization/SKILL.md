---
name: amf-java-modernization
description: Plans and implements Java modernization to the framework-defined Java 21 target with baseline-first compatibility analysis, minimum-change decisions and behavior preservation.
---

# Java Modernization

## Target policy
- Framework target: **Java 21 LTS**, authoritatively defined in `.copilot/agents/amf-java-modernization.agent.md`.
- A standard AMF OpenSpec proposal implicitly selects Java 21. Do not ask the developer to choose.
- Detect source version and distinguish compiler settings, toolchain, local build JDK and deployment runtime.
- If already on Java 21, avoid unnecessary version changes. If above Java 21 or an authoritative constraint conflicts, document and request a decision; never downgrade silently.

## Procedure
1. Read active OpenSpec artifacts and relevant AMF principles, Java standards and governance.
2. Establish repository baseline, build configuration, dependencies/plugins, tests and validation evidence.
3. Determine the minimum changes required for Java 21.
4. Establish whether existing plugins/frameworks/dependencies already support Java 21 before proposing upgrades.
5. Classify each change as required, justified-but-optional or unjustified/out-of-scope.
6. Keep optional work out of default implementation scope.
7. Define regression checks for behavior that must remain stable.
8. Implement approved tasks incrementally and review the complete diff.

## Dependency and plugin controls
Do not upgrade merely because newer versions exist. Require verified Java 21 incompatibility, a substantiated security/lifecycle issue or an explicit requirement. Prefer the smallest compatible change. Do not combine Java uplift with unrelated major API migrations. Keep dependency currency and vulnerability remediation separate unless approved.

## OpenSpec behavior
During `openspec-propose`, inspect and plan only; do not modify application source/build/runtime files. Set Java 21 in proposal/design/tasks without asking. Follow installed OpenSpec profile for artifacts and no-spec changes. Mark tasks complete only with evidence.

## Guardrails
Preserve behavior, public contracts and security controls. Do not change authentication, schemas, infrastructure or deployment architecture unless in scope. Run only authorized validation commands. No commit/push/merge/deploy without explicit authorization.

### Build Environment Verification

Before running Maven:

1. Run `java -version`.
2. Run `mvn -version`.
3. Verify the JDK reported by Maven matches the target JDK.
4. If they differ, stop the standard validation workflow and report
   the mismatch.
5. Do not claim target-runtime validation based only on a successful
   Maven compilation using a different JDK.

For Java 21, the expected Maven runtime is JDK 21.

Do not change application dependencies, Maven plugins, or source code
to compensate for a local JAVA_HOME or PATH configuration mismatch.