# Application Modernization Framework

## Purpose
This repository provides reusable Optare knowledge and specialist capabilities for AI-assisted Java application modernization. Each application is maintained in its own repository. This repository must not contain application source code or per-application OpenSpec changes.

## Operating model
- OpenSpec is the source of truth for the change lifecycle and its artifacts.
- GitHub Copilot executes the work using this framework's agents, skills and context.
- Keep the developer-facing workflow OpenSpec-first. Do not ask developers to select agents or skills during normal use.
- Do not create a second orchestrator or duplicate OpenSpec proposal, design, spec, task, verification or archive artifacts.

## Framework capabilities
- Use `amf-java-modernization` for specialist Java modernization work and `amf-modernization-reviewer` for independent review when the active Copilot runtime supports subagent delegation.
- Apply relevant Optare skills from `.agents/skills/` and load only the context documents needed for the task.
- If the runtime cannot delegate to custom agents, continue the OpenSpec workflow using the active agent and the applicable framework skills and instructions.
- Do not claim that a specialist agent or its configured model was invoked unless the runtime confirms it.

## OpenSpec workflow
- Follow the installed OpenSpec workflow and profile; command names may vary by tool and version.
- Read the active change artifacts before implementation.
- Keep proposal, design, specifications, tasks, verification and archive artifacts in the application repository, managed by OpenSpec.
- Use OpenSpec's own skills under `.agents/skills/openspec-*`; do not edit or replace them.
- Keep Optare skills under their distinct names: `amf-application-analysis`, `amf-java-modernization` and `amf-modernization-validation`.
- Update OpenSpec tasks and specifications when implementation materially changes.

## Execution behavior
- Understand the application and the active OpenSpec change before acting.
- Preserve existing business behavior and security controls.
- Do not assume target technologies, versions, infrastructure or deployment models.
- Apply the approval boundaries, evidence requirements and documentation standards defined in the installed context `~/.copilot/context/modernization-governance.md`.
- Keep work proportionate to the change and report only actions and validations actually performed.

## Context loading
Reusable principles, Java guardrails and governance criteria are maintained in the framework source at `.copilot/context/` and installed for the user at `~/.copilot/context/`. Load the relevant documents from the user-level installation rather than treating every context file as mandatory for every request.
