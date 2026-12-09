# 06 – Import the solution

Import `PipelineGovernanceKit` into the **pipelines host**, **signed in as the kit service account** ([04a](04a-kit-service-account.md)).

| File | Use it when |
|---|---|
| `solution/PipelineGovernanceKit_x_y_z_w_managed.zip` | You want to use the kit as is. Recommended. |
| `solution/PipelineGovernanceKit_x_y_z_w.zip` | You want to change the flows, app or tables. |

> **Before you start:** check the [Before you import](../README.md#before-you-import) list. The most common import failure is an out-of-date **Power Platform Pipelines** app in the host: the kit needs version 9.2.26111 or later ([03](03-pipelines-host.md)).

## 1. Create the connections first

Sign in to the host as the **kit service account** and create these connections (**Power Automate › Connections › New connection**). You pick them during import.

The import wizard lists the connection references by the names in the first column. Each name says which connection to pick.

| Connection reference (as shown in the import wizard) | Connector | Sign in as | Used by |
|---|---|---|---|
| Pipeline Kit - Dataverse (kit service account) | Microsoft Dataverse | Kit service account | All flows: the kit's tables, stage runs, and building pipelines and stages |
| Pipeline Kit - Dataverse (kit service account, deployer trigger) | Microsoft Dataverse | Kit service account | PipelineDeployer trigger (`OnApprovalStarted`) |
| **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)** | Microsoft Dataverse, **Connect with service principal** | The service principal from step 04 (client ID, secret, tenant ID) | PipelineDeployer: approve or reject the deployment |
| Pipeline Kit - Outlook (sending mailbox) | Office 365 Outlook | The mailbox that sends the emails (usually the kit service account) | All email steps |
| Pipeline Kit - Approvals (kit service account) | Approvals | Kit service account | PipelineDeployer and PipelineRequestReview approvals |
| Pipeline Kit - SharePoint (request list) | SharePoint | Kit service account (Member of the site) | PipelineRequestMover, PipelineRequestReview, PipelineStatusSync |

> The service principal connection is the important one. Only the service principal can approve or reject a delegated deployment. Create it while signed in as the kit service account.
>
> **Tell the connections apart.** Three references use the Dataverse connector; their names above say which is which. For **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)**, pick only the connection you created with **Connect with service principal**. For the other two, pick the kit service account's normal Dataverse connection. Picking a user connection for the service principal reference is the most common setup mistake: imports succeed, but every approve or reject fails later.
>
> Logical names, if you need them (solution XML, scripts): `new_sharedcommondataserviceforapps_81f53` (kit service account), `…_15621` (deployer trigger), `…_ef595` (service principal), `new_sharedoffice365_976c1`, `new_sharedapprovals_aa8d1`, `new_sharedsharepointonline_1d6b7`.

### Data policies (DLP)

Check the data policies that apply to the **host**. The kit's connectors must be allowed together, in the same group (usually *Business*):

- Microsoft Dataverse
- Office 365 Outlook
- Approvals
- SharePoint

If one of them is blocked or sits in a different group, the flows that use it can't be turned on. Check in the [Power Platform admin center](https://admin.powerplatform.microsoft.com) › **Security › Data and privacy › Data policy**, filtered to the host.

## 2. Import

1. In the host, open **Power Apps › Solutions › Import solution** and pick the zip.
2. **Connections:** select the connection for each reference, as in the table above.
3. **Environment variables:**

   | Variable | Value |
   |---|---|
   | Pipeline Kit - SharePoint site URL | `https://<tenant>.sharepoint.com/sites/<site>` |
   | Pipeline Kit - Request list | The list ID (GUID) of **PipelineDeployments**. The list name also works. |
   | Pipeline Kit - Platform team approvers | Emails of the people who approve or reject new pipeline requests, separated by `;`. The first to respond decides. |
   | Pipeline Kit - Kit service account | Email of the kit service account ([04a](04a-kit-service-account.md)) |
   | Pipeline Kit - Delegated deployment SPN client ID | Application (client) ID of the service principal (04). Used on stages the kit builds. |
   | Pipeline Kit - Auto-build pipelines | `yes` to build the pipeline and stage automatically when a request is approved; `no` (default) to build them by hand ([07](07-pipeline-and-stage.md)) |

4. Select **Import** and wait for it to finish.
5. **Publish all customizations.**

## 3. Check the schedule time zone

Two flows run on a schedule set to **India Standard Time** (UTC+05:30). Change them to your time zone if needed (edit the flow › trigger › Time zone):

| Flow | Schedule |
|---|---|
| PipelineApprovalReminder | Weekdays 09:00 |
| PipelineEnvNameSync - Missing Names | Every hour |

With the managed solution, edit the flow from the solution; this creates an unmanaged layer for that flow, which is fine for schedule changes.

## 4. Turn on the flows, in this order

Turn them on **signed in as the kit service account**. A flow can only be turned on by the owner of the connections it uses.

| # | Flow | Trigger | What it does |
|---|---|---|---|
| 1 | PipelineEnvNameSync - Full | Manual | Fills environment names. Run it once after the first pipeline exists. |
| 2 | PipelineEnvNameSync - Missing Names | Hourly | Fills environment names on new rows |
| 3 | PipelineRequestMover | New item in the request list (checks every 5 minutes) | Copies new requests to Dataverse; blocks duplicates |
| 4 | PipelineRequestReview | New request in Dataverse | Sends the request to the platform team (Approve / Reject). On approve, builds the pipeline if auto-build is on. |
| 5 | PipelineStatusSync | Request set to Completed | Updates the list and sends the *pipeline is ready* email |
| 6 | PipelineDeploymentCompleted | `OnDeploymentCompleted` | Result email and approval history |
| 7 | PipelineApprovalReminder | Weekdays 09:00 | Reminders for pending deployment approvals |
| 8 | **PipelineDeployer** | `OnApprovalStarted` | Validation and the BU owner's approval for each deployment |

## 5. Start request numbers at PLN001 (once)

Each pipeline request gets a number (PLN001, PLN002…). Dataverse doesn't carry the starting number in a solution, so in a new host the first request would be **PLN1000**. To start at PLN001, run this once after the import (PowerShell with the Azure CLI, signed in as an admin of the host):

```powershell
$org = "https://<your-host>.crm.dynamics.com"   # host environment URL
$token = az account get-access-token --resource $org --query accessToken -o tsv
Invoke-RestMethod -Method Post -Uri "$org/api/data/v9.2/SetAutoNumberSeed" `
  -Headers @{ Authorization = "Bearer $token" } -ContentType "application/json" `
  -Body '{"EntityName":"cr894_pipelinedeployments","AttributeName":"ppps_requestnumber","Value":1}'
```

Skip this if PLN1000 onwards is fine. Don't run it again later: it would reuse numbers.

## 6. Security roles

- Platform team: **System Administrator** or a role with read/write on *Deployment Request* and *Pipeline Request* to use the Pipeline Governance app.
- BU owners do not need access to the host to approve. They approve from the email or the Approvals page.

## 7. Check

- **Solutions › Pipeline Governance Kit**: no missing components.
- **Cloud flows**: all eight are **On** and owned by the kit service account.

  ![Cloud flows in the solution, all On](../images/06-cloud-flows-on.png)

  Open the solution › **Cloud flows** and check the **Status** column (1). Owners are blurred.
- **Apps**: open **Pipeline Governance**. The dashboards load (empty for now).

Next: [07 – Pipeline and stage](07-pipeline-and-stage.md)
