# Solution

| File | Type |
|---|---|
| `PipelineGovernanceKit_1_0_0_1_managed.zip` | Managed. Import this to use the kit. |
| `PipelineGovernanceKit_1_0_0_1.zip` | Unmanaged. Import this into a development environment to customise the kit. |

Older versions are in the [Git history](https://github.com/WRVish/power-platform-pipelines-governance-kit/commits/main/solution) and listed in the [changelog](../CHANGELOG.md).

Import into the **pipelines host**. Follow [docs/06-import-solution.md](../docs/06-import-solution.md).

## Contents

| Type | Components |
|---|---|
| Tables | Deployment Approval (`cr894_deploymentapproval`), Pipeline Deployments (`cr894_pipelinedeployments`) |
| Cloud flows | PipelineDeployer, PipelineDeploymentCompleted, PipelineApprovalReminder, PipelineRequestMover, PipelineStatusSync, PipelineCreation, PipelineEnvNameSync - Full, PipelineEnvNameSync - Missing Names |
| Connection references | Pipeline Kit - Dataverse (flow owner), Pipeline Kit - Dataverse (flow owner, deployer trigger), Pipeline Kit - Dataverse (SERVICE PRINCIPAL), Pipeline Kit - Outlook (sending mailbox), Pipeline Kit - Approvals (flow owner), Pipeline Kit - SharePoint (request list) |
| Environment variables | Pipeline Kit - SharePoint site URL, Pipeline Kit - Request list (no values included) |
| Model-driven app | Pipeline Governance, with Pipeline Dashboard and Pipeline Approvals dashboards |
| Web resources | `cr894_deploymentcomponents.html` (components view), `cr894_deploymentcomponents_cmd.js` (command script) |
| Commands | View components (list, sub-grid and form) |

Publisher: Pipeline Publisher (`ppps`). The tables keep their original `cr894_` prefix.
