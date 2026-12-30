# 05 – SharePoint request list

Teams request a pipeline by adding an item to the **PipelineDeployments** list. The kit copies each new item into Dataverse and keeps the status in sync.

> **Keep the column names exactly as below, including the misspellings** (`SourceEnviornment`, `TargetEnviornment`, `BuOnwer`). The flows use these internal names.

> **Required columns need kit 1.1.0.3 or later.** In 1.1.0.2 and earlier, a required column stops **PipelineRequestMover**, **PipelineRequestReview** and **PipelineStatusSync** from being turned on (*PatchItem is missing required property*). Upgrade the kit first ([13](13-upgrade.md)), then make the columns required.

Create the list in one of two ways.

| Option | Use it when |
|---|---|
| **A – Kit flow** (recommended) | Always, unless you want to set each column yourself. Needs kit 1.2.0.0 or later |
| **B – By hand** | You want to see each setting, or need the list before the import |

## Option A – Kit flow

The kit includes a flow, **PipelineCreateRequestList**, that creates the list on the kit's site.

1. Create the site and add the kit service account as a **Member** ([04a](04a-kit-service-account.md)).
2. Import the kit ([06](06-import-solution.md)). For **Pipeline Kit - Request list**, enter `PipelineDeployments`.
3. Signed in as the kit service account, open **PipelineCreateRequestList** in the solution and select **Run**.
4. When the run has **Succeeded**, turn on **PipelineRequestMover**, **PipelineRequestReview** and **PipelineStatusSync**.

The new list has every column in the table below, with attachments on, 50 versions and the default view.

**Running it again is safe:**

| The flow finds | What it does |
|---|---|
| No list with that name | Creates it |
| A missing column | Adds it |
| Attachments off | Turns them on |
| A column with the wrong type, or `Status` without all six choices | Leaves it alone. The run ends as **Failed** and names the column |
| An existing column that is optional | Leaves it alone and lists it in the run's **Result** step |
| A list ID that doesn't exist | Stops. Enter a list name instead |

It never deletes anything.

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

Create each column with the **internal name** exactly as shown, including the misspellings (`SourceEnviornment`, `TargetEnviornment`, `BuOnwer`). The flows use these names. You can change the display name afterwards. Set **Require that this column contains information** as shown under **Required**. `Title` starts as optional, so open it and set it to **Yes**. For `Status`, delete the three sample choices first.

| # | Internal name | Type | Required | Settings | What to enter | Used by |
|---|---|---|---|---|---|---|
| 1 | `Title` | Single line of text | **Yes** | Exists already | Pipeline name, e.g. `HR-Agent-SND-to-PRD`. The kit adds the request number in front: `PLN001-HR-Agent-SND-to-PRD`. | Pipeline name |
| 2 | `SourceEnviornment` | Single line of text | **Yes** | Max 255 characters | **Environment ID** (GUID) of the Sandbox | Pipeline source |
| 3 | `TargetEnviornment` | Single line of text | **Yes** | Max 255 characters | **Environment ID** (GUID) of Production | Pipeline stage target |
| 4 | `BuOnwer` | Person or Group | **Yes** | People only; allow multiple: **No** | The person who approves deployments. Must not be a deployer. | Deployment approvals |
| 5 | `DeploymentUsers` | Person or Group | **Yes** | People only; allow multiple: **Yes** | The makers who will deploy | Pipeline sharing |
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
| Error | PipelineRequestMover or PipelineStatusSync | A request for the same source and target already exists, an environment ID is wrong, or the review or auto-build failed |

> Edits to a request after it's submitted are **not** copied to Dataverse. To change the BU owner or deployment users later, edit the request in the **Pipeline Governance** app ([08](08-onboard-a-team.md)).

## Permissions

- People who request pipelines (usually makers or team leads): **Contribute** on the list. In the **Share** panel choose **Can edit items**; the default, **Can edit list**, lets them change the columns.
- BU owners and others who only need to see requests: **Read**.
- The kit service account (the kit's SharePoint connection): **Member** (Edit) on the site ([04a](04a-kit-service-account.md)).

## Note for the next step

Copy the **site URL** and the **list name or ID**. You enter them as environment variables when you import the solution.

Next: [06 – Import the solution](06-import-solution.md). With option A, import first, then run the flow.
