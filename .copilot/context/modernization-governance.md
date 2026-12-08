# Modernization Governance

Authoritative approval, evidence, scope and lifecycle criteria for all framework agents and skills.

## OpenSpec is the lifecycle authority
- OpenSpec owns the change lifecycle and artifacts.
- AMF contributes reusable methods, target policy and review criteria.
- Do not create a parallel orchestrator or lifecycle.
- Proposal/design/spec/tasks describe intended work; they do not authorize implementation.

## Standard developer request
`openspec-propose actualizar aplicacion java segun el framework de modernizacion de aplicaciones`

This request means:
- Prepare an OpenSpec proposal using AMF.
- Apply **Java 21 LTS** because it is defined by the AMF Java modernization agent.
- Do not ask the developer to choose Java target, agent, skill or context.
- Inspect the repository and establish its baseline.
- Create/update OpenSpec planning artifacts only; do not modify application source/build/dependency/runtime files during proposal.
- Document higher existing targets, authoritative conflicts, missing deployment-runtime evidence and other genuine decision points.

## Approval boundaries
Obtain explicit human approval before modifying application source, build files, dependencies or runtime configuration; changing security, persistence or externally visible behavior; executing external/destructive/costly/production-impacting commands; or committing, pushing, merging, publishing or deploying. Approval must identify scope. A generic proposal request authorizes planning, not implementation. Stop for genuine unresolved scope/impact conflicts.

## Minimum-change governance
- Classify every proposed change as required, justified-but-optional or unjustified/out-of-scope.
- Only required changes enter default implementation tasks.
- Optional improvements require separate explicit approval.
- Exclude unjustified changes.
- Dependency/plugin upgrades require verified incompatibility, security/lifecycle evidence or an explicit requirement.
- Mark tasks complete only with execution evidence.

## Evidence and traceability
Support findings with repository paths/lines, test output, CI or authoritative references. Record baseline branch/commit and working-tree state where relevant. Separate facts, assumptions, hypotheses and pending decisions. Review the complete diff. Report exact commands and actual results; never claim unexecuted checks. Record limitations and residual risks.

## Documentation discipline
Prefer OpenSpec artifacts and follow the installed OpenSpec profile. Generate standalone reports only when governance/risk requires them. Keep documentation proportionate and avoid duplication.
