# Solution

| File | Type |
|---|---|
| `PipelineGovernanceKit_1_3_0_0_managed.zip` | Managed. Import this to use the kit. |
| `PipelineGovernanceKit_1_3_0_0.zip` | Unmanaged. Import this into a development environment to customise the kit. |

Older versions are in the [Git history](https://github.com/WRVish/power-platform-pipelines-governance-kit/commits/main/solution) and listed in the [changelog](../CHANGELOG.md).

Import into the **pipelines host**, signed in as the [kit service account](../docs/04a-kit-service-account.md). Follow [docs/06-import-solution.md](../docs/06-import-solution.md).

## Contents

| Type | Components |
|---|---|
| Tables | Deployment Requests (`cr894_deploymentapproval`): one row per deployment · Pipeline Requests (`cr894_pipelinedeployments`): one row per pipeline request, with a **Request Number** (`ppps_requestnumber`, PLN001…) set by PipelineRequestMover |
| Cloud flows | PipelineCreateRequestList, PipelineRequestMover, PipelineRequestReview, PipelineStatusSync, PipelineDeployer, PipelineReleaseStuckDeployment, PipelineWatchdog, PipelineHealthCheck, PipelineDeploymentCompleted, PipelineApprovalReminder, PipelineEnvNameSync - Full, PipelineEnvNameSync - Missing Names |
| Connection references | Pipeline Kit - Dataverse (kit service account), Pipeline Kit - Dataverse (kit service account, deployer trigger), Pipeline Kit - Dataverse (SERVICE PRINCIPAL), Pipeline Kit - Outlook (sending mailbox), Pipeline Kit - Approvals (kit service account), Pipeline Kit - SharePoint (request list) |
| Environment variables | Pipeline Kit - SharePoint site URL, Pipeline Kit - Request list, Pipeline Kit - Platform team approvers, Pipeline Kit - Kit service account, Pipeline Kit - Delegated deployment SPN client ID, Pipeline Kit - Auto-build pipelines, Pipeline Kit - SPN secret expiry date (no values included; auto-build defaults to `no`). See the [full reference](../docs/06-import-solution.md#environment-variables). |
| Model-driven app | Pipeline Governance, with the Pipeline Dashboard and Deployment Requests dashboards |
| Web resources | `cr894_deploymentcomponents.html` (components view), `cr894_deploymentcomponents_cmd.js` (command script) |
| Commands | View components (list, sub-grid and form) |

Publisher: Pipeline Publisher (`ppps`). The tables keep their original `cr894_` prefix.
