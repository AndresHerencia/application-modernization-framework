# Application Modernization Framework

## Developer experience
Standard request:
`openspec-propose actualizar aplicacion java segun el framework de modernizacion de aplicaciones`

This is sufficient to prepare an OpenSpec proposal. The developer does not specify Java target or select agents/skills.

## Framework target
- **Java 21 LTS** is the framework target, specified in `.copilot/agents/amf-java-modernization.agent.md`.
- Apply Java 21 automatically for the standard request.
- If already on Java 21, do not manufacture work. If above Java 21 or an authoritative constraint conflicts, document and request a decision; never silently downgrade.
- Any target change must be synchronized across agent, context, skills, reviewer and README.

## Operating model
- OpenSpec owns lifecycle and artifacts; Copilot executes; AMF provides reusable knowledge and capabilities.
- Keep workflow OpenSpec-first. Do not create a parallel orchestrator or duplicate OpenSpec artifacts.
- Each application has its own repository and OpenSpec changes. This repository contains no application source or per-app changes.

## Framework capabilities
- Use `amf-java-modernization` for Java modernization and `amf-modernization-reviewer` for independent review when delegation is supported.
- Apply skills from `.agents/skills/` and relevant context from `.copilot/context/`.
- If runtime cannot delegate, continue with active agent and applicable skills/instructions.
- Never claim agent delegation/model use unless runtime confirms it.

## OpenSpec workflow
- For the standard request, invoke the installed OpenSpec proposal workflow; do not invent or replace OpenSpec commands/skills.
- Proposal stage is planning only: inspect application and create/update OpenSpec planning artifacts. Do not edit source/build/dependency/runtime files.
- Set target Java 21 from the framework agent definition without asking.
- Follow installed OpenSpec profile for design/spec artifacts and no-spec changes.
- Use OpenSpec skills under `.agents/skills/openspec-*` without editing them. Keep AMF skills separately named.

## Execution behavior
- Establish baseline before proposing transformations.
- Apply Minimum Viable Modernization: only technically necessary changes enter default tasks.
- Do not upgrade dependencies/plugins/frameworks merely because newer versions exist; require compatibility, security, lifecycle or explicit-requirement evidence.
- Separate optional improvements and exclude them unless approved.
- Preserve behavior and security controls. Follow `modernization-governance.md`.
- Keep work proportionate and report only actions/validation actually performed.

## Context loading
Source context lives in `.copilot/context/` and is installed at `~/.copilot/context/`. Keep installed copies synchronized with the versioned source.
