# Application Modernization Framework

Reusable Optare capabilities for AI-assisted Java application modernization with GitHub Copilot and OpenSpec.

## Operating model

- This repository is the version-controlled source for reusable Copilot agents, skills, context and instructions. The active user-level installation is maintained separately in the Copilot profile.
- Each application has its own repository with source code, application-specific context and OpenSpec artifacts.
- OpenSpec owns the modernization lifecycle; GitHub Copilot executes the work; this framework provides reusable Optare knowledge.
- Developers follow the OpenSpec workflow. Framework agents and skills should be used transparently where the Copilot runtime supports them.

## Repository structure

```text
.copilot/
  agents/                  # Custom Copilot agents
  context/                 # Reusable principles, Java standards and governance
.agents/
  skills/                  # Reusable modernization skills
.github/
  copilot-instructions.md  # Repository-wide Copilot instructions
```

## Included capabilities

### Agents
- `amf-java-modernization`: specialist Java application analysis and authorized modernization.
- `amf-modernization-reviewer`: independent, read-only review of proposed or completed changes.

### Skills
- `amf-application-analysis`: understand the application and establish evidence.
- `amf-java-modernization`: Java, runtime, build and dependency modernization procedures.
- `amf-modernization-validation`: risk-based validation and regression evidence.

### Context
- `modernization-principles.md`: general modernization principles.
- `java-standards.md`: Java-specific technical guardrails.
- `modernization-governance.md`: authorization, evidence and governance requirements.

## Setup

1. Clone this repository or obtain a versioned release.
2. Install and initialize OpenSpec in each application repository using the intended CLI/client.
3. Install the agents in `~/.copilot/agents/`, the skills in `~/.agents/skills/`, and the context files in `~/.copilot/context/`. In the current Windows setup, these are under `%USERPROFILE%\.copilot\agents`, `%USERPROFILE%\.agents\skills` and `%USERPROFILE%\.copilot\context`.
   - Copy `.copilot/agents/*.agent.md` to `%USERPROFILE%\.copilot\agents\`.
   - Copy `.agents/skills/` to `%USERPROFILE%\.agents\skills\` (preserve each skill folder).
   - Copy `.copilot/context/*.md` to `%USERPROFILE%\.copilot\context\`.
4. Set an agent's `model` field only to an exact model identifier supported by that runtime.
5. Verify that the OpenSpec workflow can discover the skills and that Copilot can delegate to the custom agents. Do not assume delegation or model selection succeeded unless the runtime confirms it.

The user-level paths above have been validated in the current Copilot CLI setup: agents and skills were detected as user-level assets. Context files must be present at the referenced path; verify access by selecting an agent from a different application repository.

## Application repository boundary

Application repositories own application source code, application-specific instructions/context, `openspec/config.yaml`, `openspec/specs/` and `openspec/changes/`. Do not store application workspaces or application-specific OpenSpec artifacts in this central repository.

## Documentation discipline

Do not generate standalone reports by default. Prefer OpenSpec artifacts and keep supplementary outputs proportionate to the change and required governance.
