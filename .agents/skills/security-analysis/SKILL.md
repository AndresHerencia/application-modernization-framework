---
name: security-analysis
description: Review repository security signals and interpret supplied scanner findings without claiming unsupported vulnerabilities.
---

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
