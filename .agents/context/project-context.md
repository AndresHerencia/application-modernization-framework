# Project Context - Application Modernization

## 1. Project Overview

The initiative aims to modernize legacy enterprise applications currently deployed on VMware infrastructure and prepare them for deployment on Oracle Cloud Infrastructure (OCI).

The modernization process is supported by AI agents, reusable skills, workflows and automation scripts operating initially through GitHub Copilot CLI.

The framework processes applications individually, using their source code repositories as the primary technical input.

The framework is designed to support a controlled modernization lifecycle, including:

1. Application discovery and technical inventory.
2. Current-state architecture analysis.
3. Business rules and functional logic identification.
4. Dependency and security analysis.
5. Application assessment and modernization readiness.
6. Modernization planning.
7. Controlled implementation of approved changes.
8. Testing, validation and technical documentation.

Although OCI is the initial target environment for this initiative, the framework should remain portable and avoid unnecessary dependencies on a specific cloud provider, AI model or execution runtime.

## 2. Current Environment

The applications currently operate under the following technology landscape:

| Component | Current Environment |
|---|---|
| Infrastructure | VMware |
| Application Language | Java |
| Application Server | Oracle WebLogic |
| Database | Oracle Database |
| Source Code Management | GitHub |
| Application Deployment | Virtual Machines |

Additional application-specific technologies, frameworks, libraries, integrations and configurations must be identified during the discovery and assessment stages.

Applications are not currently required to be containerized.

The actual architecture, technology versions, deployment topology and integration mechanisms must be confirmed individually for each application using available technical evidence.

## 3. Target Environment

The initial target architecture maintains the existing application deployment model while moving infrastructure to OCI.

| Component | Target Environment |
|---|---|
| Infrastructure | Oracle Cloud Infrastructure |
| Compute | Virtual Machines |
| Application Language | Modernized Java version |
| Application Server | Oracle WebLogic |
| Database | Oracle Database |
| Authentication | Microsoft Entra ID integration, subject to application assessment |
| Deployment | Coordinated through the corporate DevSecOps process |

The initial approach prioritizes infrastructure modernization and application compatibility rather than mandatory application architectural redesign.

The specific target versions, configurations, network requirements, security controls and deployment characteristics must be confirmed for each application.

No target Java version, WebLogic version or OCI service configuration should be assumed without an explicit technical or architectural decision.

## 4. Modernization Objectives

The initiative includes:

1. Analyze existing application architecture and source code.
2. Identify application modules, components, entry points and technology dependencies.
3. Identify outdated Java versions, frameworks and dependencies.
4. Understand business rules, validations, calculations and functional workflows implemented in source code.
5. Identify external integrations, APIs, messaging mechanisms and database access patterns.
6. Upgrade Java and application dependencies where required.
7. Evaluate compatibility with the target WebLogic environment.
8. Review Oracle Database connectivity and integration.
9. Evaluate authentication and authorization modernization.
10. Assess Microsoft Entra ID integration.
11. Identify security vulnerabilities, technical debt and modernization risks.
12. Prepare the application for the corporate DevSecOps pipeline.
13. Prepare technical documentation for deployment on OCI.
14. Establish validation evidence to demonstrate that approved changes preserve existing application behavior.

The modernization process must be based on the actual characteristics and requirements of each application.

## 5. Modernization Scope

The initial modernization approach prioritizes the following areas:

### 5.1 Application Understanding

- Source code and repository discovery.
- Technology stack identification.
- Application module and component inventory.
- Current-state architecture analysis.
- Business rules and functional logic extraction.
- External integration discovery.
- Database and persistence analysis.

### 5.2 Application Modernization

- Java version upgrades.
- Dependency modernization.
- Framework compatibility.
- WebLogic compatibility.
- Oracle JDBC integration.
- Authentication and authorization improvements.
- Security remediation.
- Build configuration modernization.

### 5.3 Quality and Validation

- Existing test strategy assessment.
- Automated testing.
- Regression validation.
- Build and compilation validation.
- Security findings assessment.
- Technical documentation.
- Deployment readiness assessment.

The actual activities performed for each application must be determined by its assessment results and approved modernization plan.

## 6. Out of Scope for the Initial Approach

Unless explicitly approved, the following are not mandatory modernization objectives:

- Containerization.
- Kubernetes adoption.
- Microservices decomposition.
- Database migration away from Oracle.
- Replacement of WebLogic.
- Complete application architectural redesign.
- Replacement of existing business functionality.
- Changes to application behavior unrelated to the approved modernization scope.

These options may be evaluated independently when there is a technical or business justification.

The presence of Dockerfiles, Kubernetes manifests or other deployment artifacts in a repository does not automatically imply that these technologies are part of the target architecture.

## 7. DevSecOps Integration

The corporate DevSecOps team is responsible for coordinating the pipeline and deployment process.

The modernization framework should help prepare applications for this process by:

- Identifying build requirements and dependencies.
- Preparing source code changes within the approved scope.
- Supporting automated testing.
- Identifying and documenting security findings.
- Preparing required configuration and deployment documentation.
- Providing evidence for quality and security validation.
- Identifying prerequisites and potential integration issues with the corporate pipeline.

The framework does not assume direct access to corporate deployment environments.

Deployment execution and infrastructure provisioning remain coordinated through the corporate DevSecOps process and require the corresponding authorization.

## 8. Identity and Authentication

Microsoft Entra ID is considered a potential target identity provider.

Each application must be evaluated individually to identify:

- Existing authentication mechanisms.
- Existing authorization mechanisms.
- Supported identity protocols.
- WebLogic security configuration.
- Application-level identity dependencies.
- Session management and token handling, where applicable.
- Required integration changes.

OIDC, OAuth 2.0 and SAML may be evaluated according to application requirements and the target architecture.

No protocol, identity architecture or implementation approach should be assumed before the application assessment and corresponding architectural decisions.

Existing authentication and authorization behavior must be preserved until an approved replacement strategy is defined.

## 9. Application Modernization Workspaces

Each application has an independent workspace:

`workspaces/{APP-ID}/`

Expected structure:

- `source/`: cloned application repository.
- `assessment/`: technical inventory, architecture analysis and assessment findings.
- `modernization-plan/`: proposed changes, decisions and modernization work packages.
- `test-results/`: build results, test execution evidence and validation reports.

Additional directories may be introduced when justified by the application modernization lifecycle.

Application-specific information, source code, findings and generated artifacts must remain isolated between workspaces.

Reusable framework instructions, agents, skills, templates and scripts must remain outside application-specific workspaces.

## 10. Modernization Principles

- Modernize incrementally.
- Understand the application before proposing changes.
- Preserve existing business functionality and application behavior.
- Prioritize compatibility, security and maintainability.
- Avoid unnecessary architectural changes.
- Base decisions on source code and technical evidence.
- Distinguish confirmed facts from assumptions and hypotheses.
- Require human approval for significant changes.
- Maintain traceability between findings, decisions, implementation changes and validation results.
- Keep modernization activities within the approved application scope.
- Do not assume that missing documentation means missing functionality or business rules.
- Use application-specific assessment results to determine the appropriate modernization strategy.

## 11. Current Framework Maturity

The framework is in its initial implementation stage.

GitHub Copilot CLI is the first execution environment.

The initial framework includes specialized agents for:

- Modernization orchestration.
- Application discovery.
- Application assessment.
- Architecture analysis.
- Business rules extraction.
- Modernization planning.
- Java modernization.
- Testing and validation.

Reusable skills provide common capabilities such as technology detection, dependency analysis, integration discovery, database analysis, architecture documentation, security analysis and regression validation.

Agents, skills, workflows, templates and automation scripts will evolve incrementally through application modernization exercises.

The initial objective is to validate the framework against representative applications, evaluate the quality of its technical outputs and progressively improve its capabilities.

The framework must remain modular, reusable and portable across different execution environments and modernization scenarios.