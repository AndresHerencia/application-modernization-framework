# Initialize Modernization

## Objective

Initialize a modernization initiative for a legacy enterprise application.

This command establishes the application workspace, validates the available source repository and project context, and prepares the execution of the application discovery and assessment workflow.

It does not perform application modernization or modify source code.

## Required Inputs

- Application ID.
- Application source repository path.

Optional information:
- GitHub repository URL.
- Application name and business description.
- Target environment.
- Known technology stack.
- Additional application documentation.

If essential information is missing, request clarification before proceeding.

## Context

Read:

- `.agents/context/project-context.md`
- `.github/copilot-instructions.md`

## Workflow

### Phase 1. Application Identification

1. Confirm the Application ID.
2. Identify the source repository path.
3. Collect available application information.
4. Identify missing information and assumptions.

### Phase 2. Workspace Initialization

1. Locate `workspaces/{APP-ID}/`.
2. Create the workspace structure if it does not exist.
3. Verify that the source repository exists and is accessible.
4. Check the current Git branch and working tree.
5. Preserve existing workspace content.
6. Do not clone, overwrite, switch branches or modify repositories without authorization.

Expected workspace structure:

- `workspaces/{APP-ID}/assessment/`
- `workspaces/{APP-ID}/modernization-plan/`
- `workspaces/{APP-ID}/test-results/`

### Phase 3. Discovery and Assessment Preparation

1. Identify the available discovery and assessment agents.
2. Identify the relevant skills for the application technology stack.
3. Review available application documentation and source code entry points.
4. Identify missing inputs that could affect the assessment.

Do not duplicate the responsibilities of specialized agents.

### Phase 4. Execution Readiness

Present:

- Application identification and source location.
- Workspace status.
- Repository and Git status.
- Available application information.
- Missing information and assumptions.
- Recommended next step.

The next step is to execute the Application Discovery and Assessment workflow.

Do not automatically initiate modernization activities.

## Expected Outputs

- Initialized application workspace.
- Application context and available source information.
- Initial list of missing information and assumptions.
- Execution readiness summary.

The Application Assessment Agent is responsible for producing:

- `assessment/application-inventory.json`
- `assessment/application-assessment.md`

The Modernization Planning workflow is responsible for producing:

- `modernization-plan/modernization-plan.md`

## Restrictions

- Do not modify source code.
- Do not upgrade dependencies.
- Do not change database configurations.
- Do not modify authentication mechanisms.
- Do not publish changes to GitHub.
- Do not execute deployments.
- Do not overwrite existing workspace artifacts.
- Do not assume target architecture or deployment technology.

All implementation activities require explicit human approval.