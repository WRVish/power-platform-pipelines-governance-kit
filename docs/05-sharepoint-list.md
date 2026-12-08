# 05 – SharePoint request list

Teams request a pipeline by adding an item to the **PipelineDeployments** list. The kit copies each new item into Dataverse and keeps the status in sync.

> **Keep the column names exactly as below, including the misspellings** (`SourceEnviornment`, `TargetEnviornment`, `BuOnwer`). The flows use these internal names.

## Option A – Import the template (recommended)

```powershell
Install-Module PnP.PowerShell -Scope CurrentUser
Connect-PnPOnline -Url https://<tenant>.sharepoint.com/sites/<site> -Interactive -ClientId <your-pnp-app-id>
Invoke-PnPSiteTemplate -Path ./sharepoint/PipelineDeployments.xml
```

Or run [`sharepoint/Create-RequestList.ps1`](../sharepoint/Create-RequestList.ps1), which does the same and prints the list ID.

## Option B – Create it by hand

Create a blank list named **PipelineDeployments** and add these columns. Create each column with the exact name first (that sets the internal name), then rename the display name if you want.

| Column (internal name) | Type | Required | Notes |
|---|---|---|---|
| Title | Single line of text | Yes | Pipeline name, e.g. `HR-Agent-SND-to-PRD` |
| SourceEnviornment | Single line of text | Yes | **Environment ID** (GUID) of the Sandbox |
| TargetEnviornment | Single line of text | Yes | **Environment ID** (GUID) of Production |
| BuOnwer | Person | Yes | The approver for this pipeline. Must not be the person who deploys. |
| DeploymentUsers | Person, allow multiple | Yes | Makers who will deploy |
| Status | Choice: `Pending`, `Submitted`, `Error`, `Completed` | No | Default `Pending`. The flows set this; requesters leave it. |

The requester is taken from **Created By**.

> Screenshot from a working setup; the site name and URL are blurred.

![List settings showing the columns](../images/05-list-columns.png)

Check the result in **List settings** › **Columns** (1). The names must match the table above, including the misspellings.

## Status values

| Status | Set by | Meaning |
|---|---|---|
| Pending | Default | New request |
| Submitted | PipelineRequestMover | Copied to Dataverse; waiting for the platform team |
| Error | PipelineRequestMover | A request for the same source and target already exists, or the copy failed |
| Completed | PipelineStatusSync | The platform team finished the pipeline; the requester is emailed |

## Permissions

- Makers and BU owners: **Contribute** on the list (to add requests).
- The account used by the kit's SharePoint connection: **Edit** on the list.

## Note for the next step

Copy the **site URL** and the **list name or ID**. You enter them as environment variables when you import the solution.

Next: [06 – Import the solution](06-import-solution.md)
