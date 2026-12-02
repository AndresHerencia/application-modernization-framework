# Application Technical Assessment

## 1. Application Information

| Attribute | Value |
|---|---|
| Application ID | [APP-ID] |
| Application Name | [Application name / Unknown] |
| Repository | [Repository URL or local path] |
| Repository Branch | [Branch] |
| Analyzed Commit | [Commit SHA] |
| Assessment Date | [YYYY-MM-DD] |
| Assessment Status | [In progress / Completed / Partially completed] |
| Assessment Scope | [Repositories, modules, configuration and artifacts reviewed] |

## 2. Executive Summary

[Concise summary of the application, its current technical condition, the most significant risks and the overall assessment outcome. Distinguish verified facts from interpretation.]

## 3. Technology Inventory

| Component | Detected Version | Evidence | Confidence | Observations |
|---|---|---|---|---|
| Java / JDK | [Version / Unknown] | [File and line] | [High / Medium / Low] | |
| Oracle WebLogic | [Version / Unknown] | [File and line] | | |
| Oracle Database | [Version / Unknown] | [File and line] | | |
| Maven / Gradle | [Version / Unknown] | [File and line] | | |
| Frameworks | [Name/version / Unknown] | [File and line] | | |
| Application server libraries | [Name/version / Unknown] | [File and line] | | |

Use `Unknown` when a version cannot be confirmed. Do not infer installed or runtime versions solely from a dependency declaration.

## 4. Application Structure

| Attribute | Result | Evidence / Notes |
|---|---|---|
| Repository modules | | |
| Java source files | | |
| Maven projects | | |
| Gradle projects | | |
| EAR / WAR artifacts | | |
| WebLogic descriptors | | |
| Configuration files | | |
| Test source files | | |
| Build entry points | | |

## 5. Dependency Analysis

| Dependency | Declared Version | Resolved Version | Latest Version Evaluated | Compatibility Evidence | Finding |
|---|---|---|---|---|---|
| [Dependency] | | | | | |

Document the source used to establish each version. Do not recommend an upgrade without evaluating compatibility, transitive impact and application usage. Distinguish a version being available from a version being validated as compatible.

## 6. Application Architecture

- Application type:
- Deployment model:
- Modules and responsibilities:
- Main components:
- Internal integrations:
- External integrations:
- Entry points and interfaces:
- Architectural observations:
- Unknowns and assumptions:

Describe only architecture supported by repository evidence or supplied documentation. Mark inferred architecture explicitly.

## 7. WebLogic Analysis

- Current WebLogic version:
- Deployment packaging:
- Deployment descriptors:
- JNDI configuration:
- JDBC datasource references:
- JMS dependencies:
- WebLogic-specific APIs:
- Server-managed resources:
- Classloading or shared-library considerations:
- Compatibility concerns:
- Evidence and limitations:

Mark this section not applicable only when evidence supports that conclusion.

## 8. Oracle Database Integration

- Database version:
- JDBC driver and version:
- Connection mechanism:
- Datasource configuration:
- Persistence framework:
- SQL / PL/SQL usage identified:
- Stored procedures or database packages:
- Other database dependencies:
- Compatibility concerns:
- Evidence and limitations:

Do not connect to or modify a database as part of a read-only assessment.

## 9. Authentication and Security

- Authentication mechanism:
- Authorization mechanism:
- Identity provider:
- Security frameworks and libraries:
- Protocols identified (OIDC, OAuth2, SAML, LDAP or others):
- Credential and secret handling:
- TLS / certificate configuration:
- Security-relevant configuration:
- Microsoft Entra ID considerations:
- Findings and unknowns:

Do not infer that a protocol or identity provider is in use unless supported by evidence.

## 10. Technical Findings

| ID | Finding | Classification | Evidence | Impact | Priority | Confidence |
|---|---|---|---|---|---|---|
| F-001 | | [Confirmed / Inference / Hypothesis] | [Path, line or reference] | | [Critical / High / Medium / Low / Informational] | [High / Medium / Low] |

Every finding must include evidence or explicitly state that evidence is unavailable. Explain the reasoning behind inferred findings and hypotheses. Priority describes potential impact; confidence describes certainty.

## 11. Modernization Opportunities

| Area | Opportunity / Proposed Action | Rationale and Evidence | Expected Impact | Dependencies | Open Questions |
|---|---|---|---|---|---|
| Java | | | | | |
| Dependencies | | | | | |
| WebLogic | | | | | |
| Oracle integration | | | | | |
| Authentication | | | | | |
| Security | | | | | |
| Testing | | | | | |
| DevSecOps | | | | | |
| OCI readiness | | | | | |

Separate confirmed requirements from recommendations and assumptions. Do not treat OCI deployment readiness as evidence that the application must be containerized or redesigned.

## 12. Open Questions

| ID | Question | Why It Matters | Responsible Party | Status |
|---|---|---|---|---|
| Q-001 | | | | [Open / In progress / Resolved] |

## 13. Assessment Conclusion

### Current State

[Summary of the verified current application state.]

### Main Risks

[Summary of the most significant risks, including evidence and confidence.]

### Recommended Next Steps

1. [Action]
2. [Action]
3. [Action]

### Readiness Considerations

[State whether the available evidence is sufficient to proceed to modernization planning. Identify any blockers or conditions.]

## 14. Evidence and References

| Reference ID | Repository Path / Source | Location (line, section or commit) | Description | Supports |
|---|---|---|---|---|
| E-001 | | | | [Finding or statement ID] |

Prefer stable repository-relative paths and line numbers. Record the analyzed commit so findings can be reproduced.

## 15. Assessment Limitations

- Repositories or modules not available:
- Files or configurations not inspected:
- Runtime information not available:
- External systems not accessed:
- Tests or builds not executed:
- Other limitations:

Explicitly distinguish activities performed from activities not performed. Never report a build, test, runtime inspection or external validation as completed unless it was actually executed.
