# 01 – Prerequisites

Check everything on this page before you start. Most setup problems come from a missing role or licence.

## Licences (two-environment setup)

This kit assumes **Sandbox** (development) → **Production** (target), plus a pipelines host.

| Environment | Managed environment required? | Who needs a licence |
|---|---|---|
| Sandbox (development) | Yes. A Sandbox in a pipeline must be managed; only Developer-type environments are exempt. | Every maker and tester who runs apps or flows there |
| Production (target) | Yes | Every user who runs apps or flows there |
| Pipelines host | No | Not for the host itself. The kit's flows need licensing (below). |

Licences that cover managed environments include Power Apps Premium, Power Automate Premium, Microsoft Copilot Studio, Power Pages, Dynamics 365 Premium / Enterprise / Team Members, and pay-as-you-go meters for Power Apps per app, Power Pages and Copilot Studio. The Developer Plan does not.

**The kit's flows.** They run automatically and use the premium Dataverse connector, so the **kit service account** that owns them needs Power Automate Premium (or Power Apps Premium). If a service principal owns a flow, give the flow a Process licence, add it to a licensed flow group, or designate a licensed co-owner. Approvers who only respond to approvals do not need a premium licence.

Sources: [Pipelines FAQ](https://learn.microsoft.com/power-platform/alm/pipelines#frequently-asked-questions) · [Managed environments licensing](https://learn.microsoft.com/power-platform/admin/managed-environment-licensing) · [Service principal owned flows](https://learn.microsoft.com/power-automate/service-principal-support). Licensing changes; confirm against the current [Power Platform Licensing Guide](https://go.microsoft.com/fwlink/?linkid=2085130).

## People and roles

| Who | Needs | Used in |
|---|---|---|
| Power Platform admin | Power Platform Administrator (or Environment Admin on Sandbox, Production and the pipelines host) | Steps 02, 03, 07 |
| Entra admin / app owner | Rights to create an app registration, and to be **owner of the enterprise application** | Step 04 |
| SharePoint site owner | Owner of the site that will hold the request list | Step 05 |
| **Kit service account** | Power Automate Premium; mailbox; System Administrator in the host; owner of the service principal; Member of the SharePoint site. Owns every kit connection and flow. | Step 04a |
| Platform team approvers | A mailbox. They approve or reject new pipeline requests. | Step 06 |
| BU owners (approvers) | A mailbox; no premium licence | Step 08 |
| Makers (deployers) | Environment Maker in the Sandbox; Deployment Pipeline User in the host | Step 08 |

## Accounts and items to have ready

- The three environments: Sandbox, Production and the pipelines host (or the rights to create them). See [02 – Environments](02-environments.md).
- A SharePoint Online site for the request list.
- The kit service account ([04a](04a-kit-service-account.md)). The flows send email from its Outlook connection.
- PowerShell 7 with the [PnP.PowerShell](https://pnp.github.io/powershell/) module, if you import the list template. PnP needs an Entra app registration for interactive sign-in (`Register-PnPEntraIDAppForInteractiveLogin`).

## Data policies (DLP)

The kit uses four connectors in the host: **Microsoft Dataverse, Office 365 Outlook, Approvals and SharePoint**. Any data policy that covers the host must allow all four in the same group, or the flows can't be turned on. Ask your tenant admin to check this before step 06. Details: [06 – Import the solution](06-import-solution.md#data-policies-dlp).

## Region

Keep the host, Sandbox and Production in the same geography, unless **Cross-Geo Solution Deployments** is enabled on the host.

Next: [02 – Environments](02-environments.md)
