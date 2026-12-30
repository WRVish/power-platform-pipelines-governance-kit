# Power Platform Pipelines Governance Kit

**Governed, approved and audited deployments for Power Platform, built on Power Platform pipelines.**

**Version 1.3.0.0** · **[Setup guide](docs/setup-guide.md)** · [Download](#download) · [Upgrade](docs/13-upgrade.md) · [What's new](CHANGELOG.md) · [Blog walkthrough](https://www.wrvishnu.com/copilot-studio-agent-deployment/)

🐞 **Found a problem?** Please report it in the [Issues tab](https://github.com/WRVish/power-platform-pipelines-governance-kit/issues). Include the kit version, the flow name and the exact error or a screenshot, with company names, emails and IDs hidden.

📧 **Questions or feedback?** Contact Vish at [vishnuprasadwr@outlook.com](mailto:vishnuprasadwr@outlook.com)

## ▶️ Watch the full walkthrough (4 min)

[![Power Platform Pipelines Governance Kit – Full Walkthrough](images/video-walkthrough.jpg)](https://youtu.be/GVm8gDkcgVs)

*From pipeline request to Production deployment: request, approvals, automatic pipeline build, service-principal deployment and audit trail. Click the image to watch on YouTube.*

## What it does

Teams get a safe, repeatable way to move solutions from Sandbox to Production, and makers need no access to Production. It works for Copilot Studio agents, Power Apps, Power Automate and any other solution-aware component.

- **Request:** teams ask for a pipeline in a SharePoint list. The platform team approves it, and the kit builds and shares the pipeline.
- **Check:** deployments without notes or a valid change reference are rejected at once, and so are people approving their own change.
- **Approve:** the business owner approves each deployment and sees the components, versions and variables in it.
- **Deploy:** a service principal imports the solution into Production.
- **Track:** every request, decision and result is recorded in one app.
- **Recover:** the platform team is emailed when a deployment is stuck or a connection breaks, and can release a stuck deployment with one flow.

```mermaid
flowchart LR
    A["Maker selects<br/>Deploy"] --> B["Kit checks<br/>the request"]
    B -- Passed --> C["BU owner<br/>approves or rejects"]
    B -- Failed --> X["Rejected<br/>with reason"]
    C -- Approved --> D["Service principal<br/>imports to Production"] --> E["Result<br/>email"]
    C -- Rejected --> Y["Stopped<br/>with comment"]
```

Requests and approvals in detail: [Onboard a team](docs/08-onboard-a-team.md) and [Deploy and approve](docs/09-deploy-and-approve.md). See also [Why pipelines, not manual export and import](docs/15-why-pipelines.md).

### Pipeline Governance app

The platform team sees every pipeline request, deployment, approval and failure here, with dashboards. More: [App and dashboards](docs/11-dashboards.md).

![Deployment Requests in the Pipeline Governance app](images/11-all-approvals.png)

## Download

| File | Use it when |
|---|---|
| [**PipelineGovernanceKit_1_3_0_0_managed.zip**](solution/PipelineGovernanceKit_1_3_0_0_managed.zip) | You want to use the kit. **Recommended.** |
| [PipelineGovernanceKit_1_3_0_0.zip](solution/PipelineGovernanceKit_1_3_0_0.zip) | You want to change it |

Already using the kit? Follow the [upgrade steps](docs/13-upgrade.md).

## Before you import

**Don't import first.** The import asks for values from the earlier steps, so follow the **[one-page setup guide](docs/setup-guide.md)** in order. You need:

- Power Platform Administrator, and rights to create users and app registrations in Microsoft Entra ID
- Premium licences for the makers and the kit service account
- A Sandbox, a Production and a custom pipelines host, all with Dataverse and in the same region

> **⚠️ Already have pipelines in this host?** The kit rejects delegated deployments from any pipeline that has no **Completed** request in the kit. Turn **PipelineDeployer** off straight after the import, and add a request for each existing pipeline before you turn it on ([how](docs/setup-guide.md#step-6-create-the-request-list-and-turn-on-the-flows)).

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

## Documentation

- **Setup:** [Setup guide (one page)](docs/setup-guide.md)
- **Setup in detail:** [Prerequisites](docs/01-prerequisites.md) · [Environments](docs/02-environments.md) · [Pipelines host](docs/03-pipelines-host.md) · [Service principal](docs/04-service-principal.md) · [Kit service account](docs/04a-kit-service-account.md) · [SharePoint list](docs/05-sharepoint-list.md) · [Import](docs/06-import-solution.md) · [Pipeline and stage by hand](docs/07-pipeline-and-stage.md)
- **Daily use:** [Onboard a team](docs/08-onboard-a-team.md) · [Deploy and approve](docs/09-deploy-and-approve.md) · [App and dashboards](docs/11-dashboards.md) · [Copilot Studio agents](docs/14-copilot-studio-agents.md)
- **Reference:** [Validation rules](docs/10-validation-rules.md) · [Troubleshooting](docs/12-troubleshooting.md) · [Upgrade](docs/13-upgrade.md) · [Changelog](CHANGELOG.md)

## Support and related

A community kit, provided as is. Test it in a non-production tenant first. Issues and pull requests are welcome. Licence: [MIT](LICENSE)

By the same author: [CoE Power Platform Inventory](https://github.com/WRVish/coe-power-platform-inventory), a free, read-only inventory of every environment, app, flow and Copilot Studio agent in your tenant.
