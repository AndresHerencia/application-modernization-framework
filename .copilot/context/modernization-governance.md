# Modernization Governance

This document is the authoritative source for governance criteria applied by all framework agents and skills. `.github/copilot-instructions.md` defines the general execution behavior and directs Copilot to this document; it should not duplicate the detailed approval and evidence rules below.

## OpenSpec is the lifecycle authority
- OpenSpec owns the change lifecycle and its artifacts.
- The framework contributes Optare's reusable technical methods, constraints and review criteria.
- Do not create a parallel orchestrator or a second planning lifecycle.
- A proposal, design, specification or task list describes intended work; it does not by itself grant implementation approval.

## Approval boundaries
Obtain explicit human approval before:
- modifying application source code, build files, dependencies or runtime configuration;
- changing authentication, authorization, persistence or externally visible behavior;
- executing commands with external, destructive, costly or production-impacting side effects;
- committing, pushing, merging, publishing or deploying changes.

Approval must identify the authorized scope. Approval for one activity does not authorize unrelated activities. If the scope or impact is unclear, stop and ask for clarification before proceeding.

## Evidence and traceability
- Support material findings with repository paths and line references, test output, CI evidence or authoritative external references as appropriate.
- Record the baseline branch and commit when relevant to understanding or reviewing a change.
- Clearly distinguish verified facts, assumptions, hypotheses and decisions pending approval.
- Review the complete diff and available validation evidence before reporting completion.
- Report which commands, tests and scans were actually executed and summarize their results.
- Never claim that a command, test, scan or deployment ran unless there is direct execution or CI evidence.

## Documentation discipline
- Prefer OpenSpec proposal, specification, design, tasks, verification and archive artifacts for change documentation.
- Generate standalone reports only when required by governance, risk or the application owner.
- Keep documentation proportionate to the change. Do not create large assessment or architecture documents for a small, localized change.
- Do not duplicate information already maintained authoritatively in OpenSpec artifacts.
