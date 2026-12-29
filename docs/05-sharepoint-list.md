# 05 – SharePoint request list

Teams request a pipeline by adding an item to the **PipelineDeployments** list. The kit copies each new item into Dataverse and keeps the status in sync.

> **Keep the column names exactly as below, including the misspellings** (`SourceEnviornment`, `TargetEnviornment`, `BuOnwer`). The flows use these internal names.

> **Known limitation in 1.1.0.2: keep every column optional, including `Title`.** The flows update an item by sending only its status, and sometimes its title. Power Automate checks that an update includes every required column, so if one is required, **PipelineRequestMover**, **PipelineRequestReview** and **PipelineStatusSync** can't be turned on (*PatchItem is missing required property*). The form will accept incomplete requests, so ask people to fill in every field. A later version will allow required columns.

Create the list in one of two ways. Both give the same result.

| Option | Use it when |
|---|---|
| **A – PowerShell script** (recommended) | You can run PowerShell 7 and are a site owner |
| **B – By hand** | You can't run scripts, or want to see each setting |

## Option A – PowerShell script

**You need:** PowerShell 7, **Site owner** on the SharePoint site, and an Entra app registration for PnP sign-in (one-time, see below).

1. Install PnP PowerShell:

   ```powershell
   Install-Module PnP.PowerShell -Scope CurrentUser
   ```

2. One-time only: create the Entra app that PnP signs in with, and copy its **Client ID**. A tenant admin may need to consent.

   ```powershell
   Register-PnPEntraIDAppForInteractiveLogin -ApplicationName "PnP PowerShell" -Tenant <tenant>.onmicrosoft.com -Interactive
   ```

3. From the repo folder, run the script:

   ```powershell
   ./sharepoint/Create-RequestList.ps1 -SiteUrl https://<tenant>.sharepoint.com/sites/<site> -ClientId <client-id>
   ```

The script applies [`PipelineDeployments.xml`](../sharepoint/PipelineDeployments.xml) (columns, Status choices, attachments, versioning and the default view). It then prints the **site URL** and **list ID** you enter when you import the solution.

## Option B – By hand

### 1. Create the list

**Site contents › New › List**, choose the plain **List** tile, then apply these settings:

| Setting | Value | Where |
|---|---|---|
| Name | `PipelineDeployments` | When you create the list |
| Description (optional) | `Requests for new Power Platform pipelines` | List settings |
| Attachments | Check it is **Enabled** (the default) | List settings › Advanced settings |
| Versioning | Check it is on with 50 versions (the default) | List settings › Versioning settings |

### 2. Add the columns

Create each column with the **internal name** exactly as shown, including the misspellings (`SourceEnviornment`, `TargetEnviornment`, `BuOnwer`). The flows use these names. You can change the display name afterwards. Leave **Require that this column contains information** at **No** for every column. For `Status`, delete the three sample choices first.

| # | Internal name | Type | Required | Settings | What to enter | Used by |
|---|---|---|---|---|---|---|
| 1 | `Title` | Single line of text | **No** | Exists already | Pipeline name, e.g. `HR-Agent-SND-to-PRD`. The kit adds the request number in front: `PLN001-HR-Agent-SND-to-PRD`. | Pipeline name |
| 2 | `SourceEnviornment` | Single line of text | **No** | Max 255 characters | **Environment ID** (GUID) of the Sandbox | Pipeline source |
| 3 | `TargetEnviornment` | Single line of text | **No** | Max 255 characters | **Environment ID** (GUID) of Production | Pipeline stage target |
| 4 | `BuOnwer` | Person or Group | **No** | People only; allow multiple: **No** | The person who approves deployments. Must not be a deployer. | Deployment approvals |
| 5 | `DeploymentUsers` | Person or Group | **No** | People only; allow multiple: **Yes** | The makers who will deploy | Pipeline sharing |
| 6 | `Status` | Choice | No | Choices in this order: `Pending`, `Submitted`, `In review`, `Completed`, `Rejected`, `Error`. Default `Pending`. Drop-down; no fill-in choices. | Leave it: the flows set it | Request status |

**Created By** (built in) is used as the requester.

### 3. Set the default view

Edit **All Items** to show Title, SourceEnviornment, TargetEnviornment, BuOnwer, DeploymentUsers, Status, Created By and Created, sorted by **Created**, newest first.

> Screenshot from a working setup; the site name and URL are blurred.

![List settings showing the columns](../images/05-list-columns.png)

Check the result in **List settings** › **Columns** (1). The names must match the table above, including the misspellings.

### 4. Copy the list ID

Open **List settings**. The list ID is the GUID in the browser address after `List=`, between `%7B` and `%7D`.

## Status values

| Status | Set by | Meaning |
|---|---|---|
| Pending | Default | New request |
| Submitted | PipelineRequestMover | Copied to Dataverse |
| In review | PipelineRequestReview | Waiting for the platform team to approve or reject |
| Completed | PipelineStatusSync | Pipeline is ready; the requester gets the *pipeline is ready* email |
| Rejected | PipelineRequestReview | The platform team rejected it; the requester gets the comment by email |
| Error | PipelineRequestMover or PipelineRequestReview | A request for the same source and target already exists, the copy failed, or auto-build failed |

> Edits to a request after it's submitted are **not** copied to Dataverse. To change the BU owner or deployment users later, edit the request in the **Pipeline Governance** app ([08](08-onboard-a-team.md)).

## Permissions

- People who request pipelines (usually makers or team leads): **Contribute** on the list. In the **Share** panel choose **Can edit items**; the default, **Can edit list**, lets them change the columns.
- BU owners and others who only need to see requests: **Read**.
- The kit service account (the kit's SharePoint connection): **Member** (Edit) on the site ([04a](04a-kit-service-account.md)).

## Note for the next step

Copy the **site URL** and the **list name or ID**. You enter them as environment variables when you import the solution.

Next: [06 – Import the solution](06-import-solution.md)
