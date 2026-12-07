# Application Modernization Framework

Reusable Optare capabilities for AI-assisted Java application modernization with GitHub Copilot and OpenSpec.

## Operating model

- This repository contains reusable Copilot agents, skills, context and instructions.
- Each application has its own repository with source code, application-specific context and OpenSpec artifacts.
- OpenSpec owns the modernization lifecycle; GitHub Copilot executes the work; this framework provides reusable Optare knowledge.
- Developers follow the OpenSpec workflow. Framework agents and skills should be used transparently where the Copilot runtime supports them.

## Repository structure

```text
.github/
  agents/                  # Custom Copilot agents
  copilot-instructions.md  # Repository-wide Copilot instructions
.agents/
  context/                 # Reusable principles, Java standards and governance
  skills/                  # Reusable modernization skills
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
3. Make these agents, skills and context files available to the selected GitHub Copilot runtime using its supported installation/discovery mechanism.
4. Set an agent's `model` field only to an exact model identifier supported by that runtime.
5. Verify that the OpenSpec workflow can discover the skills and that Copilot can delegate to the custom agents. Do not assume delegation or model selection succeeded unless the runtime confirms it.

There is no universal installer in this version: Copilot CLI and IDE clients can have different discovery and installation behavior. Do not copy files into guessed user-profile paths.

## Application repository boundary

Application repositories own application source code, application-specific instructions/context, `openspec/config.yaml`, `openspec/specs/` and `openspec/changes/`. Do not store application workspaces or application-specific OpenSpec artifacts in this central repository.

## Documentation discipline

Do not generate standalone reports by default. Prefer OpenSpec artifacts and keep supplementary outputs proportionate to the change and required governance.
