# Java Modernization Standards

## Framework target
- **Default and authoritative framework target: Java 21 LTS.**
- The target is defined in `.copilot/agents/amf-java-modernization.agent.md`. A standard AMF modernization proposal implicitly selects Java 21; do not ask the developer to choose it.
- If already targeting Java 21, do not manufacture a version change.
- If already targeting a version higher than Java 21, or an authoritative constraint conflicts, document the conflict and request a decision; never downgrade silently.
- A deliberate target change must be synchronized across agent, context, skills, reviewer and README.

## Version evidence
Distinguish compiler source/target/release, build toolchain JDK, local build JDK, test/runtime JDK and deployment JDK. Never infer production runtime from source declarations alone.

## Required analysis
Inspect Java declarations, toolchains, Maven/Gradle wrappers and plugins, BOMs, direct/transitive dependencies, frameworks, application servers, deployment descriptors, JDBC/JMS/vendor APIs and tests.

## Compatibility and dependency policy
- First determine whether existing plugins, frameworks and dependencies support Java 21.
- Do not upgrade merely because a newer release exists.
- Upgrade only for demonstrated Java 21 incompatibility or a substantiated security/lifecycle/explicit requirement.
- Select the smallest compatible version change; avoid unrelated major migrations.
- Verify versions, supported Java releases, release notes and advisories from authoritative sources when available; state evidence gaps.
- Keep vulnerability remediation and dependency currency separate unless approved.

## Behavior preservation
Preserve public interfaces, serialization, transactions, security, error handling, API contracts and business logic unless explicitly changed. A testability seam is a separate design decision and does not justify a library migration. Add regression tests for affected behavior; test count is not coverage quality.

## Decision record
For every proposed plugin/dependency/framework/source migration, record current/proposed version, necessity, evidence, alternatives (including retaining current version), API/behavior risks, regression validation and required/optional/out-of-scope classification.
