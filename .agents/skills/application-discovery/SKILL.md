---
name: application-discovery
description: Perform read-only repository discovery and produce a traceable application inventory.
---

# Application Discovery

## When to use
At the beginning of an application modernization engagement or when repository structure and technology are unknown.

## Instructions
- Confirm repository root, branch, commit and working-tree state.
- Inventory modules, languages, build descriptors, source roots, tests, entry points, configuration and deployment artifacts.
- Exclude generated and vendored directories unless explicitly in scope.
- Record evidence paths for each technology and component.
- Distinguish confirmed facts from candidate findings and unknowns.
- Do not execute application code, install dependencies or modify files.

## Output
A concise inventory with repository baseline, modules, technologies, build/test commands discovered, entry points, integrations candidates, configuration locations, exclusions and open questions.
