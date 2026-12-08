---
name: amf-modernization-validation
description: Establishes baseline and post-change build, test, regression and security evidence for minimum-scope Java 21 modernization.
---

# Modernization Validation

## Operating rules
- Derive acceptance criteria from approved OpenSpec change and framework target Java 21.
- Establish baseline commit, working-tree state, build/test status and environment before comparison.
- Distinguish compiler release, toolchain JDK, local build JDK and deployment runtime.
- Validate the minimum required change set; do not expand scope to make unrelated checks pass.
- Distinguish planned checks from commands actually executed.
- Execute only authorized commands safe for the target environment.
- Classify failures as code, test, dependency, environment or infrastructure only when evidence supports it.
- Never claim a check passed unless it actually ran and passed.
- Compare observable behavior where APIs, serialization, errors, transactions, security or CLI output may be affected.
- Record residual risks, unavailable checks and limitations in OpenSpec.

## Regression strategy
- Prefer repeatable tests independent of live external services.
- Compare baseline and candidate under equivalent toolchains where feasible.
- Test changed behavior and critical unchanged behavior; test count is not coverage quality.
- A mocked HTTP/client seam validates application logic, not real client-library integration.
- Validate dependency/plugin changes independently and inspect API/behavior impact.

### Java Toolchain Validation Criteria

For a Java 21 modernization, validation must demonstrate:

- [ ] `java -version` reports JDK 21.
- [ ] `mvn -version` reports JDK 21.
- [ ] Maven compilation uses `release 21`.
- [ ] Maven tests execute successfully under JDK 21.
- [ ] `mvn clean verify` completes successfully.
- [ ] The deployment runtime is independently confirmed as Java 21.

If Maven executes under a different JDK, the build may provide
compiler compatibility evidence, but it must not be reported as
complete Java 21 runtime validation.

The validation report must explicitly identify:
- Compiler target.
- Maven runtime JDK.
- Test execution JDK.
- Build and test results.
- Deployment runtime verification status.