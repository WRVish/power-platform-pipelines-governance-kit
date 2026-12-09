# Power Platform Pipelines Governance Kit

**Governed, approved and audited deployments for Power Platform, built on Power Platform pipelines.**

![Sandbox to production with Power Platform pipelines](images/architecture.png)

**Version 1.1.0.0** · [Download](#download) · [Set it up](#set-it-up) · [What's new](CHANGELOG.md) · [Full walkthrough (blog)](https://www.wrvishnu.com/copilot-studio-agent-deployment/)

---

## Objective

Give every team a **safe, repeatable way to move solutions from Sandbox to Production**, without giving makers access to Production and without manual work for the platform team.

- Teams **request** a pipeline. The platform team **approves** it, and the kit **builds** it.
- Every deployment is **checked**, **approved by the business owner**, and **recorded**.
- The platform team **sees everything** in one app.

It works for Copilot Studio agents, Power Apps, Power Automate and any other solution-aware component.

## Why pipelines, not manual export and import

Manual export and import works for one maker and one environment. It doesn't scale, and it leaves no control or trace.

| | Manual export and import | Pipelines + this kit |
|---|---|---|
| **Access to Production** | Makers need maker or admin rights in Production | Makers need none. A service principal imports for them. |
| **Approval** | Whatever people agree in chat or email | Business owner approves every deployment, in Power Automate Approvals |
| **Checks before deploy** | Up to the maker | Missing dependencies, connections and variables are checked by the pipeline; notes, change reference and self-approval by the kit |
| **Consistency** | Easy to import unmanaged, the wrong file or the wrong version | The pipeline exports a managed solution from the Sandbox and keeps that exact artifact |
| **History** | Files on someone's laptop | Every run, solution artifact, approver and reason stored in the host |
| **Who can deploy where** | Anyone with access to both environments | Only the people the pipeline is shared with, only to its target |
| **Effort** | Export, download, upload, import, configure, every time | Select **Deploy**, add notes, wait for approval |

Power Platform pipelines give you the deployment engine. **This kit adds the governance around it**: request approval, auto-build, deployment approvals, validation, notifications and reporting.

## What the kit adds

**1. Onboarding.** From a request to a ready pipeline.
- Teams request a pipeline in a **SharePoint list**, with attachments.
- The platform team gets an approval with only **Approve** and **Reject**.
- **Auto-build** (optional): on approval, the kit registers the environments, creates the pipeline and a delegated stage, and shares it with the team.
- The team gets a *pipeline is ready* email that tells them which pipeline to select.

**2. Deployment governance.** From **Deploy** to Production.
- **Validation** rejects bad requests at once: no notes, no valid `{ChangeRef:…}`, no completed pipeline request, or the deployer approving their own change.
- The **BU owner approves** each deployment. The approval lists the solution components, versions and environment variables.
- **Delegated deployment**: the service principal imports, so makers never touch Production.
- **Reminders** for pending approvals and a **result email** when the deployment finishes.

**3. Visibility.** Everything is in the Pipeline Governance app.

## Pipeline Governance app

A model-driven app in the pipelines host, included in the kit. It is the platform team's single place to see and manage everything.

![Deployment Approvals in the Pipeline Governance app](images/11-all-approvals.png)

| Area | What you see |
|---|---|
| **Dashboards** | Pending approvals (and those older than 3 days), all approvals, failed deployments, requests, pipelines and stages |
| **Pipeline Requests** | Every request from the SharePoint list, its status, BU owner and deployment users |
| **Deployment Approvals** | Every deployment: who asked, who approved or rejected, when and why, including automatic rejections |
| **View components** | What was in each deployment: components, versions and environment variables |
| **Pipeline Stage Runs** · **Deployment Environments** | The pipeline's own run records and environments |

Auditing is on for the kit's tables, so approval history can't change without a trace. More: [11 – App and dashboards](docs/11-dashboards.md).

## How it works

| Getting a pipeline | Deploying a solution |
|---|---|
| 1. A team adds a request to the SharePoint list | 1. A maker selects **Deploy** on the pipeline |
| 2. The platform team **approves** or **rejects** it | 2. The kit checks the request; a bad one is rejected with the reason |
| 3. The kit builds the pipeline and stage and shares them | 3. The **BU owner** approves or rejects |
| 4. The team gets the *pipeline is ready* email | 4. The service principal imports into Production |
| A rejected request gets the platform team's comment by email | 5. The maker gets the result by email |

## Set it up

**You need:** Sandbox and Production as managed environments · a pipelines host · a service principal · **one kit service account** (licensed user that owns all kit connections and flows) · a SharePoint site. Details in [01 – Prerequisites](docs/01-prerequisites.md).

1. [Prerequisites](docs/01-prerequisites.md): licences, roles, data policies
2. [Environments](docs/02-environments.md): Sandbox, Production, host
3. [Pipelines host](docs/03-pipelines-host.md): install pipelines
4. [Service principal](docs/04-service-principal.md): for delegated deployment
5. [Kit service account](docs/04a-kit-service-account.md): the account the kit runs as
6. [SharePoint list](docs/05-sharepoint-list.md): where teams request pipelines
7. [Import the solution](docs/06-import-solution.md): signed in as the kit service account
8. [Onboard a team](docs/08-onboard-a-team.md): first request, approve, pipeline is built
9. [Deploy and approve](docs/09-deploy-and-approve.md): first test deployment

## Download

| File | Use it when |
|---|---|
| [**PipelineGovernanceKit_1_1_0_0_managed.zip**](solution/PipelineGovernanceKit_1_1_0_0_managed.zip) | You want to use the kit. **Recommended.** |
| [PipelineGovernanceKit_1_1_0_0.zip](solution/PipelineGovernanceKit_1_1_0_0.zip) | You want to change it |

Upgrading from 1.0.0.x? See [13 – Upgrade](docs/13-upgrade.md#upgrading-from-100x-to-1100).

## Documentation

| Setup | Daily use | Reference |
|---|---|---|
| [01](docs/01-prerequisites.md) – [06](docs/06-import-solution.md) (above) | [08 – Onboard a team](docs/08-onboard-a-team.md) | [10 – Validation rules](docs/10-validation-rules.md) |
| [07 – Pipeline and stage by hand](docs/07-pipeline-and-stage.md) | [09 – Deploy and approve](docs/09-deploy-and-approve.md) | [12 – Troubleshooting](docs/12-troubleshooting.md) |
| [14 – Preparing Copilot Studio agents](docs/14-copilot-studio-agents.md) | [11 – App and dashboards](docs/11-dashboards.md) | [13 – Upgrade](docs/13-upgrade.md) |

## Support

A community kit, provided as is. Test it in a non-production tenant first. Issues and pull requests are welcome.

Licence: [MIT](LICENSE)
