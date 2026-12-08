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
