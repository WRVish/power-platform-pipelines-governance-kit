# Power Platform Pipelines Governance Kit

**Governed, approved and audited deployments for Power Platform, built on Power Platform pipelines.**

**Version 1.3.0.0** · **[Setup guide (one page)](docs/setup-guide.md)** · [Download](#download) · [Before you import](#before-you-import) · [Set it up](#set-it-up) · [What's new](CHANGELOG.md) · [Video (4 min)](https://youtu.be/GVm8gDkcgVs) · [Full walkthrough (blog)](https://www.wrvishnu.com/copilot-studio-agent-deployment/)

🐞 **Found a problem?** Please report it in the [Issues tab](https://github.com/WRVish/power-platform-pipelines-governance-kit/issues). Include the kit version, the flow name and the exact error or a screenshot, with company names, emails and IDs hidden.

📧 **Questions or feedback?** Contact Vish at [vishnuprasadwr@outlook.com](mailto:vishnuprasadwr@outlook.com)

### ▶️ Watch the full walkthrough (4 min)

[![Power Platform Pipelines Governance Kit – Full Walkthrough](images/video-walkthrough.jpg)](https://youtu.be/GVm8gDkcgVs)

*From pipeline request to Production deployment: request, approvals, automatic pipeline build, service-principal deployment and audit trail. Click the image to watch on YouTube.*

**Part of a Power Platform governance set by the same author:**

| Repository | What it does |
|---|---|
| [CoE Power Platform Inventory](https://github.com/WRVish/coe-power-platform-inventory) | *Know what you have:* tenant-wide inventory of environments, Power Apps, Power Automate flows and Copilot Studio agents in Dataverse, with business-unit security. Needs only Global Reader. |
| **Power Platform Pipelines Governance Kit** (this repo) | *Control how it moves:* approved, audited deployments from Sandbox to Production with Power Platform pipelines |


**Contents:** [Objective](#objective) · [Why pipelines](#why-pipelines-not-manual-export-and-import) · [How it works](#how-it-works) · [What the kit adds](#what-the-kit-adds) · [Pipeline Governance app](#pipeline-governance-app) · [Before you import](#before-you-import) · [Set it up](#set-it-up) · [Limitations](#limitations) · [Keep it running](#keep-it-running) · [Download](#download) · [Documentation](#documentation) · [Related](#related) · [Support](#support)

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

## How it works

**Architecture**

```mermaid
flowchart LR
    SP["SharePoint list<br/>pipeline requests"] --> HOST["Pipelines host<br/>pipelines + Governance Kit<br/>approvals · checks · app"]
    DEV["Sandbox<br/>maker selects Deploy"] --> HOST
    HOST -- "service principal imports" --> PRD["Production<br/>managed environment"]
```

**Getting a pipeline**

```mermaid
flowchart LR
    A["Team submits<br/>a request"] --> B["Platform team<br/>approves or rejects"]
    B -- Approved --> C["Kit builds the pipeline<br/>and shares it"] --> D["Pipeline ready<br/>email"]
    B -- Rejected --> E["Email with<br/>the comment"]
```

**Deploying a solution**

```mermaid
flowchart LR
    A["Maker selects<br/>Deploy"] --> B["Kit checks<br/>the request"]
    B -- Passed --> C["BU owner<br/>approves or rejects"]
    B -- Failed --> X["Rejected<br/>with reason"]
    C -- Approved --> D["Service principal<br/>imports to Production"] --> E["Result<br/>email"]
    C -- Rejected --> Y["Stopped<br/>with comment"]
```

## What the kit adds

**1. Onboarding.** From a request to a ready pipeline.
- Teams request a pipeline in a **SharePoint list**, with attachments. Each request gets a number, and the pipeline is named with it: `PLN001-HR-Agent-SND-to-PRD`.
- The platform team gets an approval with only **Approve** and **Reject**.
- **Auto-build** (optional): on approval, the kit registers the environments, creates the pipeline and a delegated stage, and shares it with the team.
- The team gets a *pipeline is ready* email that tells them which pipeline to select.

**2. Deployment governance.** From **Deploy** to Production.
- **Validation** rejects bad requests at once: no notes, no valid `{ChangeRef:…}`, no completed pipeline request, or the deployer approving their own change.
- The **BU owner approves** each deployment. The approval lists the solution components, versions and environment variables.
- **Delegated deployment**: the service principal imports, so makers never touch Production.
- **Reminders** for pending approvals and a **result email** when the deployment finishes.
- **Nothing gets stuck unnoticed:** an hourly check finds stuck deployments, and the platform team can release them with one flow. A daily check tests the connections and flows.

**3. Visibility.** Everything is in the Pipeline Governance app.

## Pipeline Governance app

A model-driven app in the pipelines host, included in the kit. It is the platform team's single place to see and manage everything.

![Deployment Requests in the Pipeline Governance app](images/11-all-approvals.png)

| Area | What you see |
|---|---|
| **Dashboards** | Deployment requests pending approval (and those older than 3 days), all deployment requests, failed deployments, pipeline requests, pipelines and stages |
| **Pipeline Requests** | Every request for a pipeline, with its number (PLN001…), status, BU owner and deployment users |
| **Deployment Requests** | Every deployment: who asked, who approved or rejected, when and why, including automatic rejections |
| **View components** | What was in each deployment: components, versions and environment variables |
| **Pipeline Stage Runs** · **Deployment Environments** | The pipeline's own run records and environments |

Auditing is on for the kit's tables, so approval history can't change without a trace. More: [11 – App and dashboards](docs/11-dashboards.md).

## Before you import

The managed solution imports into a **pipelines host** in your own tenant. Have these ready first, or the import or the flows will fail.

| | Prerequisite | Guide |
|---|---|---|
| 1 | **Sandbox and Production are managed environments**, in the same region as the host, and not linked to another pipelines host | [02](docs/02-environments.md) |
| 2 | **Premium licences** for makers in those environments, and Power Automate Premium for the kit service account | [01](docs/01-prerequisites.md) |
| 3 | **A custom pipelines host** with the **Power Platform Pipelines** app installed and **up to date** (the kit needs version 9.2.26111 or later). The Microsoft-managed platform host can't take custom solutions. | [03](docs/03-pipelines-host.md) |
| 4 | **A service principal**: an app registration with a client secret; you, the stage builders and the kit service account as **owners of the enterprise application**; and an **application user** in Production (System Administrator) and in the host (Deployment Pipeline Administrator) | [04](docs/04-service-principal.md) |
| 5 | **A kit service account**: a licensed user with a mailbox; System Administrator in the host; owner of the service principal; Member of the SharePoint site. You import the kit signed in as this account. | [04a](docs/04a-kit-service-account.md) |
| 6 | **A SharePoint site** for the request list. The kit creates the list after the import | [05](docs/05-sharepoint-list.md) |
| 7 | **A data policy** on the host that allows Dataverse, Office 365 Outlook, Approvals and SharePoint in the same group | [01](docs/01-prerequisites.md#data-policies-dlp) |

| 8 | **Makers** who will deploy: maker access in the Sandbox and the **Deployment Pipeline User** role in the host. The kit doesn't assign roles. | [08](docs/08-onboard-a-team.md#deployment-users) |

During the import you choose from **5 connections** for 6 rows ([06](docs/06-import-solution.md#1-create-the-connections-first)) and fill in **6 environment variables**, plus an optional one ([full reference](docs/06-import-solution.md#environment-variables)).

> **Already have pipelines in this host?** Once the kit is on, it handles **every** delegated-deployment approval in the host. A pipeline whose Sandbox and Production have no **Completed** pipeline request in the kit will have every deployment rejected (*No pipeline request was found…*). Before you turn on PipelineDeployer, add a request for each existing Sandbox and Production pair to the SharePoint list and approve it. The kit finds the existing pipeline and stage, builds nothing new, and marks the request **Completed** ([08](docs/08-onboard-a-team.md#what-auto-build-does-on-approve)).

## Set it up

**New here? Follow the [one-page setup guide](docs/setup-guide.md)**: every step in order, from the environments to the first deployment.

The same steps in more detail:

1. [Prerequisites](docs/01-prerequisites.md): licences, roles, data policies
2. [Environments](docs/02-environments.md): Sandbox, Production, host
3. [Pipelines host](docs/03-pipelines-host.md): install pipelines
4. [Service principal](docs/04-service-principal.md): app registration, enterprise app owners, and the [application user in Production and the host](docs/04-service-principal.md#steps)
5. [Kit service account](docs/04a-kit-service-account.md): the account the kit runs as
6. [Import the solution](docs/06-import-solution.md): signed in as the kit service account
7. [SharePoint list](docs/05-sharepoint-list.md): run the kit's flow to create it
8. [Onboard a team](docs/08-onboard-a-team.md): first request, approve, pipeline is built
9. [Deploy and approve](docs/09-deploy-and-approve.md): first test deployment

## Limitations

| Limitation | What to do |
|---|---|
| One stage per pipeline (Sandbox → Production) is built automatically | Add a Test/UAT stage by hand ([07](docs/07-pipeline-and-stage.md)) |
| One active request per Sandbox and Production pair | Set the old request to **Rejected** in the app before submitting a new one |
| Edits to a SharePoint item after it's submitted aren't copied | Edit the request in the Pipeline Governance app |
| The kit doesn't assign security roles | Give makers **Deployment Pipeline User** yourself ([08](docs/08-onboard-a-team.md#deployment-users)) |
| Notifications are email only | – |
| Scheduled flows use **India Standard Time** | Change the time zone after import ([06](docs/06-import-solution.md#3-check-the-schedule-time-zone)) |
| The change reference format is checked, not looked up | Connect your ITSM tool ([10](docs/10-validation-rules.md#extending-the-rules)) |

## Keep it running

| What | When | How |
|---|---|---|
| **Service principal secret** | Before it expires | Every approve or reject fails once it expires. Enter the date in *SPN secret expiry date* to get an email 30 days before. Renew it and update the connection ([04](docs/04-service-principal.md#keep-it-working-secret-expiry)) |
| **Kit service account** | Password change, MFA reset, account disabled | Its connections stop and every kit flow fails. Fix the connections signed in as the account ([12](docs/12-troubleshooting.md)) |
| **Flow run history** | Weekly | Check the kit flows for failed runs (Power Automate › the flow › Run history) |
| **New versions** | When released | See the [CHANGELOG](CHANGELOG.md) and [13 – Upgrade](docs/13-upgrade.md) |

## Download

| File | Use it when |
|---|---|
| [**PipelineGovernanceKit_1_3_0_0_managed.zip**](solution/PipelineGovernanceKit_1_3_0_0_managed.zip) | You want to use the kit. **Recommended.** |
| [PipelineGovernanceKit_1_3_0_0.zip](solution/PipelineGovernanceKit_1_3_0_0.zip) | You want to change it |

Upgrading? See [13 – Upgrade](docs/13-upgrade.md): [from 1.2.0.0](docs/13-upgrade.md#upgrading-from-1200-to-1300) · [from 1.1.0.3](docs/13-upgrade.md#upgrading-from-1103-to-1200) · [from 1.1.0.2](docs/13-upgrade.md#upgrading-from-1102-to-1103) · [from 1.1.0.0](docs/13-upgrade.md#upgrading-from-1100-to-1101) · [from 1.0.0.x](docs/13-upgrade.md#upgrading-from-100x-to-1100).

## Documentation

| # | Guide | What it covers |
|---|---|---|
| **Setup** | | |
| | [**Setup guide (one page)**](docs/setup-guide.md) | Every setup step in order, on one page |
| 01 | [Prerequisites](docs/01-prerequisites.md) | Licences, people and roles, data policies, region |
| 02 | [Environments](docs/02-environments.md) | Sandbox, Production and host; managed environments |
| 03 | [Pipelines host](docs/03-pipelines-host.md) | Install and update the Power Platform Pipelines app |
| 04 | [Service principal](docs/04-service-principal.md) | App registration, enterprise app owners, application users in Production and the host |
| 04a | [Kit service account](docs/04a-kit-service-account.md) | The account that owns the kit's connections and flows |
| 05 | [SharePoint list](docs/05-sharepoint-list.md) | Create the request list with the kit's flow or by hand; full column table |
| 06 | [Import the solution](docs/06-import-solution.md) | Connections, environment variables, turning on flows, request numbers |
| 07 | [Pipeline and stage by hand](docs/07-pipeline-and-stage.md) | When auto-build is off |
| **Daily use** | | |
| 08 | [Onboard a team](docs/08-onboard-a-team.md) | Request, approve or reject, auto-build, pipeline-ready email |
| 09 | [Deploy and approve](docs/09-deploy-and-approve.md) | Deploying a solution and the BU owner approval |
| 11 | [App and dashboards](docs/11-dashboards.md) | Pipeline Governance app: Deployment Requests, Pipeline Requests, dashboards |
| 14 | [Preparing Copilot Studio agents](docs/14-copilot-studio-agents.md) | Getting an agent's solution ready to deploy |
| **Reference** | | |
| 10 | [Validation rules](docs/10-validation-rules.md) | What the kit checks before a deployment goes for approval |
| 12 | [Troubleshooting](docs/12-troubleshooting.md) | Common errors and fixes |
| 13 | [Upgrade](docs/13-upgrade.md) | Moving to a newer version |
| | [CHANGELOG](CHANGELOG.md) | What changed in each version |

## Related

- [CoE Power Platform Inventory](https://github.com/WRVish/coe-power-platform-inventory): a free, read-only inventory of every Power Platform environment, app, flow and Copilot Studio agent in your tenant, synced nightly into Dataverse. Use it to find what to bring under governed pipelines.

## Support

A community kit, provided as is. Test it in a non-production tenant first. Issues and pull requests are welcome.

Licence: [MIT](LICENSE)
