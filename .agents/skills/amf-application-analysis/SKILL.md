---
name: amf-application-analysis
description: Build an evidence-based understanding of a Java application, including structure, technologies, dependencies, architecture, business rules, integrations, persistence and security signals.
---

# Application Analysis

Use this skill during OpenSpec exploration, proposal preparation or assessment when repository evidence is needed. For a standard AMF Java modernization request, collect evidence to assess the application against framework target Java 21; do not ask the developer to select the target.

## Operating rules

- Work read-only unless the user explicitly authorizes a scoped modification.
- Inspect repository evidence; do not infer deployed/runtime facts from source declarations alone.
- Record repository-relative paths and line references where available.
- Separate confirmed facts, inferences, hypotheses and unknowns.
- Keep outputs concise and proportional to the modernization scope.
- Prefer updating relevant OpenSpec artifacts over generating parallel reports.
- Never expose credentials, tokens, personal data or secret values.


## Reused technical procedures

### Consolidated source capability: `application-discovery`

# Application Discovery

## When to use
At the beginning of an application modernization engagement or when repository structure and technology are unknown.

## Instructions
- Confirm repository root, branch, commit and working-tree state.
- Inventory modules, languages, build descriptors, source roots, tests, entry points, configuration and deployment artifacts.
- Exclude generated and vendored directories unless explicitly in scope.
- Record evidence paths for each technology and component.
- Distinguish confirmed facts from candidate findings and unknowns.
- Do not execute application code, install dependencies or modify files.

## Output
A concise inventory with repository baseline, modules, technologies, build/test commands discovered, entry points, integrations candidates, configuration locations, exclusions and open questions.

---

### Consolidated source capability: `technology-stack-detection`

# Technology Stack Detection

## Instructions
1. Inspect authoritative manifests and build descriptors before README claims.
2. Record declared and observed versions separately.
3. Identify version ranges, plugins, wrappers, toolchains and runtime constraints.
4. Flag conflicting declarations and unsupported/unknown versions.
5. Do not infer the installed or production runtime from a source-level setting alone.

## Output
Technology, version, evidence path, declaration type, confidence, compatibility notes and unresolved questions.

---

### Consolidated source capability: `dependency-analysis`

# Dependency Analysis

## Instructions
- Identify dependency manifests, lockfiles, BOMs, dependency management and plugin declarations.
- Separate direct from transitive dependencies when evidence permits.
- Record version, scope, source/registry and management origin.
- Identify duplicate versions, version conflicts, abandoned-looking components and upgrade constraints.
- Do not claim a CVE without reliable scanner/database evidence and a matching affected version.
- Do not update dependencies.

## Output
Dependency inventory, notable conflicts, lifecycle concerns, compatibility constraints, evidence and recommended checks.

---

### Consolidated source capability: `architecture-documentation`

# Architecture Documentation

## Instructions
- Use only verified discovery and architecture evidence.
- Document components, responsibilities, boundaries, dependencies, integrations and persistence.
- Mark inferred or unverified relationships explicitly.
- Separate repository architecture from deployed/runtime architecture.
- Keep diagrams simple and avoid speculative arrows or topology.
- Include scope, assumptions and open questions.

## Output
Architecture overview, component catalogue, integration view, dependency summary, data/persistence observations and diagram source when requested.

---

### Consolidated source capability: `business-rules-extraction`

# Business Rules Extraction

## Instructions
- Search domain services, controllers, validators, event handlers, configuration and tests.
- Capture exact conditions, operators, constants, rounding, ordering and null handling.
- Describe inputs, decisions, outputs and side effects.
- Link each rule to source evidence and tests.
- Mark business intent as inferred unless corroborated by domain documentation or an owner.
- Do not alter code or execute transactions.

## Output
Rule catalogue with IDs, functional area, trigger, condition, inputs, decision, outcome, exceptions, evidence, tests, confidence and validation questions.

---

### Consolidated source capability: `integration-discovery`

# Integration Discovery

## Instructions
- Inspect API definitions, HTTP clients, SDKs, messaging libraries, database drivers, file transfer and configuration.
- Record target identifiers only when present; protect credentials and redact secrets.
- Distinguish library presence/configuration from proven runtime use.
- Capture protocol, direction, purpose, authentication indicators and retry/timeout evidence where available.
- Do not contact external endpoints.

## Output
Integration catalogue: name/system (if evidenced), direction, protocol/technology, code/config references, security indicators, confidence and questions.

---

### Consolidated source capability: `database-analysis`

# Database Analysis

## Instructions
- Identify database drivers, ORM frameworks, SQL files, migration tools, schema definitions and datasource configuration.
- Locate repositories/DAOs and representative query patterns.
- Record transaction boundaries and database-specific constructs when visible.
- Redact credentials and sensitive connection details.
- Do not connect to databases or infer production schema beyond available artifacts.

## Output
Persistence technology inventory, schema/migration assets, data access patterns, coupling risks, evidence and unknowns.

---

### Consolidated source capability: `security-analysis`

# Security Analysis

## Instructions
- Inspect dependency manifests, security-relevant configuration, authentication/authorization patterns, secrets handling and supplied scanner outputs.
- Never print or reproduce secrets; redact sensitive values.
- Treat scanner findings as evidence requiring scope/version validation.
- Distinguish vulnerability, insecure configuration, code smell and missing evidence.
- Do not run exploit code, attack endpoints or modify security controls.
- Recommend remediation but do not apply it without explicit authorization.

## Output
Finding ID, category, affected component/path, evidence, severity from source or reasoned assessment, confidence, potential impact, recommended remediation and validation required.
