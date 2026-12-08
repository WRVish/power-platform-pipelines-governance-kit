# Power BI report (PBIP)

A Power BI project that reports on the pipelines host: environments, pipelines, stages, stage runs, onboarding requests and approvals.

## Open it

1. Use Power BI Desktop (current version) on Windows.
2. Open `PipelineGovernance.pbip`.
3. Go to **Transform data › Edit parameters** and set **EnvironmentUrl** to your pipelines host, without `https://`. Example: `yourorg.crm.dynamics.com`.
4. When asked for credentials, choose **Organizational account**, sign in and select **Connect**.
5. Select **Refresh**.
6. To get a single file: **File › Save as › Power BI file (*.pbix)**.

## Data source

Dataverse connector (TDS endpoint) on the pipelines host. TDS endpoint must be enabled for the environment (Power Platform admin center › Environment › Settings › Features).

| Table in the report | Dataverse table |
|---|---|
| Environments | Deployment Environment |
| Pipelines | Deployment Pipeline |
| Stages | Deployment Stage |
| Stage Runs | Deployment Stage Run |
| Pipeline Requests | Pipeline Deployments (onboarding requests, from this kit) |
| Approvals | Deployment Approval (from this kit) |

`fields.json` lists the fields used on each page.

## Pages

Overview · Pipelines and Environments · Approvals · Deployment Runs
