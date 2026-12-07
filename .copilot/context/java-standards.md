# Java Modernization Standards

## Scope
This is a conservative technical baseline, not a corporate coding standard or a mandate to adopt a particular Java release, framework, application server or cloud.

## Required analysis
- Identify declared and effective Java versions, compiler/toolchain settings and build plugins.
- Inspect Maven or Gradle configuration, dependency management, BOMs and transitive dependencies.
- Identify framework, application-server and library compatibility constraints.
- Inspect deployment descriptors, resource lookups, JDBC/JMS usage and vendor-specific APIs where present.
- Review test coverage and available baseline evidence before changing runtime or dependencies.

## Change controls
- Select target versions only from an approved requirement or decision.
- Validate compatibility using authoritative vendor documentation and project evidence.
- Preserve public interfaces, serialization formats, transaction behavior, security controls and business logic unless explicitly changed.
- Avoid opportunistic dependency upgrades unrelated to the active modernization objective.
- Keep changes small enough to review and validate independently.
- Record unresolved compatibility questions rather than inventing answers.
