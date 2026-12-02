---
name: regression-validation
description: Compare pre-change and post-change validation evidence and identify likely regressions.
---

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
