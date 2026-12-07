---
name: amf-modernization-validation
description: Define and execute authorized build, test, regression and security validation for modernization changes, with reproducible evidence.
---

# Modernization Validation

Use this skill before, during and after implementation when validation evidence is needed.

## Operating rules

- Derive acceptance criteria from the approved OpenSpec change.
- Establish baseline commit, build/test status and environment before comparing results.
- Distinguish planned checks from commands actually executed.
- Execute only commands authorized for the task and safe for the target environment.
- Classify failures as code, test, dependency, environment or infrastructure issues when evidence supports it.
- Never claim a test, build or security scan passed unless it actually ran and passed.
- Record residual risks and validation limitations in the relevant OpenSpec artifact.


## Reused technical procedures

### Consolidated source capability: `test-strategy-analysis`

# Test Strategy Analysis

## Instructions
- Inventory test frameworks, test classes, test types, fixtures and build integration.
- Map tests to modules and important business/technical capabilities where evidence permits.
- Identify gaps in unit, integration, contract, regression, security and performance testing.
- Do not equate test count with quality or coverage.
- Recommend tests based on change risk and observable behavior.

## Output
Test inventory, coverage evidence (if available), gaps, risk-based test plan, prerequisites and acceptance criteria.

---

### Consolidated source capability: `regression-validation`

# Regression Validation

## Preconditions
Require baseline reference, changed reference, approved commands and permission to execute them.

## Instructions
- Establish comparable environments and tool versions where possible.
- Run approved checks against baseline and candidate.
- Compare build status, test outcomes, failures and relevant outputs.
- Classify failures as pre-existing, introduced, environment-related or inconclusive only when evidence supports the classification.
- Preserve logs and exact commands.

## Output
Comparison matrix, introduced failures, pre-existing failures, unexecuted checks, evidence and conclusion.
