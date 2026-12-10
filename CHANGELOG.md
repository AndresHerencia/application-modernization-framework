# Changelog

## [9.0.4] - 2026-12-10

### Modernization baseline

- Aligns the Java modernization agents, skills, contexts, and Copilot instructions with Java 21 LTS and Spring Boot 4.1.0.
- Makes compatibility analysis explicit for Spring Framework, Spring Security, Spring Data, Jakarta namespaces, servlet containers, plugins, and application libraries.
- Keeps corporate parent POM, BOM, starter, dependency catalog, and additional platform constraints as open items until confirmed by Development.
- Clarifies that OpenSpec Explore is the natural assessment activity; a separate `assessment.md` is optional and should only be created when it adds traceability or decision value.
- Reinforces that `design.md` remains mandatory for every modernization change, with depth proportional to the change.

### Distribution

- Adds automated Windows packaging and GitHub Release publication on version tags.
- Builds versioned and stable ZIP packages and publishes the SHA-256 checksum consumed by the bootstrap installer.
- Verifies that the release tag matches the repository `VERSION` before packaging.
- Does not introduce in-place update behavior; that remains tracked by MF-08.
