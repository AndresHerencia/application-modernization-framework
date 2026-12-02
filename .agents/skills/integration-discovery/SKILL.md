---
name: integration-discovery
description: Identify candidate inbound and outbound integrations from source, manifests and configuration.
---

# Integration Discovery

## Instructions
- Inspect API definitions, HTTP clients, SDKs, messaging libraries, database drivers, file transfer and configuration.
- Record target identifiers only when present; protect credentials and redact secrets.
- Distinguish library presence/configuration from proven runtime use.
- Capture protocol, direction, purpose, authentication indicators and retry/timeout evidence where available.
- Do not contact external endpoints.

## Output
Integration catalogue: name/system (if evidenced), direction, protocol/technology, code/config references, security indicators, confidence and questions.
