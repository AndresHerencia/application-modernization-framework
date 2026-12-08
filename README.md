# Application Modernization Framework

**Version:** 9.0.0  
**Framework Java target:** Java 21 LTS

Reusable Optare capabilities for AI-assisted Java modernization with GitHub Copilot and OpenSpec.

## Standard developer request
`openspec-propose actualizar aplicacion java segun el framework de modernizacion de aplicaciones`

This is sufficient to prepare the OpenSpec proposal. Java 21 LTS is the framework-defined target; the developer does not need to specify it or select agents/skills.

Proposal is planning-only: inspect the application and create/update OpenSpec planning artifacts. Do not modify source, build files, dependencies or runtime configuration during proposal. Implementation requires approval under OpenSpec and governance rules.

## Target policy
Java 21 LTS is defined in `.copilot/agents/amf-java-modernization.agent.md` and reinforced in context and skills. If already at Java 21, do not manufacture work. If already targeting a higher version or an authoritative constraint conflicts, document and request a decision rather than silently downgrade. A deliberate target change must update agent, context, skills, reviewer and README together.

## Minimum Viable Modernization
Apply the smallest technically justified changes required to achieve Java 21 while preserving existing functional behavior.

Classify every change:
1. **Required** — necessary for Java 21 or a verified blocker.
2. **Justified but optional** — independently valuable but not required; exclude from default scope unless separately approved.
3. **Unjustified / out of scope** — unsupported or expands scope without approval; exclude.

Do not upgrade dependencies, plugins, frameworks or build tools simply because newer versions exist. Establish whether current versions support Java 21 first. Upgrade only for verified incompatibility, substantiated security/lifecycle issue or explicit approved requirement; prefer the smallest compatible change.

## Operating model
- OpenSpec owns lifecycle and artifacts.
- Copilot executes; AMF provides reusable agents, skills, context and technical policy.
- Each application has its own repository, application-specific context and OpenSpec artifacts.
- This central repository contains reusable framework assets, not application source or per-application changes.
- Do not create a parallel orchestrator or duplicate OpenSpec artifacts.

## Repository structure
```text
.copilot/
  agents/
  context/
.agents/
  skills/
.github/
  copilot-instructions.md
```

## Included capabilities
**Agents**
- `amf-java-modernization`: Java 21 target, baseline-first analysis, minimum-scope planning and authorized modernization.
- `amf-modernization-reviewer`: independent, read-only review of scope, compatibility, behavior and evidence.

**Skills**
- `amf-application-analysis`: evidence-based application and technology baseline.
- `amf-java-modernization`: Java 21 procedure and dependency controls.
- `amf-modernization-validation`: baseline, regression and post-change validation.

**Context**
- `modernization-principles.md`: Minimum Viable Modernization and change classification.
- `java-standards.md`: Java 21 target, compatibility and dependency standards.
- `modernization-governance.md`: OpenSpec, approvals, evidence and scope governance.

## Setup
1. Clone this repository or obtain a versioned release.
2. Install and initialize OpenSpec in each application repository.
3. Install agents to `%USERPROFILE%\.copilot\agents\`, skills to `%USERPROFILE%\.agents\skills\`, and context to `%USERPROFILE%\.copilot\context\`.
   - Copy `.copilot/agents/*.agent.md` to `%USERPROFILE%\.copilot\agents\`.
   - Copy `.agents/skills/` preserving skill folders to `%USERPROFILE%\.agents\skills\`.
   - Copy `.copilot/context/*.md` to `%USERPROFILE%\.copilot\context\`.
4. Keep user-level installed assets synchronized with this versioned source.
5. Verify OpenSpec skill discovery and Copilot agent/skill recognition. Do not assume delegation unless runtime confirms it.

The agent and skill user-level paths above were validated in the current Windows Copilot CLI setup. Verify context access in the target runtime.

## Application repository boundary
Application repositories own source code, application-specific instructions/context, `openspec/config.yaml`, `openspec/specs/` and `openspec/changes/`. Do not store application workspaces or per-app OpenSpec changes here.

## Documentation discipline
Do not generate standalone reports by default. Prefer OpenSpec artifacts and keep supplementary outputs proportionate to risk and governance.
