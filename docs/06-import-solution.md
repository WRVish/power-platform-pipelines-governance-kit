# 06 – Import the solution

Import `PipelineGovernanceKit` into the **pipelines host**, **signed in as the kit service account** ([04a](04a-kit-service-account.md)).

| File | Use it when |
|---|---|
| `solution/PipelineGovernanceKit_x_y_z_w_managed.zip` | You want to use the kit as is. Recommended. |
| `solution/PipelineGovernanceKit_x_y_z_w.zip` | You want to change the flows, app or tables. |

> **Before you start:** check the [Before you import](../README.md#before-you-import) list. The most common import failure is an out-of-date **Power Platform Pipelines** app in the host: the kit needs version 9.2.26111 or later ([03](03-pipelines-host.md)).

## 1. Create the connections first

Sign in to the host as the **kit service account** and create these connections (**Power Automate › Connections › New connection**). You pick them during import. **Five connections cover the six references**, because the two *kit service account* Dataverse references can share one. Allow pop-ups for `make.powerautomate.com`.

The import wizard lists the connection references by the names in the first column. Each name says which connection to pick.

| Connection reference (as shown in the import wizard) | Connector | Sign in as | Used by |
|---|---|---|---|
| Pipeline Kit - Dataverse (kit service account) | Microsoft Dataverse | Kit service account | All flows: the kit's tables, stage runs, and building pipelines and stages |
| Pipeline Kit - Dataverse (kit service account, deployer trigger) | Microsoft Dataverse | Kit service account | PipelineDeployer trigger (`OnApprovalStarted`) |
| **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)** | Microsoft Dataverse, **Connect with service principal** | The service principal from step 04 (client ID, secret, tenant ID) | PipelineDeployer and PipelineReleaseStuckDeployment: approve or reject the deployment. PipelineHealthCheck tests it |
| Pipeline Kit - Outlook (sending mailbox) | Office 365 Outlook | The mailbox that sends the emails (usually the kit service account) | All email steps |
| Pipeline Kit - Approvals (kit service account) | Approvals | Kit service account | PipelineDeployer and PipelineRequestReview approvals |
| Pipeline Kit - SharePoint (request list) | SharePoint | Kit service account (Member of the site) | PipelineCreateRequestList, PipelineRequestMover, PipelineRequestReview, PipelineStatusSync, PipelineHealthCheck |

> The service principal connection is the important one. Only the service principal can approve or reject a delegated deployment. Create it while signed in as the kit service account.
>
> **Tell the connections apart.** Three references use the Dataverse connector; their names above say which is which. For **Pipeline Kit - Dataverse (SERVICE PRINCIPAL)**, pick only the connection you created with **Connect with service principal**. For the other two, pick the kit service account's normal Dataverse connection. Picking a user connection for the service principal reference is the most common setup mistake: imports succeed, but every approve or reject fails later.
>
> The connector search shows two connectors called **Microsoft Dataverse**. Pick the **green** one; the grey one is older and doesn't work with the kit. For the service principal connection, set **Authentication Type** to **Service Principal**. Approvals is listed as **Standard approvals**.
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

1. In the host, open **Power Automate › Solutions › Import solution** and pick the zip. Check the account and environment at the top right first: with several accounts signed in, the browser can open the wrong tenant.
2. **Connections:** check **every row** against the table above. The wizard can preselect the service principal connection for all three Dataverse references. A green tick only means the connection works, not that it is the right one.
3. **Environment variables:** fill in the six below. The seventh, *SPN secret expiry date*, is optional. The import wizard shows them by display name. The zips contain **no values**, so nothing from another tenant comes with them. Full reference: [Environment variables](#environment-variables) below.

   | Variable | Value |
   |---|---|
   | Pipeline Kit - SharePoint site URL | `https://<tenant>.sharepoint.com/sites/<site>` |
   | Pipeline Kit - Request list | `PipelineDeployments`. If you already have the list, its name or ID |
   | Pipeline Kit - Platform team approvers | Emails, separated by `;` |
   | Pipeline Kit - Kit service account | Email of the kit service account |
   | Pipeline Kit - Delegated deployment SPN client ID | Application (client) ID of the service principal |
   | Pipeline Kit - Auto-build pipelines | `yes` or `no` (default `no`) |
   | Pipeline Kit - SPN secret expiry date | Optional, e.g. `2027-12-31` (default `not set`) |

4. Select **Import** and wait for it to finish. *One or more flows may not have turned on* means the kit is installed but some flows are off. This is expected before the request list exists: see [section 4](#4-turn-on-the-flows-in-this-order).
5. **Publish all customizations.**

## Environment variables

| Display name (schema name) | Type | Needed? | Value and example | Used by | If it's wrong or empty |
|---|---|---|---|---|---|
| **Pipeline Kit - SharePoint site URL** (`ppps_SharePointSiteUrl`) | Text | **Required** | Site that holds the request list, e.g. `https://contoso.sharepoint.com/sites/PlatformTeam` | PipelineCreateRequestList, PipelineRequestMover, PipelineRequestReview, PipelineStatusSync | New requests aren't picked up; list status isn't updated |
| **Pipeline Kit - Request list** (`ppps_PipelineRequestList`) | Text | **Required** | Name of the request list, `PipelineDeployments`. **PipelineCreateRequestList** creates a list with this name. For an existing list, the list ID (GUID) also works ([05](05-sharepoint-list.md#4-copy-the-list-id)). | PipelineCreateRequestList, PipelineRequestMover, PipelineRequestReview, PipelineStatusSync | Same as above, and PipelineRequestReview and PipelineStatusSync may not turn on (*List not found*) |
| **Pipeline Kit - Platform team approvers** (`ppps_PlatformTeamApprovers`) | Text | **Required** | Emails of the people who approve or reject new pipeline requests, separated by `;`, e.g. `anna@contoso.com;raj@contoso.com`. The first to respond decides. They also get a daily reminder of requests waiting, and the alerts about stuck deployments and problems. | PipelineRequestReview, PipelineApprovalReminder, PipelineDeployer, PipelineWatchdog, PipelineHealthCheck | Requests stay *Submitted*; no review is sent |
| **Pipeline Kit - Kit service account** (`ppps_KitServiceAccount`) | Text | Recommended | Email of the kit service account ([04a](04a-kit-service-account.md)), e.g. `pipeline-kit@contoso.com` | PipelineRequestReview (identity check before auto-build) | Empty: the identity check is skipped. Wrong: auto-build stops with an *Error* |
| **Pipeline Kit - Delegated deployment SPN client ID** (`ppps_DelegatedSpnClientId`) | Text | **Required for auto-build** | Application (client) ID of the service principal ([04](04-service-principal.md)), e.g. `11111111-2222-3333-4444-555555555555` | PipelineRequestReview (put on every stage it builds) | Empty with auto-build `yes`: the kit **doesn't** build. It emails *pipeline not found* and sends the approval again, as if auto-build were off |
| **Pipeline Kit - Auto-build pipelines** (`ppps_AutoBuildPipelines`) | Yes/No | Optional (default `no`) | `yes`: on approval the kit registers the environments, creates or reuses the pipeline, creates a delegated stage and shares it ([08](08-onboard-a-team.md#what-auto-build-does-on-approve)). `no`: you build by hand ([07](07-pipeline-and-stage.md)) and approve | PipelineRequestReview | – |
| **Pipeline Kit - SPN secret expiry date** (`ppps_SpnSecretExpiryDate`) | Text | Optional (default `not set`) | Date the client secret expires, e.g. `2027-12-31`. Change it each time you renew the secret | PipelineHealthCheck | `not set`: no reminder. Not a date: the daily check emails you |

PipelineDeploymentCompleted, PipelineReleaseStuckDeployment and the two EnvNameSync flows use no environment variables.

**Change a value later:** in the host, open **Solutions › Default solution › Environment variables** (they are locked in the managed kit solution) › the variable › **Current value**. Then turn the flows that use it off and on, so they pick up the new value.

## 3. Check the schedule time zone

Two flows run on a schedule set to **India Standard Time** (UTC+05:30). Change them to your time zone if needed (edit the flow › trigger › Time zone):

| Flow | Schedule |
|---|---|
| PipelineApprovalReminder | Weekdays 09:00 |
| PipelineEnvNameSync - Missing Names | Every hour |

With the managed solution, edit the flow from the solution; this creates an unmanaged layer for that flow, which is fine for schedule changes.

## 4. Turn on the flows, in this order

Turn them on **signed in as the kit service account**. A flow can only be turned on by the owner of the connections it uses.

> **The import can turn some flows on by itself**, so check the status of all twelve.
>
> **Create the request list first.** Run **PipelineCreateRequestList** ([05](05-sharepoint-list.md#option-a--kit-flow)). Flows 4 and 5 may not turn on until the list exists.
>
> If the host already has pipelines, turn **PipelineDeployer** off straight after the import, until each existing pair has a Completed request.
>
> **When everything is on, run PipelineHealthCheck once.** If it finds a problem, the platform team gets an email that says what to fix.

| # | Flow | Trigger | What it does |
|---|---|---|---|
| – | PipelineCreateRequestList | Manual | Creates the SharePoint request list. Run it once, before flows 3 to 5. |
| 1 | PipelineEnvNameSync - Full | Manual | Fills environment names. Run it once after the first pipeline exists. |
| 2 | PipelineEnvNameSync - Missing Names | Hourly | Fills environment names on new rows |
| 3 | PipelineRequestMover | Every 3 minutes | Copies every *Pending* request to Dataverse; stops duplicates and wrong environment IDs |
| 4 | PipelineRequestReview | New request in Dataverse | Sends the request to the platform team (Approve / Reject). On approve, builds the pipeline if auto-build is on. |
| 5 | PipelineStatusSync | Request set to Completed or Error | Updates the list and emails the requester: *pipeline is ready*, or the reason it failed |
| 6 | PipelineDeploymentCompleted | `OnDeploymentCompleted` | Result email and approval history |
| 7 | PipelineApprovalReminder | Weekdays 09:00 | Reminds BU owners of deployments waiting for their approval, and sends the platform team a list of pipeline requests waiting for review |
| 8 | PipelineReleaseStuckDeployment | Manual | Approves or rejects a deployment that is stuck ([12](12-troubleshooting.md#a-deployment-is-stuck)) |
| 9 | PipelineWatchdog | Hourly | Finds stuck deployments and missed results, and emails the platform team |
| 10 | PipelineHealthCheck | Daily, 01:00 UTC | Tests the connections, the list and the flows, and warns before the client secret expires |
| 11 | **PipelineDeployer** | `OnApprovalStarted` | Validation and the BU owner's approval for each deployment |

## 5. Request numbers

Each pipeline request gets a number: **PLN001**, PLN002… PipelineRequestMover takes the highest number already used and adds one, so a new host starts at PLN001. Nothing to set up. After PLN999 it carries on with PLN1000.

If you edit a request number by hand in the app, keep the format `PLN` followed by digits, and the next request follows on from the highest number.

## 6. Security roles

- Platform team: **System Administrator** or a role with read/write on *Deployment Request* and *Pipeline Request* to use the Pipeline Governance app.
- BU owners do not need access to the host to approve. They approve from the email or the Approvals page.

## 7. Check

- **Solutions › Pipeline Governance Kit**: no missing components.
- **Cloud flows**: all twelve are **On** and owned by the kit service account.

  ![Cloud flows in the solution, all On](../images/06-cloud-flows-on.png)

  Open the solution › **Cloud flows** and check the **Status** column (1). Owners are blurred.
- **Apps**: open **Pipeline Governance**. The dashboards load (empty for now).

Next: [07 – Pipeline and stage](07-pipeline-and-stage.md)
