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

## Java Build and Runtime Compatibility

The Java compiler target and the JDK executing the build are different
concerns and must be validated independently.

For Java 21 modernization:

- Configure Maven with `maven.compiler.release=21`.
- Use JDK 21 as the standard build and test runtime.
- Verify the effective JDK using `mvn -version`.
- Do not infer Maven's runtime JDK from `java -version`.
- A newer JDK may compile code targeting Java 21 through `--release 21`,
  but this does not replace validation on the target JDK.

Build validation must distinguish:

1. Compiler target: Java 21.
2. Maven execution JDK: JDK 21.
3. Test execution JDK: JDK 21.
4. Deployment runtime: Java 21, independently confirmed.