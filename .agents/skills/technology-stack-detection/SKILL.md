---
name: technology-stack-detection
description: Identify languages, runtimes, frameworks, build tools and versions from repository evidence.
---

# Technology Stack Detection

## Instructions
1. Inspect authoritative manifests and build descriptors before README claims.
2. Record declared and observed versions separately.
3. Identify version ranges, plugins, wrappers, toolchains and runtime constraints.
4. Flag conflicting declarations and unsupported/unknown versions.
5. Do not infer the installed or production runtime from a source-level setting alone.

## Output
Technology, version, evidence path, declaration type, confidence, compatibility notes and unresolved questions.
