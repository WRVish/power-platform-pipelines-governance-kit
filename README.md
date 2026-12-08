# Power Platform Pipelines Governance Kit

An approval gate, validation rules, onboarding automation and reporting for **Power Platform pipelines**, packaged as one solution.

Built for a simple, common setup: a **Sandbox** environment for development, a **Production** environment as the target, and a dedicated **pipelines host**. The same kit works for Copilot Studio agents, Power Apps, Power Automate and any other solution-aware component.

![Sandbox to production with Power Platform pipelines](images/architecture.png)

## What you get

| Feature | What it does |
|---|---|
| Approval gate | Every deployment to the stage waits for the BU owner's approval (Power Automate approval plus an approval email). |
| Validation before approval | Rejects a deployment automatically when notes are missing, the change reference is wrong, there is no approved pipeline request, or the deployer is also the approver. See [validation rules](docs/10-validation-rules.md). |
| Solution components in the approval | The approval email and card list the components being deployed, versions and environment variables. |
| Delegated deployment | The import runs as a service principal, so makers need no rights in production. |
| Reminders | Weekday reminder emails for approvals that are still pending. |
| Deployment result email | The requester is told when the deployment succeeds or fails. |
| Onboarding | Teams request a pipeline from a SharePoint list; the request is tracked in Dataverse until the pipeline is ready. |
| Pipeline Governance app | Model-driven app with dashboards, approval history and a **View components** pop-up for every deployment. |
| Audit trail | Auditing is enabled on the kit's tables, so approval history cannot change without a trace. |

## Repository contents

| Folder | Contents |
|---|---|
| [`solution/`](solution/) | `PipelineGovernanceKit` solution, managed and unmanaged |
| [`sharepoint/`](sharepoint/) | Request list template (PnP) and column reference |
| [`docs/`](docs/) | Step-by-step setup and user guides |
| [`images/`](images/) | Diagrams and screenshots used in the docs |

## Setup, in order

Follow the guides in this order. Each step depends on the ones before it. Guides 02–11 include screenshots from a working setup.

| # | Step | Guide |
|---|---|---|
| 1 | Check licences and prerequisites | [01 – Prerequisites](docs/01-prerequisites.md) |
| 2 | Prepare the Sandbox, Production and host environments | [02 – Environments](docs/02-environments.md) |
| 3 | Set up the pipelines host | [03 – Pipelines host](docs/03-pipelines-host.md) |
| 4 | Create the service principal and application users | [04 – Service principal](docs/04-service-principal.md) |
| 5 | Create the SharePoint request list | [05 – SharePoint list](docs/05-sharepoint-list.md) |
| 6 | Import the solution, connect it and turn on the flows | [06 – Import the solution](docs/06-import-solution.md) |
| 7 | Create the pipeline and stage | [07 – Pipeline and stage](docs/07-pipeline-and-stage.md) |
| 8 | Onboard the first team | [08 – Onboard a team](docs/08-onboard-a-team.md) |
| 9 | Run a test deployment | [09 – Deploy and approve](docs/09-deploy-and-approve.md) |

Reference:
[10 – Validation rules](docs/10-validation-rules.md) ·
[11 – App and dashboards](docs/11-dashboards.md) ·
[12 – Troubleshooting](docs/12-troubleshooting.md) ·
[13 – Upgrade](docs/13-upgrade.md) ·
[14 – Preparing Copilot Studio agents](docs/14-copilot-studio-agents.md)

**Before you start:** check that the host's data policies (DLP) allow Dataverse, Office 365 Outlook, Approvals and SharePoint together, and plan to change the two scheduled flows from India Standard Time to your time zone ([06](docs/06-import-solution.md)).

**Full walkthrough:** [Copilot Studio Agent Deployment: The Proven 2026 Guide](https://www.wrvishnu.com/copilot-studio-agent-deployment/) explains why each piece exists, with screenshots.

## How it fits together

```text
SharePoint request list ──► PipelineRequestMover ──► Pipeline Deployments (Dataverse)
                                                        │  platform team creates the pipeline
                                                        ▼  and sets Status = Completed
                                              PipelineStatusSync ──► list item Completed + email

Maker selects Deploy ──► OnApprovalStarted ──► PipelineDeployer
                                                 ├─ validation fails ─► reject + email to requester
                                                 └─ valid ─► approval to BU owner (email + card)
                                                               ├─ approved ─► import as service principal
                                                               └─ rejected ─► deployment stops
OnDeploymentCompleted ──► PipelineDeploymentCompleted ──► result email + approval history
Weekdays 09:00 ──► PipelineApprovalReminder ──► reminder for pending approvals
```

## Requirements at a glance

- Power Platform pipelines with a dedicated host environment.
- Sandbox and Production enabled as **managed environments**, with licences for the people who use them. See [prerequisites](docs/01-prerequisites.md).
- A Microsoft Entra service principal for delegated deployment.
- A SharePoint Online site for the request list.
- Power Automate Premium (or Power Apps Premium) for the account that owns the flows.

## Support and contributions

This is a community kit, provided as is. Test it in a non-production tenant first. Issues and pull requests are welcome.

## Licence

[MIT](LICENSE)
